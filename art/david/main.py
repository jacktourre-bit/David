"""Depuis la racine du dépôt, python art/david/main.py (NumPy, VTK 9).
Sculpture par union lissée de champs de distance, en millimètres.
Le jeu charge seulement le maillage décimé, commun aux deux mains.
"""
import numpy as np
import vtk
from vtk.util.numpy_support import numpy_to_vtk

pas = 1.6
origine = (-85, -200, -66)
x, y, z = np.ogrid[-85:55:pas, -200:52:pas, -66:92:pas]
champ = np.full((x.size, y.size, z.size), 300.)


def fondre(distance, marge):
    global champ
    poids = np.maximum(marge - abs(champ - distance), 0)
    champ = np.minimum(champ, distance) - poids ** 2 / (4 * marge)


def relief(centre, rayons, marge):
    u, v, w = centre
    a, b, c = rayons
    fondre((np.sqrt(((x-u)/a)**2 + ((y-v)/b)**2 + ((z-w)/c)**2)-1)*min(rayons), marge)


def segment(debut, fin, marge):
    u, v, w, r = debut
    a, b, c, s = np.subtract(fin, debut)
    t = np.clip(((x-u)*a + (y-v)*b + (z-w)*c)/(a*a+b*b+c*c), 0, 1)
    fondre(np.sqrt((x-u-t*a)**2 + (y-v-t*b)**2 + (z-w-t*c)**2)-r-t*s, marge)


# Poignet, paume aplatie et éminences du pouce et de l'auriculaire.
relief((1, 4, 0), (28, 38, 34), 8)
relief((0, -49, 2), (19, 57, 42), 16)
relief((-10, -42, 23), (17, 33, 18), 9)
relief((-8, -51, -22), (13, 39, 15), 9)
# Des métacarpiens aux pulpes, la flexion augmente vers l'auriculaire.
for i, (largeur, hauteur, longueur, rayon, pli) in enumerate([
        (-28, 76, 57, 8, 33), (-10, 85, 72, 9, 29),
        (10, 88, 81, 9.6, 24), (31, 83, 75, 9.4, 17)]):
    base = (1, -hauteur, largeur, rayon+2)
    segment((2, -32, largeur*.68, 13), base, 9)
    segment((17, -23, largeur*.55, 3), (12, -hauteur, largeur, 3.6), 4)
    precedent = base
    for t, courbe, epaisseur in [(.48, .16, 1), (.78, .54, .87), (1, 1, .77)]:
        bout = (1-pli*courbe, -hauteur-t*longueur, largeur+(i-1)*t*1.6, rayon*epaisseur)
        segment(precedent, bout, 3)
        precedent = bout

segment((-11, -29, 23, 15), (-22, -58, 46, 12), 9)
segment((-22, -58, 46, 12), (-29, -85, 57, 10), 4)
segment((-29, -85, 57, 10), (-35, -108, 54, 9), 3)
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
leger.SetTargetReduction(1-4800/peau.GetOutput().GetNumberOfCells())
lissage = vtk.vtkSmoothPolyDataFilter()
lissage.SetInputConnection(leger.GetOutputPort())
lissage.SetNumberOfIterations(8)
lissage.SetRelaxationFactor(.16)
normales = vtk.vtkPolyDataNormals()
normales.SplittingOff()
normales.AutoOrientNormalsOn()
normales.SetInputConnection(lissage.GetOutputPort())
sortie = vtk.vtkOBJWriter()
sortie.SetFileName("godot/bethleem/personnages/main.obj")
sortie.SetInputConnection(normales.GetOutputPort())
sortie.Write()
