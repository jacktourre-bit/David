extends RefCounted

# Briques de construction des décors 3D : volumes simples en aplats de couleur.
# Unités : 1 = environ un mètre. David mesure 2,5. Le sol est à y = 0.
# Les personnages regardent vers -x, c’est-à-dire vers David.

const ENCRE := Color("142432")
const NUIT := Color("0d1925")
const PETROLE := Color("244752")
const BLANC := Color("fff3d4")
const OR := Color("ffd176")
const OCRE := Color("ba613c")
const TERRE := Color("773b34")
const OLIVE := Color("344e44")
const BRUME := Color("e6ad76")
const TURQUOISE := Color("80ebcb")
const PEAU := Color("c98d5e")
const PIERRE := Color("c9a27a")
const BOIS := Color("5a3a26")

static var _matieres := {}

# « lumineux » : la couleur ne dépend plus de l’éclairage (flammes, auréoles, lune).
static func matiere(c: Color, lumineux := false) -> StandardMaterial3D:
	var cle := [c, lumineux]
	if not _matieres.has(cle):
		var m := StandardMaterial3D.new()
		m.albedo_color = c
		m.roughness = 1.0
		if lumineux:
			m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		if c.a < 1.0:
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_matieres[cle] = m
	return _matieres[cle]

static func _poser(parent: Node, maillage: Mesh, pos: Vector3, c: Color, lumineux: bool) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = maillage
	n.material_override = matiere(c, lumineux)
	n.position = pos
	parent.add_child(n)
	return n

# Nœud vide servant de pivot ou de groupe.
static func groupe(parent: Node, pos := Vector3.ZERO, nom := "") -> Node3D:
	var n := Node3D.new()
	if nom != "":
		n.name = nom
	n.position = pos
	parent.add_child(n)
	return n

# « pos » est le centre de la boîte.
static func boite(parent: Node, taille: Vector3, pos: Vector3, c: Color, lumineux := false) -> MeshInstance3D:
	var m := BoxMesh.new()
	m.size = taille
	return _poser(parent, m, pos, c, lumineux)

# « pos » est le centre. « echelle » aplatit ou étire la sphère.
static func sphere(parent: Node, rayon: float, pos: Vector3, c: Color, echelle := Vector3.ONE, lumineux := false) -> MeshInstance3D:
	var m := SphereMesh.new()
	m.radius = rayon
	m.height = rayon * 2
	m.radial_segments = 20
	m.rings = 10
	var n := _poser(parent, m, pos, c, lumineux)
	n.scale = echelle
	return n

# « pos » est le centre de la base. rayon_haut = 0 donne un cône.
static func cylindre(parent: Node, rayon: float, hauteur: float, pos: Vector3, c: Color, rayon_haut := -1.0, lumineux := false) -> MeshInstance3D:
	var m := CylinderMesh.new()
	m.bottom_radius = rayon
	m.top_radius = rayon if rayon_haut < 0 else rayon_haut
	m.height = hauteur
	m.radial_segments = 20
	m.rings = 1
	return _poser(parent, m, pos + Vector3(0, hauteur * 0.5, 0), c, lumineux)

static func cone(parent: Node, rayon: float, hauteur: float, pos: Vector3, c: Color, lumineux := false) -> MeshInstance3D:
	return cylindre(parent, rayon, hauteur, pos, c, 0.0, lumineux)

# Tige entre deux points : lance, bras, corde, poutre.
static func barre(parent: Node, a: Vector3, b: Vector3, epaisseur: float, c: Color, lumineux := false) -> MeshInstance3D:
	var m := CylinderMesh.new()
	m.bottom_radius = epaisseur * 0.5
	m.top_radius = epaisseur * 0.5
	m.height = maxf(a.distance_to(b), 0.001)
	m.radial_segments = 8
	m.rings = 1
	var n := _poser(parent, m, (a + b) * 0.5, c, lumineux)
	var axe := (b - a).normalized()
	if absf(axe.dot(Vector3.UP)) < 0.999:
		n.quaternion = Quaternion(Vector3.UP, axe)
	return n

# Anneau horizontal centré sur « pos » (auréole, margelle, cercle au sol).
static func anneau(parent: Node, rayon: float, epaisseur: float, pos: Vector3, c: Color, lumineux := false) -> MeshInstance3D:
	var m := TorusMesh.new()
	m.inner_radius = rayon - epaisseur
	m.outer_radius = rayon
	m.rings = 28
	m.ring_segments = 8
	return _poser(parent, m, pos, c, lumineux)

# Couronne posée sur « pos » (centre de la base).
static func couronne(parent: Node, pos: Vector3, rayon := 0.2) -> Node3D:
	var g := groupe(parent, pos, "Couronne")
	cylindre(g, rayon, rayon * 0.45, Vector3.ZERO, OR)
	for i in 6:
		var a := TAU * i / 6.0
		cone(g, rayon * 0.24, rayon * 0.6, Vector3(cos(a) * rayon * 0.8, rayon * 0.4, sin(a) * rayon * 0.8), OR)
	return g

# Silhouette debout de hauteur « h », pieds en « pos », tournée vers -x.
# Enfants utiles : « Tete », « BrasAvant » et « BrasArriere » (pivots à l’épaule,
# bras pendant vers le bas : tourner le pivot autour de z pour le lever vers David).
static func personnage(parent: Node, pos: Vector3, robe: Color, peau: Color, coiffe: Color, h := 2.3, nom := "") -> Node3D:
	var g := groupe(parent, pos, nom)
	cylindre(g, h * 0.2, h * 0.74, Vector3.ZERO, robe, h * 0.1)
	cylindre(g, h * 0.21, h * 0.08, Vector3.ZERO, robe.darkened(0.25))
	var tete := groupe(g, Vector3(0, h * 0.84, 0), "Tete")
	sphere(tete, h * 0.115, Vector3.ZERO, peau)
	sphere(tete, h * 0.125, Vector3(h * 0.03, h * 0.025, 0), coiffe)
	for z in [-1, 1]:
		sphere(tete, h * 0.014, Vector3(-h * 0.105, h * 0.01, z * h * 0.045), NUIT)
	for z in [-1, 1]:
		var bras := groupe(g, Vector3(0, h * 0.7, z * h * 0.13), "BrasAvant" if z == 1 else "BrasArriere")
		barre(bras, Vector3.ZERO, Vector3(0, -h * 0.3, 0), h * 0.06, robe.darkened(0.12))
		sphere(bras, h * 0.04, Vector3(0, -h * 0.32, 0), peau)
	return g

# Mouton du troupeau, pattes en « pos ».
static func mouton(parent: Node, pos: Vector3) -> Node3D:
	var g := groupe(parent, pos)
	sphere(g, 0.34, Vector3(0, 0.52, 0), BLANC, Vector3(1.3, 1, 1))
	sphere(g, 0.17, Vector3(0.48, 0.62, 0), ENCRE)
	for x in [-0.25, 0.25]:
		for z in [-0.14, 0.14]:
			cylindre(g, 0.04, 0.3, Vector3(x, 0, z), NUIT)
	return g

# Arbre trapu, tronc en « pos ».
static func olivier(parent: Node, pos: Vector3, h := 3.4) -> Node3D:
	var g := groupe(parent, pos)
	cylindre(g, h * 0.07, h * 0.6, Vector3.ZERO, ENCRE, h * 0.045)
	for i in 6:
		var a := i * 1.9
		sphere(g, h * (0.2 + 0.04 * sin(i * 2.3)), Vector3(cos(a) * h * 0.2, h * (0.68 + 0.07 * sin(i * 1.3)), sin(a) * h * 0.2), Color("3b5140") if i % 2 else ENCRE)
	return g

static func cypres(parent: Node, pos: Vector3, h := 1.6) -> MeshInstance3D:
	return cone(parent, h * 0.17, h, pos, PETROLE)
