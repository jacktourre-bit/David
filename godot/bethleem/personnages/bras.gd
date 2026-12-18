extends RefCounted

const Prise := preload("res://bethleem/personnages/prise.gd")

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
	_cou(a,liens["Neck"])
	_main(a,1,bras,liens)
	_main(a,-1,avant,liens)
	# Ombres locales précalculées, sans passe de rendu supplémentaire.
	var patine := preload("res://bethleem/personnages/patine.res") as Image
	var couleurs := patine.get_data()
	var total: int = a[Mesh.ARRAY_VERTEX].size()
	if couleurs.size() >= total*4 and couleurs.size() < total*4+1024:
		var teintes := PackedColorArray()
		teintes.resize(total)
		for i in total:
			var gris := couleurs[i*4]/255.0
			teintes[i] = Color(gris,gris,gris)
		a[Mesh.ARRAY_COLOR] = teintes
	var resultat := ArrayMesh.new()
	resultat.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
	return resultat

# Un seul maillage continu par main. Le reflet inverse aussi le sens des faces.
static func _main(a: Array, sens: int, lien: int, liens: Dictionary) -> void:
	var main := preload("res://bethleem/personnages/main.obj").surface_get_arrays(0)
	var main_locale := Prise.repere(sens)
	var debut: int = a[Mesh.ARRAY_VERTEX].size()
	var repere := main_locale.basis
	var sommets: PackedVector3Array = main[Mesh.ARRAY_VERTEX]
	var normales: PackedVector3Array = main[Mesh.ARRAY_NORMAL]
	for i in sommets.size():
		a[Mesh.ARRAY_VERTEX].append(main_locale*sommets[i])
		var radial := Vector3(sommets[i].x,0,sommets[i].z).normalized()
		var raccord := smoothstep(-0.02,0.01,sommets[i].y)
		a[Mesh.ARRAY_NORMAL].append(repere*normales[i].lerp(radial,raccord).normalized())
		Prise.ponderer(a,sommets[i],sens,lien,liens)
	var indices: PackedInt32Array = main[Mesh.ARRAY_INDEX]
	if sens < 0:
		indices.reverse()
	for indice in indices:
		a[Mesh.ARRAY_INDEX].append(debut+indice)

# La base s'évase sous le col, les deux muscles latéraux remontent vers les oreilles.
static func _section(t: float, angle: float) -> Vector3:
	var base := 1.0-smoothstep(0.0,0.42,t)
	var haut := smoothstep(0.52,1.0,t)
	var relief := exp(-pow((absf(angle)-0.25-1.42*t)/0.25,2))*0.006
	relief += 0.006*exp(-pow(angle/0.34,2)-pow((t-0.51)/0.1,2))
	var largeur := 0.067+0.038*base+0.009*haut+relief
	var profondeur := 0.068+0.019*base+relief
	return Vector3(-0.122+0.006*t+sin(angle)*largeur,1.523+0.18*t,0.045+cos(angle)*profondeur)

static func _cou(a: Array, lien: int) -> void:
	const COTES := 40
	for j in 17:
		for i in COTES:
			var angle := TAU*i/COTES-PI
			var t := j/16.0
			var indice: int = a[Mesh.ARRAY_VERTEX].size()
			var bord := _section(t,angle+0.01)-_section(t,angle-0.01)
			var pente := _section(t+0.01,angle)-_section(t-0.01,angle)
			a[Mesh.ARRAY_VERTEX].append(_section(t,angle))
			a[Mesh.ARRAY_NORMAL].append(bord.cross(pente).normalized())
			for k in 4:
				a[Mesh.ARRAY_BONES].append(lien)
				a[Mesh.ARRAY_WEIGHTS].append(1.0 if k == 0 else 0.0)
			if j > 0:
				var suivant := indice+1 if i < COTES-1 else indice-COTES+1
				for v in [indice-COTES,indice,suivant,suivant,suivant-COTES,indice-COTES]:
					a[Mesh.ARRAY_INDEX].append(v)
