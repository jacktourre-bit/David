"""Depuis la racine, python art/david/relief.py après réimport Godot (NumPy, SciPy)."""
from pathlib import Path
import tempfile
import subprocess
import numpy as np
from scipy.spatial import cKDTree


def godot(fichier):
    subprocess.run(["godot", "--headless", "--path", "godot", "--script",
                    str(Path(__file__).with_suffix(".gd").resolve()), "--", str(fichier)], check=True)


def cuire(donnees):
    total = int.from_bytes(donnees[-4:], "little")
    points, normales = np.frombuffer(donnees, "<f4", count=6*total).reshape(2, total, 3)
    faces = np.frombuffer(donnees[:-4], "<i4", offset=24*total).reshape(-1, 3)
    # Ignorer les parties retirées du scan, dont la main sur l'épaule.
    visibles = np.unique(faces)
    arbre = cKDTree(points[visibles])
    ombre = np.zeros(total)
    for lot in np.array_split(visibles, 56):
        distance, voisins = arbre.query(points[lot], k=128)
        direction = points[visibles[voisins]] - points[lot, None]
        cosinus = np.einsum("ijk,ik->ij", direction, normales[lot])/np.maximum(distance, .0001)
        # Occlusion locale sur les replis des boucles, des paupières et des doigts.
        masque = np.clip(cosinus-.035, 0, 1) * np.clip(1-distance/.053, 0, 1)
        ombre[lot] = np.mean(masque, axis=1)*1.6 + np.max(masque, axis=1)*.25
    # Adoucir sur les faces, sans passer d'un doigt à l'autre.
    sommets = faces.ravel()
    compte = np.maximum(1, np.bincount(sommets, minlength=total))
    for _ in range(2):
        voisins = np.repeat(ombre[faces].mean(axis=1), 3)
        ombre = .3*ombre+.7*np.bincount(sommets, voisins, minlength=total)/compte
    intensite = 1-np.clip(ombre, 0, .66)
    couleurs = np.ones(((total+255)//256*256, 4), dtype=np.uint8)*255
    couleurs[:total, :3] = np.round(255*intensite[:, None])
    return couleurs


with tempfile.TemporaryDirectory() as dossier:
    source = Path(dossier)/"scan.bin"
    godot(source)
    teintes = Path(dossier)/"patine.rgba"
    cuire(source.read_bytes()).tofile(teintes)
    godot(teintes)
