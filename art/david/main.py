"""Depuis la racine du dépôt, python art/david/main.py (NumPy, VTK 9).
Sculpture par union lissée de champs de distance, en millimètres.
Le jeu charge seulement le maillage décimé, commun aux deux mains.
"""
import numpy as np
import vtk
from vtk.util.numpy_support import numpy_to_vtk

pas = .85
origine = (-85, -200, -66)
axes = [np.arange(a, b, pas, dtype=np.float32) for a, b in zip(origine, (55, 52, 92))]
champ = np.full(tuple(map(len, axes)), 300., dtype=np.float32)


def voisinage(debut, fin, marge):
    # Évaluer seulement le voisinage utile, surtout pour les replis des doigts.
    coupes = tuple(slice(*np.searchsorted(axe, [min(a, b)-marge, max(a, b)+marge]))
                   for axe, a, b in zip(axes, debut, fin))
    x, y, z = np.ix_(*(axe[s] for axe, s in zip(axes, coupes)))
    return champ[coupes], x-debut[0], y-debut[1], z-debut[2]


def fondre(zone, distance, marge):
    poids = np.maximum(marge - abs(zone - distance), 0)
    zone[:] = np.minimum(zone, distance) - poids ** 2 / (4 * marge)


def relief(centre, rayons, marge):
    zone, x, y, z = voisinage(centre, centre, max(rayons)+marge+4)
    a, b, c = rayons
    fondre(zone, (np.sqrt((x/a)**2 + (y/b)**2 + (z/c)**2)-1)*min(rayons), marge)


def segment(debut, fin, marge):
    a, b, c, s = np.subtract(fin, debut).astype(np.float32)
    zone, x, y, z = voisinage(debut, fin, max(debut[3], fin[3])+marge+4)
    t = np.clip((x*a + y*b + z*c)/(a*a+b*b+c*c), 0, 1)
    fondre(zone, np.sqrt((x-t*a)**2 + (y-t*b)**2 + (z-t*c)**2)-debut[3]-t*s, marge)


def phalange(debut, fin, rayon, ongle=False, pouce=False):
    # Repère local le long de la phalange. Le pouce présente l'ongle de biais.
    direction = np.subtract(fin[:3], debut[:3]).astype(np.float32)
    longueur = np.linalg.norm(direction)
    direction /= longueur
    travers = np.cross(direction, np.array([.54, 0, .84] if pouce else [1, 0, 0], np.float32))
    travers /= np.linalg.norm(travers)
    dos = np.cross(travers, direction)
    zone, x, y, z = voisinage(debut, fin, 21)

    def projection(v):
        return x*v[0]+y*v[1]+z*v[2]

    t, u, v = map(projection, (direction, travers, dos))
    fraction = np.clip(t/longueur, 0, 1)
    r = debut[3]+fraction*(fin[3]-debut[3])
    # Les articulations sont plus larges que le milieu des phalanges.
    r -= .52*np.sin(np.pi*fraction)
    distance = np.sqrt((t-longueur*fraction)**2 + u**2 + (v*1.04)**2)-r
    if ongle:
        # Pulpe arrondie et plateau unguéal délimité par une rainure fine.
        distance -= 1.1*np.exp(-((t-longueur+1)/6)**2)*np.clip(-v/4, 0, 1)
        bord = np.sqrt((u/(rayon*.53))**2 + ((t-longueur+2)/(rayon*.69))**2)
        distance -= np.clip(v/4, 0, 1)*(1.1*np.clip((1-bord)*5, 0, 1)
                                        - .6*np.exp(-((bord-1)*7)**2))
    fondre(zone, distance, 2.5)


def pli(centre, rayon):
    zone, x, y, z = voisinage(centre, centre, rayon+5)
    arc = y - .018*z*z
    zone += np.clip(1-abs(z)/rayon, 0, 1)*(
        np.clip(-x/5, 0, 1)*1.3*np.exp(-(arc/1.35)**2)
        + np.clip(x/5, 0, 1)*.65*np.exp(-((abs(arc)-2)/1.1)**2))


# Poignet, paume aplatie et éminences du pouce et de l'auriculaire.
relief((1, 4, 0), (28, 38, 34), 8)
relief((0, -49, 2), (18, 54, 41), 14)
relief((-10, -42, 23), (17, 33, 18), 9)
relief((-8, -51, -22), (13, 39, 15), 9)
# Des métacarpiens aux pulpes, la flexion augmente vers l'auriculaire.
for i, (largeur, hauteur, longueur, rayon, courbe) in enumerate([
        (-27, 76, 52, 8.15, 35), (-9, 85, 67, 9.0, 33),
        (10, 88, 78, 9.4, 27), (31, 83, 73, 9.2, 19)]):
    base = (1, -hauteur, largeur, rayon+1.6)
    segment((2, -32, largeur*.68, 13), base, 9)
    # Tendon extenseur affleurant entre carpe et tête du métacarpien.
    segment((17, -23, largeur*.48, 3), (10.4, -hauteur, largeur, 3.2), 5)
    relief((9, -hauteur, largeur), (5, 8, rayon*.74), 3)
    precedent = base
    for t, flexion, epaisseur in [(.49, .15, .96), (.8, .57, .85), (1, 1, .78)]:
        bout = (1-courbe*flexion, -hauteur-t*longueur, largeur+(i-1)*t*2, rayon*epaisseur)
        phalange(precedent, bout, rayon, t == 1)
        if precedent != base:
            pli(precedent, rayon)
        precedent = bout

# Commissure de l'index, éminence thénar et pouce en opposition.
segment((-9, -37, 25, 14), (-19, -60, 42, 11), 9)
segment((-6, -58, 31, 8), (-19, -60, 42, 8), 6)
racine = (-19, -60, 42, 11)
jointure = (-31, -84, 53, 10.1)
phalange(racine, jointure, 11, pouce=True)
phalange(jointure, (-39, -105, 51, 8.7), 11, ongle=True, pouce=True)
pli(jointure, 11)

grille = vtk.vtkImageData()
grille.SetDimensions(*champ.shape)
grille.SetOrigin(*(np.array(origine)/1000))
grille.SetSpacing(*([pas/1000]*3))
grille.GetPointData().SetScalars(numpy_to_vtk(champ.ravel(order="F"), deep=True))
peau = vtk.vtkFlyingEdges3D()
peau.SetInputData(grille)
peau.SetValue(0, 0)
peau.Update()
leger = vtk.vtkQuadricDecimation()
leger.SetInputConnection(peau.GetOutputPort())
leger.SetTargetReduction(1-8160/peau.GetOutput().GetNumberOfCells())
lissage = vtk.vtkSmoothPolyDataFilter()
lissage.SetInputConnection(leger.GetOutputPort())
lissage.SetNumberOfIterations(4)
lissage.SetRelaxationFactor(.11)
normales = vtk.vtkPolyDataNormals()
normales.SplittingOff()
normales.AutoOrientNormalsOn()
normales.SetInputConnection(lissage.GetOutputPort())
sortie = vtk.vtkOBJWriter()
sortie.SetFileName("godot/bethleem/personnages/main.obj")
sortie.SetInputConnection(normales.GetOutputPort())
sortie.Write()
