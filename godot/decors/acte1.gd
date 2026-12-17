extends RefCounted

# Décors de l’acte I. Sert de modèle aux autres actes.
#
# construire(scene, plateau) pose les volumes du chapitre et renvoie true s’il connaît la scène.
# animer(scene, plateau, etat) est appelé à chaque image.
#
# Repère : David se tient vers x = -3,7 et regarde vers +x. La rencontre se place
# entre x = 0,5 et x = 5, autour de z = 0. La caméra regarde depuis +z.
# Un nœud nommé « Cible » est déplacé par le monde sur le point visé à la fronde :
# son origine doit être l’endroit à toucher.
#
# etat : temps (s, continu), duree (s depuis le début de l’épreuve), action (bool),
# garde (0 découvert à 1 couvert), battement (0 à 1 dans la mesure, 0,5 = temps juste),
# cible (Vector3).

const F := preload("res://formes.gd")

static func construire(scene: String, p: Node3D) -> bool:
	match scene:
		"lion":
			for i in 3:
				F.mouton(p, Vector3(-5.9 + i * 0.75, 0, 0.9 - (i % 2) * 0.8))
			var lion := F.groupe(p, Vector3.ZERO, "Cible")
			var fauve := Color("e99b46")
			F.sphere(lion, 0.5, Vector3(0, 0, 0), F.TERRE)
			F.sphere(lion, 0.3, Vector3(-0.3, -0.02, 0), fauve)
			F.sphere(lion, 0.05, Vector3(-0.56, 0.06, 0.12), F.NUIT)
			F.sphere(lion, 0.05, Vector3(-0.56, 0.06, -0.12), F.NUIT)
			F.sphere(lion, 0.08, Vector3(-0.6, -0.08, 0), F.NUIT)
			F.sphere(lion, 0.42, Vector3(0.85, -0.1, 0), fauve, Vector3(1.9, 0.85, 0.85))
			F.barre(lion, Vector3(1.6, 0, 0), Vector3(2.1, 0.45, 0), 0.07, F.TERRE)
			F.sphere(lion, 0.1, Vector3(2.12, 0.5, 0), F.TERRE)
			for i in 4:
				var patte := F.groupe(lion, Vector3(0.25 + (i >> 1) * 1.15, -0.3, 0.2 if i % 2 else -0.2), "Patte%d" % i)
				F.barre(patte, Vector3.ZERO, Vector3(0, -0.7, 0), 0.14, F.TERRE if i % 2 else F.OCRE)
		"samuel":
			var s := F.personnage(p, Vector3(1.4, 0, 0), F.BLANC, F.TERRE, F.BLANC, 2.5, "Samuel")
			F.barre(s, Vector3(0.45, 0, 0.3), Vector3(0.45, 2.7, 0.3), 0.07, F.ENCRE)
			s.get_node("BrasAvant").rotation.z = -2.2
			var corne := F.groupe(p, Vector3(0.45, 2.55, 0.33), "Corne")
			F.cone(corne, 0.16, 0.5, Vector3.ZERO, F.OR)
			for i in 3:
				F.anneau(corne, 0.45 + 0.2 * i, 0.02, Vector3(0, 0.2, 0), Color("ffe48a"), true).name = "Halo%d" % i
		"harpe":
			F.boite(p, Vector3(2.2, 0.3, 1.2), Vector3(1.6, 0.15, 0), F.ENCRE)
			var a := Vector3(0.5, 0.3, 0)
			var b := Vector3(1.0, 2.0, 0)
			var c := Vector3(2.6, 3.3, 0)
			var d := Vector3(2.75, 0.3, 0)
			for cote in [[a, b], [b, c], [c, d], [a, d]]:
				F.barre(p, cote[0], cote[1], 0.2, F.OR)
			F.sphere(p, 0.24, c, F.OR)
			for i in 9:
				var x := 1.05 + i * 0.19
				F.barre(p, Vector3(x, 0.35, 0), Vector3(x, 2.0 + (x - 1.0) * 0.8, 0), 0.025, F.BLANC).name = "Corde%d" % i
			var saul := F.personnage(p, Vector3(4.6, 0.25, -0.6), Color("5b2d4e"), F.TERRE, F.NUIT, 2.4)
			F.couronne(saul, Vector3(0, 2.28, 0))
			F.boite(p, Vector3(0.3, 3.3, 1.5), Vector3(5.35, 1.65, -0.6), F.ENCRE)
			F.boite(p, Vector3(0.34, 0.3, 1.7), Vector3(5.35, 3.3, -0.6), F.OR)
			F.boite(p, Vector3(1.8, 0.25, 1.7), Vector3(4.7, 0.12, -0.6), F.TERRE)
		"geant":
			# L’origine est le front de Goliath, 3,6 au-dessus du sol.
			var g := F.groupe(p, Vector3.ZERO, "Cible")
			F.sphere(g, 0.36, Vector3(0, -0.05, 0), F.OCRE)
			F.sphere(g, 0.3, Vector3(0.02, -0.28, 0), F.NUIT, Vector3(1, 0.9, 1))
			F.sphere(g, 0.39, Vector3(0.06, 0.1, 0), Color("a87042"), Vector3(1, 0.7, 1))
			F.cone(g, 0.12, 0.5, Vector3(0.1, 0.3, 0), F.TERRE)
			for z in [-1, 1]:
				F.sphere(g, 0.045, Vector3(-0.33, -0.06, z * 0.13), F.BLANC)
			F.cylindre(g, 0.62, 1.5, Vector3(0, -2.0, 0), F.ENCRE, 0.5)
			for i in 6:
				F.cylindre(g, 0.64 - i * 0.02, 0.1, Vector3(0, -1.9 + i * 0.22, 0), Color("8b5e41"))
			F.cylindre(g, 0.66, 0.14, Vector3(0, -2.05, 0), F.TERRE)
			for z in [-1, 1]:
				F.barre(g, Vector3(0, -2.0, z * 0.3), Vector3(0.05, -3.55, z * 0.36), 0.36, F.NUIT)
				F.barre(g, Vector3(0.03, -2.9, z * 0.34), Vector3(0.05, -3.5, z * 0.36), 0.4, Color("ad7945"))
				F.boite(g, Vector3(0.6, 0.14, 0.34), Vector3(-0.1, -3.53, z * 0.36), F.NUIT)
			F.barre(g, Vector3(-0.1, -0.75, -0.6), Vector3(-0.5, -1.4, -0.75), 0.24, F.TERRE)
			F.barre(g, Vector3(-0.55, -3.6, -0.8), Vector3(-0.55, 0.75, -0.8), 0.08, F.NUIT)
			F.cone(g, 0.11, 0.45, Vector3(-0.55, 0.75, -0.8), F.BLANC)
			var bouclier := F.groupe(g, Vector3(-0.75, -1.1, 0.35), "Bouclier")
			var disque := F.cylindre(bouclier, 0.8, 0.07, Vector3.ZERO, F.OR)
			disque.rotation.z = PI / 2
			disque.position = Vector3.ZERO
			var face := F.cylindre(bouclier, 0.72, 0.08, Vector3.ZERO, F.ENCRE)
			face.rotation.z = PI / 2
			face.position = Vector3(-0.01, 0, 0)
			F.sphere(bouclier, 0.16, Vector3(-0.06, 0, 0), F.OR)
		"epee":
			F.boite(p, Vector3(0.36, 2.1, 0.08), Vector3(1.9, 1.15, 0), F.BLANC)
			F.boite(p, Vector3(0.9, 0.14, 0.16), Vector3(1.9, 2.2, 0), F.OR)
			F.barre(p, Vector3(1.9, 2.2, 0), Vector3(1.9, 2.85, 0), 0.16, F.ENCRE)
			F.sphere(p, 0.16, Vector3(1.9, 2.9, 0), F.OR)
			F.sphere(p, 0.5, Vector3(1.9, 0.05, 0), F.OCRE, Vector3(1.5, 0.35, 1.2))
		_:
			return false
	return true

static func animer(scene: String, p: Node3D, etat: Dictionary) -> void:
	match scene:
		"lion":
			for i in 4:
				var patte: Node3D = p.get_node("Cible/Patte%d" % i)
				patte.rotation.z = 0.5 * sin(etat.duree * 8.0) * (1 if i % 2 else -1)
		"samuel":
			for i in 3:
				var halo: Node3D = p.get_node("Corne/Halo%d" % i)
				halo.scale = Vector3.ONE * (1.0 + 0.08 * sin(etat.temps * 2.0 + i))
				halo.rotation = Vector3(PI / 2, 0, 0)
		"geant":
			var bouclier: Node3D = p.get_node("Cible/Bouclier")
			bouclier.position = Vector3(-0.75, lerpf(-1.3, -0.05, etat.garde), 0.2)
