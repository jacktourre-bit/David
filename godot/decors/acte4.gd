extends RefCounted

# Décors de l’acte IV et de l’épilogue. Voir decors/acte1.gd pour le modèle
# (repère, conventions, contenu du dictionnaire « etat »).
# Aucune de ces scènes n’a de nœud « Cible ».

const F := preload("res://formes.gd")

const LUEUR := Color("ffd27a")

# Rangée de créneaux le long de x, posée sur y = « bas ».
static func _creneaux(p: Node, x0: float, x1: float, bas: float, z: float, c: Color, pas := 0.5, taille := Vector3(0.26, 0.22, 0.3)) -> void:
	var n := int((x1 - x0) / pas) + 1
	for i in n:
		F.boite(p, taille, Vector3(x0 + i * pas, bas + taille.y * 0.5, z), c)

static func construire(scene: String, p: Node3D) -> bool:
	match scene:
		"toit":
			# Terrasse du palais et parapet bas au premier plan.
			var dalle := Color("a98468")
			F.boite(p, Vector3(15, 0.06, 3.4), Vector3(-1.5, 0.0, 0.1), dalle)
			F.boite(p, Vector3(15, 0.3, 0.32), Vector3(-1.5, 0.15, 1.6), F.PIERRE)
			_creneaux(p, -8.8, 5.8, 0.3, 1.6, F.PIERRE, 0.62, Vector3(0.34, 0.2, 0.32))
			# Maison voisine, au loin à droite.
			var mur := Color("b08a72")
			F.boite(p, Vector3(3.4, 1.9, 2.6), Vector3(4.6, 0.95, -4.6), mur)
			F.boite(p, Vector3(3.6, 0.16, 2.8), Vector3(4.6, 1.94, -4.6), mur.darkened(0.2))
			F.boite(p, Vector3(1.5, 1.3, 1.8), Vector3(6.6, 0.65, -4.9), mur.darkened(0.12))
			for i in 3:
				F.boite(p, Vector3(0.36, 0.56, 0.06), Vector3(3.6 + i * 1.0, 1.05, -3.28), LUEUR, true)
			F.boite(p, Vector3(0.3, 0.4, 0.06), Vector3(6.6, 0.75, -3.98), LUEUR, true)
			# Bassin et silhouette drapée, de dos.
			F.cylindre(p, 0.62, 0.14, Vector3(5.2, 2.02, -4.5), F.PIERRE)
			F.cylindre(p, 0.52, 0.03, Vector3(5.2, 2.15, -4.5), F.TURQUOISE, -1.0, true)
			var voile := Color("d8c3c7")
			var femme := F.groupe(p, Vector3(4.05, 2.02, -4.6), "Silhouette")
			F.cylindre(femme, 0.3, 0.95, Vector3.ZERO, voile, 0.16)
			F.sphere(femme, 0.19, Vector3(0, 1.02, 0), voile)
			F.sphere(femme, 0.24, Vector3(0.03, 0.86, 0), voile, Vector3(1, 0.8, 1))
			# Lune.
			# La lune recouvre l’astre du monde, encore visible à cette heure.
			F.sphere(p, 8.4, Vector3(-12, 21, -124), Color("f6f1dd"), Vector3.ONE, true).name = "Lune"
			F.sphere(p, 10.5, Vector3(-12, 21, -126), Color(1, 0.96, 0.85, 0.2), Vector3.ONE, true)
		"nathan":
			var h := 2.4
			var n := F.personnage(p, Vector3(1.9, 0, 0), Color("6b5a45"), F.PEAU, F.BLANC, h, "Nathan")
			var tete: Node3D = n.get_node("Tete")
			F.sphere(tete, h * 0.085, Vector3(-h * 0.055, -h * 0.085, 0), F.BLANC, Vector3(0.9, 1.3, 1))
			var bras: Node3D = n.get_node("BrasAvant")
			bras.rotation.z = -1.5
			# L’index tendu vers David.
			F.barre(bras, Vector3(0, -h * 0.32, 0), Vector3(0, -h * 0.4, 0), h * 0.022, F.PEAU)
			F.barre(n, Vector3(0.3, 0, -0.42), Vector3(0.3, 2.75, -0.42), 0.07, F.BOIS)
			F.sphere(n, 0.09, Vector3(0.3, 2.75, -0.42), F.BOIS)
			var brebis := F.mouton(p, Vector3(0.75, 0, 0.75))
			brebis.rotation.y = PI
			brebis.scale = Vector3.ONE * 0.8
		"joab":
			var rouge := Color("5a2f2a")
			var j := F.personnage(p, Vector3(1.6, 0, 0.1), rouge, F.PEAU, F.OR, 2.5, "Joab")
			var tete: Node3D = j.get_node("Tete")
			F.cone(tete, 0.09, 0.34, Vector3(0.08, 0.3, 0), F.OR)
			F.cylindre(j, 0.52, 0.14, Vector3(0, 0.95, 0), F.OR, 0.47)
			# Lance tenue du bras avant.
			F.barre(j, Vector3(-0.3, 0, 0.5), Vector3(-0.3, 3.5, 0.5), 0.07, F.BOIS)
			F.cone(j, 0.1, 0.4, Vector3(-0.3, 3.5, 0.5), F.BLANC)
			var bras: Node3D = j.get_node("BrasAvant")
			bras.rotation.z = -0.45
			# Soldats et lances dressées.
			for i in 6:
				var pos := Vector3(2.9 + i * 0.55, 0, -1.3 - (i % 2) * 0.7)
				F.personnage(p, pos, F.PETROLE if i % 2 else F.ENCRE, F.PEAU, Color("c9a24e"), 2.0)
				var haut := 3.0 + (i * 7 % 3) * 0.2
				F.barre(p, pos + Vector3(-0.3, 0, 0.2), pos + Vector3(-0.3, haut, 0.2), 0.05, F.NUIT)
				F.cone(p, 0.07, 0.3, pos + Vector3(-0.3, haut, 0.2), F.BLANC)
			# Le chêne de la forêt d’Éphraïm.
			var chene := F.groupe(p, Vector3(5.6, 0, -4.2), "Chene")
			var ecorce := Color("2a1d18")
			F.cylindre(chene, 0.5, 2.6, Vector3.ZERO, ecorce, 0.34)
			for b in [Vector3(-1.9, 3.5, 0), Vector3(1.8, 3.6, -0.2), Vector3(-0.5, 4.0, 0.3), Vector3(0.8, 3.9, 0.4)]:
				F.barre(chene, Vector3(0, 2.4, 0), b, 0.26, ecorce)
			var feuilles := [Color("2c4136"), Color("3b5140"), Color("223a33")]
			for i in 9:
				var a := i * 2.4
				var r := 1.0 + 0.25 * sin(i * 1.7)
				F.sphere(chene, r, Vector3(cos(a) * 1.9 * (0.5 + 0.5 * (i % 3) / 2.0), 3.9 + 0.5 * sin(i * 2.1), sin(a) * 0.9), feuilles[i % 3], Vector3(1.25, 0.8, 1))
		"porte":
			var mur := Color("9c8b7c")
			var sombre := mur.darkened(0.22)
			var z := -1.8
			# Muraille, tours, linteau crénelé, passage.
			F.boite(p, Vector3(7, 2.6, 0.8), Vector3(9.2, 1.3, z - 0.3), sombre)
			_creneaux(p, 6.2, 12.5, 2.6, z - 0.3, sombre, 0.6, Vector3(0.32, 0.26, 0.8))
			F.boite(p, Vector3(3, 2.6, 0.8), Vector3(1.1, 1.3, z - 0.3), sombre)
			_creneaux(p, -0.2, 2.2, 2.6, z - 0.3, sombre, 0.6, Vector3(0.32, 0.26, 0.8))
			for x in [3.0, 5.6]:
				F.boite(p, Vector3(1.3, 4.0, 1.5), Vector3(x, 2.0, z), mur)
				F.boite(p, Vector3(1.5, 0.2, 1.7), Vector3(x, 4.0, z), sombre)
				_creneaux(p, x - 0.55, x + 0.56, 4.1, z + 0.7, mur, 0.55, Vector3(0.3, 0.3, 0.3))
				F.boite(p, Vector3(0.16, 0.5, 0.06), Vector3(x, 2.9, z + 0.76), F.NUIT)
			F.boite(p, Vector3(1.4, 0.9, 1.1), Vector3(4.3, 3.05, z), mur)
			_creneaux(p, 3.9, 4.75, 3.5, z + 0.4, mur, 0.4, Vector3(0.22, 0.24, 0.3))
			F.boite(p, Vector3(1.3, 2.6, 0.9), Vector3(4.3, 1.3, z - 0.2), F.NUIT)
			F.boite(p, Vector3(1.5, 0.12, 1.2), Vector3(4.3, 2.62, z), F.BOIS)
			# Messager, un genou à terre.
			var m := F.groupe(p, Vector3(1.5, 0, 0.3), "Messager")
			var robe := Color("7d6a52")
			var bas := robe.darkened(0.3)
			F.barre(m, Vector3(0.15, 0.12, -0.16), Vector3(0.85, 0.1, -0.16), 0.2, bas)
			F.barre(m, Vector3(0.15, 0.12, -0.16), Vector3(0.22, 0.72, -0.16), 0.24, bas)
			F.barre(m, Vector3(0.22, 0.72, 0.16), Vector3(-0.38, 0.66, 0.16), 0.24, bas)
			F.barre(m, Vector3(-0.38, 0.66, 0.16), Vector3(-0.38, 0.0, 0.16), 0.2, bas)
			F.boite(m, Vector3(0.36, 0.1, 0.2), Vector3(-0.46, 0.05, 0.16), F.NUIT)
			F.barre(m, Vector3(0.22, 0.62, 0), Vector3(0.02, 1.5, 0), 0.52, robe)
			F.sphere(m, 0.25, Vector3(-0.16, 1.72, 0), F.PEAU)
			F.sphere(m, 0.27, Vector3(-0.08, 1.78, 0), F.ENCRE)
			for cote in [-1, 1]:
				F.barre(m, Vector3(0.04, 1.4, cote * 0.3), Vector3(-0.3, 0.8, cote * 0.24), 0.14, robe.darkened(0.12))
				F.sphere(m, 0.09, Vector3(-0.32, 0.76, cote * 0.24), F.PEAU)
			# Oiseaux noirs.
			for i in 5:
				var o := F.groupe(p, Vector3.ZERO, "Oiseau%d" % i)
				for cote in [-1, 1]:
					var aile := F.groupe(o, Vector3.ZERO, "Aile%d" % (0 if cote < 0 else 1))
					F.barre(aile, Vector3.ZERO, Vector3(cote * 0.34, 0, 0), 0.06, F.NUIT)
				F.sphere(o, 0.06, Vector3.ZERO, F.NUIT)
			_oiseaux(p, 0.0)
		"salomon":
			var h := 2.1
			var s := F.personnage(p, Vector3(1.3, 0, 0.3), Color("3f6f8f"), F.PEAU, F.ENCRE, h, "Salomon")
			F.couronne(s, Vector3(0.04, h * 0.955, 0), 0.17)
			for nom in ["BrasAvant", "BrasArriere"]:
				var bras: Node3D = s.get_node(nom)
				bras.rotation.z = -1.25
			# Le rouleau des plans, tendu à deux mains.
			var r := Vector3(-0.68, 1.26, 0)
			F.barre(s, r + Vector3(0, 0, -0.46), r + Vector3(0, 0, 0.46), 0.17, F.BLANC)
			for z in [-0.5, 0.5]:
				F.sphere(s, 0.085, r + Vector3(0, 0, z), F.OR)
			# Le Temple à venir.
			var t := F.groupe(p, Vector3(4.3, 0, -2.8), "Temple")
			var clair := Color("f1dfbb")
			for i in 3:
				F.boite(t, Vector3(4.6 - i * 0.5, 0.2, 3.2 - i * 0.5), Vector3(0, 0.1 + i * 0.2, 0), F.PIERRE if i % 2 else clair.darkened(0.12))
			F.boite(t, Vector3(3.0, 2.6, 1.8), Vector3(0, 1.9, -0.2), clair)
			F.boite(t, Vector3(3.3, 0.2, 2.0), Vector3(0, 3.3, -0.2), F.PIERRE)
			var fronton := F.groupe(t, Vector3(0, 3.4, -0.2))
			fronton.scale = Vector3(1, 0.42, 1)
			var pignon := F.boite(fronton, Vector3(2.33, 2.33, 1.9), Vector3.ZERO, clair)
			pignon.rotation.z = PI / 4
			F.boite(t, Vector3(0.9, 1.8, 0.1), Vector3(0, 1.5, 0.72), F.NUIT)
			F.boite(t, Vector3(1.1, 0.14, 0.14), Vector3(0, 2.45, 0.74), F.OR)
			for x in [-0.95, 0.95]:
				F.cylindre(t, 0.24, 0.16, Vector3(x, 0.6, 1.05), F.OR)
				F.cylindre(t, 0.17, 2.3, Vector3(x, 0.7, 1.05), F.OR)
				F.sphere(t, 0.26, Vector3(x, 3.05, 1.05), F.OR, Vector3(1, 0.7, 1))
		"fin":
			for i in 3:
				var halo := F.anneau(p, 1.75 + 0.25 * i, 0.03, Vector3(1.55, 1.55, -0.5), Color("ffe48a"), true)
				halo.name = "Halo%d" % i
				halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var harpe := F.groupe(p, Vector3(0.25, 0, 0), "Harpe")
			harpe.scale = Vector3.ONE * 0.8
			F.boite(harpe, Vector3(2.9, 0.3, 1.2), Vector3(1.62, 0.15, 0), F.ENCRE)
			var a := Vector3(0.5, 0.3, 0)
			var b := Vector3(1.0, 2.0, 0)
			var c := Vector3(2.6, 3.3, 0)
			var d := Vector3(2.75, 0.3, 0)
			for cote in [[a, b], [b, c], [c, d], [a, d]]:
				F.barre(harpe, cote[0], cote[1], 0.2, F.OR)
			F.sphere(harpe, 0.24, c, F.OR)
			for i in 9:
				var x := 1.05 + i * 0.19
				F.barre(harpe, Vector3(x, 0.35, 0), Vector3(x, 2.0 + (x - 1.0) * 0.8, 0), 0.025, F.BLANC).name = "Corde%d" % i
			var couronne := F.couronne(p, Vector3(1.3, 3.0, 0), 0.42)
			F.anneau(couronne, 0.75, 0.025, Vector3(0, 0.15, 0), Color("ffe48a"), true).name = "Aureole"
			_halos(p, 0.0)
		_:
			return false
	return true

static func _oiseaux(p: Node3D, t: float) -> void:
	for i in 5:
		var o: Node3D = p.get_node("Oiseau%d" % i)
		var x := 9.0 - fposmod(t * (0.55 + 0.07 * i) + i * 3.7, 17.0)
		o.position = Vector3(x, 4.3 + 0.28 * (i % 3) + 0.12 * sin(t * 0.9 + i), -5.0 - i * 0.6)
		var batte := 0.25 + 0.5 * sin(t * 5.0 + i * 1.3)
		(o.get_node("Aile0") as Node3D).rotation.z = -batte
		(o.get_node("Aile1") as Node3D).rotation.z = batte

static func _halos(p: Node3D, t: float) -> void:
	for i in 3:
		var halo: Node3D = p.get_node("Halo%d" % i)
		halo.rotation = Vector3(PI / 2, 0, 0)
		halo.scale = Vector3.ONE * (1.0 + 0.06 * sin(t * 1.8 - i * 0.9))
	var aureole: Node3D = p.get_node("Couronne/Aureole")
	aureole.scale = Vector3.ONE * (1.0 + 0.1 * sin(t * 2.4))
	var couronne: Node3D = p.get_node("Couronne")
	couronne.position.y = 3.0 + 0.05 * sin(t * 1.2)
	couronne.basis = Basis(Vector3.RIGHT, 0.45) * Basis(Vector3.UP, t * 0.4)

static func animer(scene: String, p: Node3D, etat: Dictionary) -> void:
	match scene:
		"porte":
			_oiseaux(p, etat.temps)
		"fin":
			_halos(p, etat.temps)
