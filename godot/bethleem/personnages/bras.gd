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
	# Redresser le scan autour du crâne et aligner le regard sur la marche.
	var regard := Basis(Vector3.BACK,0.165)*Basis.from_euler(Vector3(-0.265,-0.875,-0.19))
	var pivot := Vector3(-0.15,1.79,0.071)
	for i in points.size():
		var p := points[i]
		if p.y >= 1.647:
			var tete := regard*(p-pivot)+Vector3(-0.090,1.765,0.046)
			var raccord := smoothstep(1.647,1.681,p.y)
			points[i] = Vector3(-0.12,1.636,0.05).lerp(tete,raccord)
			normales[i] = regard*normales[i]
			continue
		if p.y < 0.665:
			continue
		# Retirer la fronde et les surfaces sous le lin qui traverseraient
		# le vêtement pendant la marche, y compris les doigts soudés à la cuisse.
		if p.x < -0.293 and p.y >= 0.868 and p.y < 1.39:
			miroir[i] = points.size()
			var ecart := 0.048 * (1.0-smoothstep(0.88,1.34,p.y))
			# Faire rentrer la coupe du poignet dans le nouveau carpe.
			var transition := smoothstep(0.87,0.933,p.y)
			var centre := Vector3(-0.362,p.y,0.141)
			if p.y < 0.933:
				var radial := (p-centre).normalized()
				normales[i] = radial.lerp(normales[i],transition).normalized()
			p = centre.lerp(p,lerpf(0.63,1.0,transition))
			points[i] = p-Vector3.RIGHT*ecart
			points.append(Vector3(-p.x-0.202+ecart,p.y+0.012,p.z))
			normales.append(normales[i].bounce(Vector3.RIGHT))
			for k in 4:
				os.append(bras)
				poids.append(1.0 if k == 0 else 0.0)
				if p.y < 1.01:
					os[i*4+k] = avant
					poids[i*4+k] = 1.0 if k == 0 else 0.0
		else:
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
	_volume(a,liens["Neck"],Vector3(-0.125,1.549,0.048),Vector2(0.064,0.069),Vector3(0.006,0.129,0.009))
	_main(a,1,bras)
	_main(a,-1,avant)
	var resultat := ArrayMesh.new()
	resultat.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
	return resultat

# Un seul maillage continu par main. Le reflet inverse aussi le sens des faces.
static func _main(a: Array, sens: int, lien: int) -> void:
	var main := preload("res://bethleem/personnages/main.obj").surface_get_arrays(0)
	var origine := Vector3(-0.101+sens*0.309,0.883+sens*0.006,0.142)
	var debut: int = a[Mesh.ARRAY_VERTEX].size()
	var repere := Basis(Vector3.UP,0.19).scaled(Vector3(sens,1,1))
	var sommets: PackedVector3Array = main[Mesh.ARRAY_VERTEX]
	var normales: PackedVector3Array = main[Mesh.ARRAY_NORMAL]
	for i in sommets.size():
		a[Mesh.ARRAY_VERTEX].append(origine+repere*sommets[i])
		var radial := Vector3(sommets[i].x,0,sommets[i].z).normalized()
		var raccord := smoothstep(-0.02,0.01,sommets[i].y)
		a[Mesh.ARRAY_NORMAL].append(repere*normales[i].lerp(radial,raccord).normalized())
		for k in 4:
			a[Mesh.ARRAY_BONES].append(lien)
			a[Mesh.ARRAY_WEIGHTS].append(1.0 if k == 0 else 0.0)
	var indices: PackedInt32Array = main[Mesh.ARRAY_INDEX]
	if sens < 0:
		indices.reverse()
	for indice in indices:
		a[Mesh.ARRAY_INDEX].append(debut+indice)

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
