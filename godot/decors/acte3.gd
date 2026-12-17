extends RefCounted

# Décors de l’acte III : Hébron, le rempart de Jérusalem, l’Arche, le haut lieu.
# Voir decors/acte1.gd pour le modèle (repère, nœud « Cible », dictionnaire etat).

const F := preload("res://formes.gd")

const LUEUR := Color("ffe48a")
# Hauteur de la sentinelle et de sa tête : l’origine de « Cible » est sa tête.
const H_SENTINELLE := 2.0
const TETE := H_SENTINELLE * 0.84

static func construire(scene: String, p: Node3D) -> bool:
	match scene:
		"hebron":
			# Tente de l’assemblée et pierre dressée, en retrait.
			F.cone(p, 1.9, 2.6, Vector3(4.6, 0, -2.6), F.BRUME)
			F.cone(p, 0.5, 1.5, Vector3(4.15, 0, -1.55), F.TERRE)
			F.barre(p, Vector3(4.6, 2.5, -2.6), Vector3(4.6, 3.1, -2.6), 0.06, F.ENCRE)
			F.boite(p, Vector3(0.5, 1.1, 0.4), Vector3(5.6, 0.55, -0.9), F.PIERRE)
			var robes := [Color("5b2d4e"), F.PETROLE, F.OCRE]
			var places := [Vector3(1.9, 0, 0.15), Vector3(3.1, 0, -0.75), Vector3(3.9, 0, 0.55)]
			for i in 3:
				var ancien := F.personnage(p, places[i], robes[i], F.PEAU, F.BLANC, 2.3 - 0.08 * i, "Ancien%d" % i)
				# Barbe blanche.
				F.sphere(ancien.get_node("Tete"), 0.2, Vector3(-0.14, -0.2, 0), F.BLANC, Vector3(0.8, 1.2, 0.9))
				F.cylindre(ancien, 0.3, 0.12, Vector3(0, 1.05, 0), F.OR)
			var premier: Node3D = p.get_node("Ancien0")
			(premier.get_node("BrasAvant") as Node3D).rotation.z = -2.2
			(premier.get_node("BrasArriere") as Node3D).rotation.z = -2.2
			(p.get_node("Ancien2/BrasAvant") as Node3D).rotation.z = -1.0
			var don := F.groupe(p, Vector3(1.3, 2.1, 0.15), "Don")
			F.couronne(don, Vector3.ZERO, 0.3)
			for i in 3:
				F.anneau(don, 0.6 + 0.24 * i, 0.025, Vector3(0, 0.15, 0), LUEUR, true).name = "Halo%d" % i
		"rempart":
			# Mur parallèle à l’écran : chemin de ronde à 1,2, parapet à 2,5, merlons à 3,1.
			F.boite(p, Vector3(4.6, 1.2, 1.6), Vector3(3.9, 0.6, -0.25), F.PIERRE)
			F.boite(p, Vector3(4.6, 1.3, 0.3), Vector3(3.9, 1.85, 0.4), F.PIERRE)
			F.boite(p, Vector3(4.6, 1.3, 0.3), Vector3(3.9, 1.85, -0.9), F.PIERRE.darkened(0.15))
			F.boite(p, Vector3(4.7, 0.12, 1.7), Vector3(3.9, 0.06, -0.25), F.PIERRE.darkened(0.25))
			for i in 4:
				var x := 1.19 + i * 1.2
				if i != 0:
					F.boite(p, Vector3(0.6, 0.6, 0.3), Vector3(x, 2.8, 0.4), F.PIERRE)
				F.boite(p, Vector3(0.6, 0.6, 0.3), Vector3(x + 0.6, 2.8, -0.9), F.PIERRE.darkened(0.15))
			# Assises de pierre.
			for i in 3:
				F.boite(p, Vector3(4.62, 0.04, 0.02), Vector3(3.9, 0.5 + i * 0.6, 0.56), F.PIERRE.darkened(0.2))
			# Porte sombre.
			F.boite(p, Vector3(0.9, 1.2, 0.06), Vector3(4.15, 0.6, 0.56), F.NUIT)
			F.cylindre(p, 0.45, 0.06, Vector3(4.15, 1.2, 0.53), F.NUIT).rotation.x = PI / 2
			# Tour.
			F.boite(p, Vector3(1.5, 4.0, 2.0), Vector3(5.75, 2.0, -0.2), F.PIERRE.darkened(0.08))
			for i in 3:
				for z in [-1, 1]:
					F.boite(p, Vector3(0.36, 0.4, 0.4), Vector3(5.18 + i * 0.57, 4.2, -0.2 + z * 0.8), F.PIERRE.darkened(0.08))
			F.boite(p, Vector3(0.3, 0.7, 0.06), Vector3(5.75, 3.0, 0.8), F.NUIT)
			# Sentinelle : l’origine du groupe est sa tête.
			var cible := F.groupe(p, Vector3.ZERO, "Cible")
			var garde := F.personnage(cible, Vector3(0, -TETE, 0), F.TERRE, F.PEAU, F.ENCRE, H_SENTINELLE, "Sentinelle")
			F.cone(garde.get_node("Tete"), 0.26, 0.36, Vector3(0.05, 0.12, 0), F.OR)
			F.barre(garde, Vector3(0.1, 0, -0.3), Vector3(0.1, 2.75, -0.3), 0.05, F.NUIT)
			F.cone(garde, 0.07, 0.3, Vector3(0.1, 2.75, -0.3), F.BLANC)
			var mantelet := F.groupe(cible, Vector3(0, -0.85, 0.4), "Bouclier")
			F.boite(mantelet, Vector3(0.58, 0.85, 0.12), Vector3.ZERO, F.BOIS)
			F.boite(mantelet, Vector3(0.58, 0.08, 0.14), Vector3(0, 0.3, 0), F.OR)
			F.boite(mantelet, Vector3(0.58, 0.08, 0.14), Vector3(0, -0.3, 0), F.OR)
			F.sphere(mantelet, 0.12, Vector3(0, 0, 0.05), F.OR, Vector3(1, 1, 0.3))
		"arche":
			for i in 2:
				var levite := F.personnage(p, Vector3(1.15 + i * 3.3, 0, 0), F.BLANC, F.PEAU, F.BLANC, 2.2, "Levite%d" % i)
				F.cylindre(levite, 0.3, 0.1, Vector3(0, 1.0, 0), F.TURQUOISE)
				(levite.get_node("BrasAvant") as Node3D).rotation.z = -2.6
				(levite.get_node("BrasArriere") as Node3D).rotation.z = -2.6
			var arche := F.groupe(p, Vector3(2.8, 1.72, 0), "Arche")
			for z in [-1, 1]:
				F.barre(arche, Vector3(-2.15, 0, z * 0.42), Vector3(2.15, 0, z * 0.42), 0.09, F.BOIS)
				for x in [-0.45, 0.45]:
					F.anneau(arche, 0.11, 0.035, Vector3(x, 0, z * 0.42), F.OR).rotation.z = PI / 2
			F.boite(arche, Vector3(1.4, 0.75, 0.78), Vector3(0, 0.3, 0), F.OR)
			F.boite(arche, Vector3(1.42, 0.08, 0.8), Vector3(0, 0.05, 0), F.OCRE)
			F.boite(arche, Vector3(1.42, 0.08, 0.8), Vector3(0, 0.5, 0), F.OCRE)
			F.boite(arche, Vector3(1.5, 0.1, 0.86), Vector3(0, 0.72, 0), LUEUR)
			for cote in [-1, 1]:
				var cherubin := F.groupe(arche, Vector3(cote * 0.5, 0.77, 0))
				F.sphere(cherubin, 0.17, Vector3(0, 0.2, 0), F.OR, Vector3(1, 1.3, 1))
				F.sphere(cherubin, 0.11, Vector3(-cote * 0.04, 0.5, 0), F.OR)
				for z in [-1, 1]:
					var aile := F.sphere(cherubin, 0.3, Vector3(-cote * 0.2, 0.62, z * 0.14), LUEUR, Vector3(0.45, 1.5, 0.2))
					aile.rotation.z = cote * 0.6
			var gloire := F.groupe(arche, Vector3(0, 1.5, 0), "Gloire")
			for i in 3:
				F.anneau(gloire, 0.25 + 0.18 * i, 0.025, Vector3.ZERO, LUEUR, true).name = "Halo%d" % i
			for i in 7:
				var a := PI * (0.12 + 0.76 * i / 6.0)
				var d := Vector3(cos(a), sin(a), 0)
				F.barre(gloire, d * 0.75, d * (0.95 + 0.12 * (i % 2)), 0.035, LUEUR, true)
		"poteau":
			F.sphere(p, 1.0, Vector3(2.5, 0, -0.2), Color("8f5238"), Vector3(1.9, 0.65, 1.3))
			# Poteau d’Ashéra.
			var x := 2.9
			F.barre(p, Vector3(x, 0.5, -0.2), Vector3(x, 3.5, -0.2), 0.26, F.BOIS)
			for i in 4:
				F.cylindre(p, 0.16, 0.07, Vector3(x, 1.1 + i * 0.6, -0.2), F.BOIS.darkened(0.3))
			F.sphere(p, 0.26, Vector3(x, 3.62, -0.2), F.BOIS, Vector3(1, 1.25, 1))
			for z in [-1, 1]:
				F.sphere(p, 0.04, Vector3(x - 0.24, 3.68, -0.2 + z * 0.09), F.OR)
			F.cone(p, 0.14, 0.36, Vector3(x, 3.88, -0.2), F.BOIS.darkened(0.3))
			# Croissant doré, cornes vers le haut.
			for i in 6:
				var a := PI * (1.1 + 0.8 * i / 6.0)
				var b := PI * (1.1 + 0.8 * (i + 1) / 6.0)
				var centre := Vector3(x, 3.05, 0.0)
				F.barre(p, centre + Vector3(cos(a), sin(a), 0) * 0.36, centre + Vector3(cos(b), sin(b), 0) * 0.36, 0.1 - 0.012 * absf(i - 2.5), F.OR)
			var teintes := [F.OCRE, F.TURQUOISE, F.BLANC, Color("5b2d4e")]
			for i in 4:
				var ruban := F.groupe(p, Vector3(x, 2.45 - (i % 2) * 0.12, -0.2), "Ruban%d" % i)
				var cote := 1.0 if i < 2 else -1.0
				F.barre(ruban, Vector3(cote * 0.1, 0, 0.1), Vector3(cote * (0.3 + 0.1 * (i % 2)), -0.95 + 0.2 * (i % 2), 0.2), 0.09, teintes[i])
			# Autel de pierres brutes.
			var ax := 1.35
			F.boite(p, Vector3(0.9, 0.45, 0.8), Vector3(ax, 0.5, 0.1), F.PIERRE)
			F.boite(p, Vector3(0.75, 0.25, 0.7), Vector3(ax, 0.85, 0.1), F.PIERRE.darkened(0.15))
			F.sphere(p, 0.2, Vector3(ax, 1.0, 0.1), F.NUIT, Vector3(1.5, 0.5, 1.3))
			F.cone(p, 0.12, 0.3, Vector3(ax, 1.02, 0.1), Color("ff9a4a"), true)
			for i in 5:
				F.sphere(p, 0.2, Vector3(ax, 1.3, 0.1), Color(0.9, 0.86, 0.8, 0.55)).name = "Fumee%d" % i
			var habits := [F.OLIVE, F.OCRE, F.PETROLE]
			var lieux := [Vector3(4.25, 0, -0.8), Vector3(4.8, 0, 0.1), Vector3(5.3, 0, 1.0)]
			for i in 3:
				F.personnage(p, lieux[i], habits[i], F.PEAU, F.TERRE if i != 1 else F.BRUME, 2.1 - 0.15 * i, "Villageois%d" % i)
			(p.get_node("Villageois0/BrasAvant") as Node3D).rotation.z = -1.3
		_:
			return false
	return true

static func animer(scene: String, p: Node3D, etat: Dictionary) -> void:
	match scene:
		"hebron":
			for i in 3:
				var halo: Node3D = p.get_node("Don/Halo%d" % i)
				halo.scale = Vector3.ONE * (1.0 + 0.1 * sin(etat.temps * 2.0 + i))
				halo.rotation = Vector3(PI / 2, 0, 0)
		"rempart":
			var mantelet: Node3D = p.get_node("Cible/Bouclier")
			mantelet.position = Vector3(0, lerpf(-0.85, 0.0, etat.garde), 0.4)
		"arche":
			# 0,5 = temps juste : l’Arche et ses porteurs se soulèvent sur le temps.
			var pas := 0.0
			if etat.action:
				pas = 0.5 + 0.5 * cos((float(etat.battement) - 0.5) * TAU)
			var arche: Node3D = p.get_node("Arche")
			arche.position.y = 1.72 + 0.09 * pas
			arche.rotation.z = 0.03 * sin(etat.temps * 1.3)
			for i in 2:
				var levite: Node3D = p.get_node("Levite%d" % i)
				levite.position.y = 0.09 * pas
			for i in 3:
				var halo: Node3D = p.get_node("Arche/Gloire/Halo%d" % i)
				halo.scale = Vector3.ONE * (1.0 + 0.1 * sin(etat.temps * 2.2 + i))
				halo.rotation = Vector3(PI / 2, 0, 0)
			var gloire: Node3D = p.get_node("Arche/Gloire")
			gloire.scale = Vector3.ONE * (1.0 + 0.05 * sin(etat.temps * 2.2))
		"poteau":
			for i in 5:
				var fumee: Node3D = p.get_node("Fumee%d" % i)
				var t := fmod(float(etat.temps) * 0.3 + i / 5.0, 1.0)
				fumee.position = Vector3(1.35 + 0.25 * sin(t * 5.0 + i) * t, 1.25 + t * 1.7, 0.1)
				fumee.scale = Vector3.ONE * (0.5 + 1.3 * t) * (1.0 - t * t * 0.6)
			for i in 4:
				var ruban: Node3D = p.get_node("Ruban%d" % i)
				ruban.rotation.z = 0.12 * sin(etat.temps * 1.7 + i * 1.3)
