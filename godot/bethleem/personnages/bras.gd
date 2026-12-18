extends RefCounted

# La main du marbre est soudée à la fronde sur l'épaule. Dans le village,
# reconstruire le bras pendant à partir de son homologue et modeler les doigts libres des deux mains.
# Cache partagé entre le portrait et le monde, sans second GLB à télécharger.
static var modele: ArrayMesh

static func adapter(david: MeshInstance3D) -> void:
	if not modele:
		modele = _reconstruire(david)
	david.mesh = modele

static func _reconstruire(david: MeshInstance3D) -> ArrayMesh:
	var a := david.mesh.surface_get_arrays(0)
	var points: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var normales: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	var os: PackedInt32Array = a[Mesh.ARRAY_BONES]
	var poids: PackedFloat32Array = a[Mesh.ARRAY_WEIGHTS]
	var triangles: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	var miroir := PackedInt32Array()
	miroir.resize(points.size())
	var liens := {}
	for i in david.skin.get_bind_count():
		liens[david.skin.get_bind_name(i)] = i
	var bras: int = liens["Arm.L"]
	var avant: int = liens["Forearm.R"]
	for i in points.size():
		var p := points[i]
		if p.y < 0.665 or p.y > 1.65:
			continue
		# Retirer la fronde et les surfaces sous le lin qui traverseraient
		# le vêtement pendant la marche, y compris les doigts soudés à la cuisse.
		if p.x < -0.293 and p.y >= 0.868 and p.y < 1.39:
			miroir[i] = points.size()
			var ecart := 0.048 * (1.0-smoothstep(0.88,1.34,p.y))
			points[i].x -= ecart
			points.append(Vector3(-p.x-0.202+ecart,p.y+0.012,p.z))
			normales.append(normales[i].bounce(Vector3.RIGHT))
			for k in 4:
				os.append(bras)
				poids.append(1.0 if k == 0 else 0.0)
				if p.y < 1.01:
					os[i*4+k] = avant
					poids[i*4+k] = 1.0 if k == 0 else 0.0
		elif p.y < 1.51 or p.x > -0.036 or (p.x > -0.065 and p.z > 0.14):
			miroir[i] = -1
	var sortie := PackedInt32Array()
	sortie.resize(triangles.size())
	var n := 0
	var ajout := PackedInt32Array()
	for i in range(0,triangles.size(),3):
		var x := triangles[i]
		var y := triangles[i+1]
		var z := triangles[i+2]
		if miroir[x] < 0 or miroir[y] < 0 or miroir[z] < 0:
			continue
		sortie[n] = x
		sortie[n+1] = y
		sortie[n+2] = z
		n += 3
		if miroir[x] > 0 and miroir[y] > 0 and miroir[z] > 0:
			ajout.append(miroir[x])
			ajout.append(miroir[z])
			ajout.append(miroir[y])
	sortie.resize(n)
	sortie.append_array(ajout)
	a[Mesh.ARRAY_VERTEX] = points
	a[Mesh.ARRAY_NORMAL] = normales
	a[Mesh.ARRAY_TANGENT] = null
	a[Mesh.ARRAY_BONES] = os
	a[Mesh.ARRAY_WEIGHTS] = poids
	a[Mesh.ARRAY_INDEX] = sortie
	_volume(a,liens["Neck"],Vector3(-0.125,1.549,0.048),Vector2(0.075,0.072),Vector3(0,0.114,0.009))
	_main(a,1,bras)
	_main(a,-1,avant)
	var resultat := ArrayMesh.new()
	resultat.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
	return resultat

# Sections elliptiques du poignet à la paume, puis phalanges légèrement
# repliées vers la cuisse. Le pouce se détache du côté de l'index.
static func _main(a: Array, sens: int, lien: int) -> void:
	var origine := Vector3(-0.101+sens*0.309,0.883+sens*0.006,0.142)
	_volume(a,lien,origine,Vector2(0.036,0.038),Vector3(-sens*0.005,-0.032,0.006))
	_volume(a,lien,origine+Vector3(-sens*0.004,-0.016,0.005),Vector2(0.029,0.049),Vector3(-sens*0.007,-0.092,0.009))
	for i in 4:
		var longueur: float = [0.061,0.077,0.087,0.078][i]
		var base := origine+Vector3(-sens*0.009,-0.071,0.0215*i-0.023)
		var pli := Vector3(-sens*0.009,-longueur*0.57,0.002*(i-1))
		_volume(a,lien,base,Vector2(0.013,0.0115),pli)
		_volume(a,lien,base+pli,Vector2(0.0115,0.0105),Vector3(-sens*0.018,-longueur*0.38,0))
	_volume(a,lien,origine+Vector3(-sens*0.011,-0.026,0.035),Vector2(0.016,0.016),Vector3(-sens*0.025,-0.059,0.024))

static func _volume(a: Array, lien: int, depart: Vector3, rayons: Vector2, axe: Vector3) -> void:
	var base := Vector3.FORWARD.cross(axe).normalized()
	var face := axe.normalized().cross(base)
	for j in 9:
		var t := j*PI/8
		for i in 12:
			var angle := TAU*i/12
			var radial := base*cos(angle)+face*sin(angle)
			var n := radial*sin(t)-axe.normalized()*cos(t)
			var centre := depart.lerp(depart+axe,0.5-0.5*cos(t))
			var decalage := (base*cos(angle)*rayons.x+face*sin(angle)*rayons.y)*pow(maxf(0,sin(t)),0.48)
			var indice: int = a[Mesh.ARRAY_VERTEX].size()
			a[Mesh.ARRAY_VERTEX].append(centre+decalage-axe.normalized()*rayons.x*cos(t)*0.7)
			a[Mesh.ARRAY_NORMAL].append(n)
			for k in 4:
				a[Mesh.ARRAY_BONES].append(lien)
				a[Mesh.ARRAY_WEIGHTS].append(1.0 if k == 0 else 0.0)
			if j > 0:
				var suivant := indice+1 if i < 11 else indice-11
				for v in [indice-12,indice,suivant,suivant,suivant-12,indice-12]:
					a[Mesh.ARRAY_INDEX].append(v)
