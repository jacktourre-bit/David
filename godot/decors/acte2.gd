extends RefCounted

# Décors de l’acte II : la fuite devant Saül. Voir decors/acte1.gd pour le modèle
# (repère, nœud « Cible », dictionnaire « etat »).

const F := preload("res://formes.gd")

const POURPRE := Color("5b2d4e")
const MANTEAU := Color("8a4576")
const ROCHE := Color("2a2f3d")
const ROCHE_CLAIRE := Color("4a5063")
const FLAMMES := [Color("ffd176"), Color("ff9a3c"), Color("e8552d")]

# Trajet de la lance de Saül : battement 0 → 1.
const LANCE_DEPART := Vector3(3.3, 1.7, 0.35)
const LANCE_ARRIVEE := Vector3(-4.5, 1.7, 0.35)

# Cône de base « a » et de pointe « b » (fer de lance, stalactite).
static func pointe(parent: Node, a: Vector3, b: Vector3, rayon: float, c: Color, lumineux := false) -> MeshInstance3D:
	var n := F.cone(parent, rayon, maxf(a.distance_to(b), 0.001), Vector3.ZERO, c, lumineux)
	n.position = (a + b) * 0.5
	var axe := (b - a).normalized()
	if axe.dot(Vector3.UP) < -0.999:
		n.rotation.x = PI
	elif axe.dot(Vector3.UP) < 0.999:
		n.quaternion = Quaternion(Vector3.UP, axe)
	return n

# Lance couchée le long de x, fer vers -x, centrée sur l’origine du groupe.
static func lance(parent: Node, pos: Vector3, nom: String) -> Node3D:
	var g := F.groupe(parent, pos, nom)
	F.barre(g, Vector3(-0.9, 0, 0), Vector3(1.1, 0, 0), 0.07, F.BOIS)
	pointe(g, Vector3(-0.85, 0, 0), Vector3(-1.35, 0, 0), 0.11, F.BLANC)
	return g

static func construire(scene: String, p: Node3D) -> bool:
	match scene:
		"lance":
			# Trône sur son estrade.
			F.boite(p, Vector3(2.6, 0.25, 2.0), Vector3(4.4, 0.12, -0.4), F.TERRE)
			F.boite(p, Vector3(0.35, 3.4, 1.6), Vector3(5.3, 1.95, -0.4), F.ENCRE)
			F.boite(p, Vector3(0.4, 0.3, 1.8), Vector3(5.3, 3.65, -0.4), F.OR)
			F.boite(p, Vector3(1.0, 0.9, 1.5), Vector3(4.7, 0.7, -0.4), F.ENCRE)
			for z in [-1.2, 0.4]:
				F.boite(p, Vector3(1.0, 0.5, 0.2), Vector3(4.7, 1.35, z), F.OR)
			var saul := F.personnage(p, Vector3(3.55, 0.25, -0.2), POURPRE, F.TERRE, F.NUIT, 2.4, "Saul")
			F.couronne(saul, Vector3(0, 2.28, 0))
			var bras: Node3D = saul.get_node("BrasAvant")
			bras.rotation.z = -1.3
			# Lance tenue, prête à partir : cachée pendant que l’autre vole.
			var tenue := lance(p, Vector3(2.8, 1.1, 0.33), "LanceTenue")
			tenue.rotation.z = -PI / 2
			lance(p, LANCE_DEPART, "LanceVol").visible = false
			# Repère du temps juste : là où passe la lance à battement = 0,5.
			var repere := F.groupe(p, LANCE_DEPART.lerp(LANCE_ARRIVEE, 0.5), "Repere")
			var cercle := F.anneau(repere, 0.3, 0.035, Vector3.ZERO, F.TURQUOISE, true)
			cercle.rotation.x = PI / 2
			var losange := F.boite(repere, Vector3(0.16, 0.16, 0.03), Vector3(0, 0.55, 0), F.TURQUOISE, true)
			losange.rotation.z = PI / 4
		"grotte":
			# Parois : masses sombres derrière la scène et voûte au-dessus.
			for i in 7:
				var x := -8.0 + i * 2.9
				F.sphere(p, 1.0, Vector3(x, 0.4, -3.2 - (i % 2) * 0.8), ROCHE if i % 2 else Color("23283a"), Vector3(2.6, 6.5, 1.4))
			F.boite(p, Vector3(26, 1.6, 6), Vector3(0, 5.9, -1.2), ROCHE)
			# Deux piliers masquent les oliviers de la vallée.
			F.sphere(p, 1.0, Vector3(8.0, 0.4, -0.7), ROCHE, Vector3(2.2, 6.5, 1.2))
			F.sphere(p, 1.0, Vector3(-8.0, 0.4, -0.3), ROCHE, Vector3(2.2, 6.5, 1.2))
			for i in 13:
				var x := -7.6 + i * 1.22 + sin(i * 2.1) * 0.3
				var z := -1.6 + (i * 7 % 5) * 0.45
				var h := 0.9 + (i * 5 % 7) * 0.22
				pointe(p, Vector3(x, 5.2, z), Vector3(x, 5.2 - h, z), 0.26 + (i % 3) * 0.07, ROCHE_CLAIRE if i % 3 == 0 else ROCHE)
			for r in [[Vector3(0.4, 0.1, -1.3), 0.6], [Vector3(-1.6, 0.0, -1.7), 0.45], [Vector3(5.6, 0.2, -1.1), 0.8], [Vector3(2.4, 0.0, -1.6), 0.4], [Vector3(-6.2, 0.1, -1.0), 0.7]]:
				F.sphere(p, r[1], r[0], ROCHE_CLAIRE, Vector3(1.4, 0.8, 1.1))
			# Saül endormi, pieds vers David, tête à droite sur une pierre.
			var saul := F.groupe(p, Vector3(3.6, 0, 0.2), "Saul")
			F.sphere(saul, 0.4, Vector3(0, 0.36, 0), MANTEAU, Vector3(2.7, 0.95, 1.3))
			F.sphere(saul, 0.3, Vector3(-0.2, 0.5, 0), MANTEAU.lightened(0.15), Vector3(1.6, 0.9, 1.2))
			F.sphere(saul, 0.41, Vector3(0.45, 0.36, 0), F.OR, Vector3(0.18, 0.97, 1.32))
			F.sphere(saul, 0.34, Vector3(1.45, 0.2, 0), ROCHE_CLAIRE, Vector3(1.2, 0.6, 1.2))
			F.sphere(saul, 0.26, Vector3(1.3, 0.55, 0), F.TERRE)
			F.sphere(saul, 0.27, Vector3(1.36, 0.58, -0.04), F.NUIT)
			F.barre(saul, Vector3(0.5, 0.6, 0.38), Vector3(-0.1, 0.25, 0.5), 0.15, MANTEAU.darkened(0.12))
			F.sphere(saul, 0.09, Vector3(-0.15, 0.2, 0.52), F.TERRE)
			for z in [-0.14, 0.14]:
				F.sphere(saul, 0.11, Vector3(-1.12, 0.14, z), F.TERRE, Vector3(1.5, 1, 1))
			# Le pan du manteau, clair et bordé d’or, traîne vers David.
			var pan := F.groupe(p, Vector3(1.55, 0, 0.45), "Pan")
			F.boite(pan, Vector3(1.5, 0.06, 0.9), Vector3(0, 0.05, 0), F.BLANC)
			F.boite(pan, Vector3(0.12, 0.08, 0.96), Vector3(-0.75, 0.05, 0), F.OR)
			for z in [-0.45, 0.45]:
				F.boite(pan, Vector3(1.6, 0.08, 0.08), Vector3(-0.02, 0.05, z), F.OR)
			F.barre(pan, Vector3(0.7, 0.06, 0), Vector3(1.4, 0.4, -0.2), 0.5, MANTEAU)
			F.couronne(p, Vector3(4.3, 0, 1.1), 0.24)
			F.barre(p, Vector3(5.35, 0, -0.5), Vector3(5.2, 3.1, -0.5), 0.07, F.BOIS)
			pointe(p, Vector3(5.2, 3.1, -0.5), Vector3(5.176, 3.6, -0.5), 0.11, F.BLANC)
			F.sphere(p, 0.24, Vector3(5.75, 0.26, 0.4), F.OCRE, Vector3(1, 1.1, 1))
			F.cylindre(p, 0.09, 0.2, Vector3(5.75, 0.46, 0.4), F.OCRE, 0.12)
		"abigail":
			var a := F.personnage(p, Vector3(1.9, 0, 0.1), Color("9c4a5a"), F.PEAU, F.BLANC, 2.3, "Abigail")
			# Voile blanc qui tombe dans le dos.
			F.barre(a, Vector3(0.14, 2.05, 0), Vector3(0.36, 0.95, 0), 0.42, F.BLANC)
			F.cylindre(a, 0.36, 0.1, Vector3(0, 1.05, 0), F.OR)
			for nom in ["BrasAvant", "BrasArriere"]:
				var bras: Node3D = a.get_node(nom)
				bras.rotation.z = -1.15
			var panier := F.groupe(p, Vector3(1.08, 1.12, 0.1), "Panier")
			F.cylindre(panier, 0.26, 0.26, Vector3.ZERO, F.BOIS, 0.36)
			F.anneau(panier, 0.38, 0.05, Vector3(0, 0.26, 0), Color("8a5a36"))
			for i in 5:
				var ang := TAU * i / 5.0
				F.sphere(panier, 0.15, Vector3(cos(ang) * 0.17, 0.32, sin(ang) * 0.17), F.OR if i % 2 else F.PIERRE, Vector3(1.2, 0.75, 1))
			F.sphere(panier, 0.15, Vector3(0, 0.42, 0), F.OR, Vector3(1.2, 0.75, 1))
			# L’âne chargé, tête vers David.
			var ane := F.groupe(p, Vector3(4.25, 0, -0.7), "Ane")
			var gris := Color("8d8a86")
			var gris_fonce := Color("5f5d5c")
			F.sphere(ane, 0.5, Vector3(0, 1.15, 0), gris, Vector3(1.9, 1, 1))
			F.barre(ane, Vector3(-0.7, 1.25, 0), Vector3(-1.15, 1.75, 0), 0.36, gris)
			F.sphere(ane, 0.24, Vector3(-1.3, 1.8, 0), gris, Vector3(1.6, 1, 1))
			F.sphere(ane, 0.15, Vector3(-1.6, 1.72, 0), F.BLANC, Vector3(1.1, 1, 1))
			F.sphere(ane, 0.04, Vector3(-1.4, 1.9, 0.2), F.NUIT)
			for z in [-0.12, 0.12]:
				pointe(ane, Vector3(-1.12, 1.95, z), Vector3(-1.0, 2.5, z * 1.6), 0.09, gris_fonce)
			F.barre(ane, Vector3(0.9, 1.25, 0), Vector3(1.15, 0.6, 0), 0.07, gris_fonce)
			for x in [-0.62, 0.62]:
				for z in [-0.22, 0.22]:
					F.barre(ane, Vector3(x, 0.9, z), Vector3(x, 0.06, z), 0.15, gris_fonce if z < 0 else gris)
					F.cylindre(ane, 0.09, 0.08, Vector3(x, 0, z), F.NUIT)
			# Bât : couverture, paniers de chaque côté, outres par-dessus.
			F.sphere(ane, 0.52, Vector3(0.05, 1.3, 0), Color("9c4a5a").darkened(0.2), Vector3(1.1, 0.85, 1.05))
			for z in [-0.6, 0.6]:
				F.cylindre(ane, 0.24, 0.5, Vector3(0.05, 0.95, z), F.BOIS, 0.32)
				F.anneau(ane, 0.34, 0.05, Vector3(0.05, 1.45, z), Color("8a5a36"))
				F.sphere(ane, 0.2, Vector3(0.05, 1.5, z), F.OR, Vector3(1.2, 0.7, 1.2))
			for x in [-0.25, 0.4]:
				F.sphere(ane, 0.25, Vector3(x, 1.85, 0), F.TERRE, Vector3(1, 1.25, 1))
				F.cylindre(ane, 0.06, 0.16, Vector3(x, 2.12, 0), F.NUIT)
		"pillard":
			# Tsiklag en flammes à l’arrière-plan.
			for i in 6:
				var x := -7.5 + i * 3.1
				var z := -7.0 - (i % 3) * 1.2
				var h := 2.4 + (i * 7 % 4) * 0.5
				F.boite(p, Vector3(2.4, h, 2.0), Vector3(x, h * 0.5, z), Color("3a2a2e"))
				F.boite(p, Vector3(0.5, 0.8, 0.1), Vector3(x - 0.3, h * 0.55, z + 1.02), FLAMMES[1], true)
				var feu := F.groupe(p, Vector3(x + 0.2, h - 0.1, z + 0.3), "Feu%d" % i)
				pointe(feu, Vector3(0, 0, 0), Vector3(0.1, 2.6, 0), 0.95, FLAMMES[2], true)
				pointe(feu, Vector3(-0.35, 0, 0.3), Vector3(-0.5, 1.9, 0.3), 0.65, FLAMMES[1], true)
				pointe(feu, Vector3(0.3, 0, 0.5), Vector3(0.35, 1.3, 0.5), 0.45, FLAMMES[0], true)
				var fumee := F.groupe(p, Vector3(x + 0.4, h + 2.2, z - 0.6), "Fumee%d" % i)
				for k in 4:
					F.sphere(fumee, 0.8 + k * 0.28, Vector3(k * 0.55, k * 1.15, 0), Color("2b2430") if k % 2 else Color("3a3038"))
			# Le pillard : l’origine du groupe est son torse.
			var c := F.groupe(p, Vector3.ZERO, "Cible")
			var sable := Color("e3bd7c")
			var sable_fonce := Color("b8894e")
			F.sphere(c, 0.5, Vector3(0, -0.72, 0), sable, Vector3(1.9, 0.85, 0.85))
			F.sphere(c, 0.38, Vector3(-0.1, -0.42, 0), sable, Vector3(1.2, 1, 0.8))
			F.barre(c, Vector3(0.8, -0.7, 0), Vector3(1.3, 0.05, 0), 0.26, sable)
			F.sphere(c, 0.2, Vector3(1.45, 0.12, 0), sable, Vector3(1.7, 0.9, 0.9))
			F.sphere(c, 0.04, Vector3(1.5, 0.2, 0.17), F.NUIT)
			F.sphere(c, 0.07, Vector3(1.22, 0.3, 0.1), sable_fonce)
			F.barre(c, Vector3(-0.92, -0.65, 0), Vector3(-1.15, -1.1, 0), 0.06, sable_fonce)
			for i in 4:
				var patte := F.groupe(c, Vector3(-0.62 + (i >> 1) * 1.25, -0.8, 0.18 if i % 2 else -0.18), "Patte%d" % i)
				F.barre(patte, Vector3.ZERO, Vector3(0, -0.62, 0), 0.13, sable if i % 2 else sable_fonce)
				F.sphere(patte, 0.09, Vector3(0, -0.6, 0), sable_fonce, Vector3(1.3, 0.6, 1.2))
			# Selle, butin et cavalier.
			F.sphere(c, 0.4, Vector3(-0.1, -0.38, 0), F.OCRE, Vector3(1.25, 0.7, 1.0))
			F.sphere(c, 0.24, Vector3(-0.75, -0.55, 0.36), F.TERRE, Vector3(1, 1.2, 0.8))
			F.cylindre(c, 0.3, 0.75, Vector3(0, -0.35, 0), F.ENCRE, 0.2)
			F.cylindre(c, 0.31, 0.1, Vector3(0, -0.1, 0), Color("c0392b"))
			F.sphere(c, 0.2, Vector3(0.03, 0.58, 0), F.TERRE)
			F.sphere(c, 0.22, Vector3(-0.02, 0.64, 0), Color("c0392b"), Vector3(1, 0.8, 1))
			F.barre(c, Vector3(-0.15, 0.6, 0), Vector3(-0.6, 0.35, 0), 0.12, Color("c0392b"))
			F.sphere(c, 0.035, Vector3(0.2, 0.58, 0.1), F.NUIT)
			F.barre(c, Vector3(0, 0.25, 0.24), Vector3(0.45, 0.75, 0.3), 0.11, F.ENCRE)
			F.barre(c, Vector3(0.45, 0.75, 0.3), Vector3(0.2, 1.45, 0.3), 0.06, F.BLANC)
			F.barre(c, Vector3(0.05, 0.2, 0.24), Vector3(0.6, -0.2, 0.28), 0.1, F.ENCRE)
			F.barre(c, Vector3(0.6, -0.2, 0.28), Vector3(1.25, 0.0, 0.1), 0.025, F.NUIT)
		_:
			return false
	return true

static func animer(scene: String, p: Node3D, etat: Dictionary) -> void:
	match scene:
		"lance":
			var vol: Node3D = p.get_node("LanceVol")
			var tenue: Node3D = p.get_node("LanceTenue")
			var repere: Node3D = p.get_node("Repere")
			var bras: Node3D = p.get_node("Saul/BrasAvant")
			var b: float = etat.battement
			vol.visible = etat.action
			tenue.visible = not etat.action
			repere.visible = etat.action
			vol.position = LANCE_DEPART.lerp(LANCE_ARRIVEE, b)
			repere.scale = Vector3.ONE * (1.0 + 0.1 * sin(etat.temps * 5.0))
			# Le bras du roi suit le jet, puis se réarme.
			bras.rotation.z = lerpf(-1.3, -2.3, smoothstep(0.55, 1.0, b)) if etat.action else -1.3
		"grotte":
			# Saül respire dans son sommeil.
			var saul: Node3D = p.get_node("Saul")
			saul.scale.y = 1.0 + 0.04 * sin(etat.temps * 1.4)
		"abigail":
			var panier: Node3D = p.get_node("Panier")
			panier.position.y = 1.12 + 0.03 * sin(etat.temps * 1.8)
		"pillard":
			for i in 4:
				var patte: Node3D = p.get_node("Cible/Patte%d" % i)
				patte.rotation.z = 0.5 * sin(etat.duree * 9.0 + (PI if i >> 1 else 0.0)) * (1 if i % 2 else -1)
			for i in 6:
				var feu: Node3D = p.get_node("Feu%d" % i)
				feu.scale = Vector3(1.0 + 0.12 * sin(etat.temps * 7.0 + i * 1.7), 1.0 + 0.22 * sin(etat.temps * 9.0 + i * 2.3), 1.0)
				var fumee: Node3D = p.get_node("Fumee%d" % i)
				fumee.rotation.z = -0.25 + 0.08 * sin(etat.temps * 0.8 + i)
