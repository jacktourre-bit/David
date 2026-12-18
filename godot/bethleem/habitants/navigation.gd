extends RefCounted

# Tracer les passages au sol à partir des mêmes emprises que les collisions.
# Les découpes suivent les bords des obstacles. Pas de cuisson de géométrie
# au lancement du jeu, ni de quadrillage fin dans les espaces vides.
const MARGE := 0.38
const MAILLE := 0.25

static func region(limites: Rect2, obstacles: Array[Rect2]) -> NavigationRegion3D:
	var xs := {limites.position.x: true, limites.end.x: true}
	var zs := {limites.position.y: true, limites.end.y: true}
	var exclus: Array[Rect2] = []
	for emprise in obstacles:
		var marge := emprise.grow(MARGE)
		if not limites.intersects(marge):
			continue
		# Nœuds alignés sur la résolution de la carte de navigation.
		var debut := (marge.position / MAILLE).floor() * MAILLE
		var fin := (marge.end / MAILLE).ceil() * MAILLE
		var bloc := limites.intersection(Rect2(debut, fin - debut))
		exclus.append(bloc)
		xs[bloc.position.x] = true
		xs[bloc.end.x] = true
		zs[bloc.position.y] = true
		zs[bloc.end.y] = true
	var x := xs.keys()
	var z := zs.keys()
	x.sort()
	z.sort()
	var sommets := PackedVector3Array()
	for ligne in z:
		for colonne in x:
			sommets.append(Vector3(colonne, 0, ligne))

	var surface := NavigationMesh.new()
	surface.vertices = sommets
	var largeur := x.size()
	for j in z.size() - 1:
		for i in largeur - 1:
			var centre := Vector2(x[i] + x[i + 1], z[j] + z[j + 1]) / 2
			if _occupe(centre, exclus):
				continue
			var k := j * largeur + i
			surface.add_polygon(PackedInt32Array([k, k + largeur, k + largeur + 1, k + 1]))

	var sol := NavigationRegion3D.new()
	sol.use_edge_connections = false
	sol.navigation_mesh = surface
	return sol

static func _occupe(centre: Vector2, exclus: Array[Rect2]) -> bool:
	for bloc in exclus:
		if bloc.has_point(centre):
			return true
	return false
