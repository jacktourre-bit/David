extends RefCounted

# Passer par le contrôleur du village comme le feraient Safari et le clavier.
static func _toucher(jeu: Node3D, doigt: int, point: Vector2, actif: bool) -> void:
	var geste := InputEventScreenTouch.new()
	geste.index = doigt
	geste.position = point
	geste.pressed = actif
	jeu._input(geste)

static func _glisser(jeu: Node3D, doigt: int, point: Vector2, variation := Vector2.ZERO) -> void:
	var geste := InputEventScreenDrag.new()
	geste.relative = variation
	geste.index = doigt
	geste.position = point
	jeu._input(geste)

static func _touche(jeu: Node3D, code: Key, actif: bool) -> void:
	var touche := InputEventKey.new()
	touche.keycode = code
	touche.pressed = actif
	jeu._input(touche)

static func _attendre(jeu: Node3D, pas: int) -> void:
	for i in pas:
		await jeu.get_tree().physics_frame

static func _controler(ok: bool, detail: String) -> int:
	if ok:
		return 0
	push_error(detail)
	return 1

static func verifier(jeu: Node3D) -> int:
	var erreurs := 0
	var david: CharacterBody3D = jeu.joueur
	var camera: Camera3D = david.camera
	var armature := david.find_child("Skeleton3D", true, false) as Skeleton3D
	var bras := armature.find_bone("Arm.L")
	var bras_au_repos := armature.get_bone_pose_rotation(bras)
	var corps := armature.get_node("David") as MeshInstance3D
	var surface := corps.mesh.surface_get_arrays(0)
	var points: PackedVector3Array = surface[Mesh.ARRAY_VERTEX]
	var liens: PackedInt32Array = surface[Mesh.ARRAY_BONES]
	var main_basse := false
	var droite_basse := false
	for i in range(points.size()-1,-1,-1):
		if points[i].x < -0.33 and points[i].y < 0.8 and corps.skin.get_bind_name(liens[i*4]) == "Forearm.R":
			droite_basse = true
		if points[i].x > 0.15 and points[i].y < 0.8 and corps.skin.get_bind_name(liens[i*4]) == "Arm.L":
			main_basse = true
			if droite_basse: break
	erreurs += _controler(main_basse,"La main gauche descend à hauteur de cuisse")
	erreurs += _controler(droite_basse,"La main droite descend à hauteur de cuisse")
	var tete := armature.find_bone("Head")
	erreurs += _controler(armature.get_bone_pose_rotation(tete).angle_to(armature.get_bone_rest(tete).basis.get_rotation_quaternion()) < 0.03,"La tête garde son axe au repos")
	var cuisse := armature.find_bone("Thigh.R")
	var repos := armature.get_bone_rest(cuisse).basis.get_rotation_quaternion()
	var orientation: float = david.apparence.rotation.y
	jeu.agir("portrait")
	var tour: float = david.apparence.rotation.y
	erreurs += _controler(absf(angle_difference(tour,david.angle+PI)) < 0.001,"Le portrait s’ouvre de face")
	_toucher(jeu, 37, Vector2(640,350), true)
	_glisser(jeu, 37, Vector2(750,350), Vector2(110,0))
	_toucher(jeu, 37, Vector2(750,350), false)
	erreurs += _controler(absf(david.apparence.rotation.y-tour)>0.3, "Tourner la statue au doigt")
	jeu.agir("cadre")
	erreurs += _controler(not jeu.portrait.proche, "Portrait en pied")
	jeu.agir("fermer")
	erreurs += _controler(is_equal_approx(david.apparence.rotation.y,orientation), "Orientation restaurée")
	var depart := Vector3(0, 0, 10.25)
	david.placer(depart, 0.0, false)
	await _attendre(jeu, 2)
	erreurs += _controler(camera.global_position.z > depart.z and camera.global_position.z < 12.0,
			"La caméra reste entre David et le mur de la maison")

	# Deux doigts indépendants, l’un marche et l’autre pivote vers l’est.
	_toucher(jeu, 17, Vector2(154, 558), true)
	_glisser(jeu, 17, Vector2(154, 480))
	await _attendre(jeu, 8)
	var avant := david.position
	erreurs += _controler(armature.get_bone_count() == 67 and armature.get_bone_pose_rotation(cuisse).angle_to(repos) > 0.02, "Les pas de la statue sont animés")
	erreurs += _controler(armature.get_bone_pose_rotation(bras).angle_to(bras_au_repos) > 0.04,"Le bras gauche accompagne le pas")
	erreurs += _controler(avant.z < depart.z - 0.45 and absf(avant.x) < 0.05, "Marche au doigt vers le nord")
	_toucher(jeu, 42, Vector2(775, 355), true)
	_glisser(jeu, 42, Vector2(1089, 355))
	_toucher(jeu, 42, Vector2(1089, 355), false)
	await _attendre(jeu, 8)
	erreurs += _controler(-camera.global_basis.z.x > 0.75, "Rotation de la caméra vers l’est")
	erreurs += _controler(david.position.x > avant.x + 0.45 and absf(david.position.z - avant.z) < 0.05,
			"Le premier doigt continue la marche dans la direction de la caméra")
	_toucher(jeu, 17, Vector2(154, 480), false)
	var arret := david.position
	await _attendre(jeu, 3)
	erreurs += _controler(david.position.distance_to(arret) < 0.02, "Arrêt en relâchant le manche")

	await _attendre(jeu, 10)
	erreurs += _controler(armature.get_bone_pose_rotation(cuisse).angle_to(repos) < 0.01, "Retour au repos")

	# Le geste interrompu par la pause ne doit pas reprendre tout seul.
	_toucher(jeu, 19, Vector2(230, 550), true)
	_glisser(jeu, 19, Vector2(310, 550))
	_touche(jeu, KEY_P, true)
	_touche(jeu, KEY_P, false)
	_toucher(jeu, 19, Vector2(310, 550), false)
	await _attendre(jeu, 2)
	erreurs += _controler(jeu.page == "pause" and david.bloque, "Blocage du joueur en pause")
	_touche(jeu, KEY_P, true)
	_touche(jeu, KEY_P, false)
	await _attendre(jeu, 2)
	erreurs += _controler(not david.bloque and david.position.distance_to(arret) < 0.02,
			"Aucun déplacement résiduel au retour au jeu")

	# Le puits est au centre du village. Le longer après l’avoir heurté.
	david.placer(Vector3(0, 0, 2.65), 0.0, false)
	_touche(jeu, KEY_Z, true)
	await _attendre(jeu, 22)
	erreurs += _controler(david.is_on_floor() and david.is_on_wall() and david.position.z > 1.4 and david.position.z < 1.9,
			"Z fait avancer David jusqu’au puits sans le traverser")
	_touche(jeu, KEY_Z, false)
	_touche(jeu, KEY_RIGHT, true)
	await _attendre(jeu, 8)
	_touche(jeu, KEY_RIGHT, false)
	erreurs += _controler(david.position.x > 0.45, "Déplacement latéral par flèche le long du puits")
	david.placer(depart, 0.0, false)
	return erreurs
