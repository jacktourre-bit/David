extends Node3D

const Modele = preload("res://appuis.glb")
const Habit = preload("res://bethleem/personnages/habit.gd")
var corps := Modele.instantiate() as Node3D
var squelette: Skeleton3D
var habit := Habit.new()
var en_visee := false
var phase := 0.0
var marche := 0.0
var temps := 0.0
var lancer := 0.0
var os := {}

func configurer(_id: String) -> void:
	add_child(corps)
	corps.rotation.y = PI
	corps.position.x = -0.079
	corps.scale = Vector3.ONE*0.94
	corps.add_child(habit)
	squelette = corps.find_child("Skeleton3D",true,false)
	for i in squelette.get_bone_count():
		os[squelette.get_bone_name(i)] = i
	var marbre := StandardMaterial3D.new()
	marbre.albedo_color = Color("b7ad9c")
	marbre.vertex_color_use_as_albedo = true
	marbre.roughness = 0.72
	var david := squelette.get_node("David") as MeshInstance3D
	preload("res://bethleem/personnages/bras.gd").adapter(david)
	preload("res://bethleem/personnages/prise.gd").ajuster(david,squelette)
	david.material_override = marbre
	animer(0,0)

func _tourner(nom: String, axe: Vector3, angle: float) -> void:
	var i: int = os[nom]
	var base := squelette.get_bone_global_rest(i).basis.orthonormalized()
	squelette.set_bone_pose_rotation(i,squelette.get_bone_rest(i).basis.get_rotation_quaternion()*Quaternion(base.inverse()*axe,angle))

func animer(vitesse: float, delta: float) -> void:
	temps += delta
	lancer = maxf(0,lancer-delta)
	marche = move_toward(marche,minf(vitesse/3.5,1.0),delta*7)
	phase += delta*clampf(vitesse*2.7,6,14.2)
	var pas := sin(phase)*marche
	for cote in [".L",".R"]:
		var sens := 1.0 if cote == ".L" else -1.0
		var pli := maxf(0,cos(phase)*sens)*marche
		_tourner("Thigh"+cote,Vector3.RIGHT,-pas*sens*0.47-0.235*pli)
		_tourner("Shin"+cote,Vector3.RIGHT,0.82*pli)
		_tourner("Foot"+cote,Vector3.RIGHT,pas*sens*0.32-0.25*pli)
	_tourner("Chest",Vector3.UP,0.065*pas+0.009*sin(temps*2.8))
	_tourner("Head",Vector3.UP,0.016*sin(temps*1.6))
	var leve := 1.0 if en_visee else smoothstep(0,0.42,lancer)
	_tourner("Arm.L",Vector3.RIGHT,0.36*pas-0.055+0.016*sin(temps*2.8))
	_tourner("Arm.R",Vector3(1,0,-0.68*leve).normalized(),lerpf(-pas*0.38-0.05,2.29,leve))
	_tourner("Forearm.R",Vector3.RIGHT,lerpf(-0.12,0.82,leve))
	# Les trois phalanges se replient progressivement, le pouce en opposition.
	for cote in [".L",".R"]:
		var sens := 1.0 if cote == ".L" else -1.0
		var ferme := 0.10+0.035*sin(temps*2.8+sens)+0.055*marche
		if sens < 0:
			ferme = lerpf(ferme,1.0,leve)
		for doigt in ["Little","Ring","Middle","Index"]:
			var courbure := ferme*(1.0 if doigt != "Index" else 0.86)
			for k in 3:
				_tourner(doigt+str(k+1)+cote,Vector3.BACK,-sens*courbure*[0.79,1.10,0.46][k])
		_tourner("Thumb1"+cote,Vector3.RIGHT,0.64*ferme)
		_tourner("Thumb2"+cote,Vector3.RIGHT,0.3*ferme)
	habit.rotation.y = pas*0.055
	corps.position.y = -0.068*pas*pas + 0.003*sin(temps*2.8)

func poing() -> Vector3:
	return squelette.to_global(squelette.get_bone_global_pose(os["Index1.R"])*Vector3(0.014,0.012,0))

func tirer() -> void:
	lancer = 0.42
