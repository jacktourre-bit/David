extends Node3D

# Le cadre est fixé à l’armement. Aucun suivi du lion pendant le geste.
const SOURIS := -2
const CLAVIER := -3
var active := false
var doigt := -1
var touche := KEY_NONE
var debut := Vector2.ZERO
var curseur := Vector2.ZERO
var initial := Vector2.ZERO
var plan: Plane
var camera: Camera3D
var ancien_cadre: Transform3D
var angle := 0.0
var berger: Node3D

func _ready() -> void:
	visible = false
	# Deux brins de lin retiennent le berceau de cuir autour du galet.
	for cote in [-1,1]:
		var brin := MeshInstance3D.new()
		var fil := CylinderMesh.new()
		fil.top_radius = 0.006
		fil.bottom_radius = 0.007
		fil.radial_segments = 6
		fil.rings = 0
		fil.height = 0.66
		brin.mesh = fil
		brin.position = Vector3(0,0.323,cote*0.022)
		brin.rotation.x = cote*0.061
		_teinter(brin, Color("714027"))
	for cuir in [true,false]:
		var piece := MeshInstance3D.new()
		var forme := SphereMesh.new()
		forme.radial_segments = 12
		forme.rings = 6
		forme.radius = 0.055 if cuir else 0.038
		forme.height = 0.052 if cuir else 0.081
		piece.mesh = forme
		piece.position.y = 0.673 if cuir else 0.646
		_teinter(piece, Color("562a18") if cuir else Color("ccc0a3"))

func _teinter(piece: MeshInstance3D, couleur: Color) -> void:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = couleur
	piece.material_override = mat
	add_child(piece)

func armer(joueur: CharacterBody3D, cible: Vector3, e: InputEvent) -> void:
	if e is InputEventKey:
		doigt = CLAVIER
		touche = e.keycode
	else:
		doigt = e.index if e is InputEventScreenTouch else SOURIS
		debut = e.position
	joueur.bloque = true
	camera = joueur.camera
	ancien_cadre = camera.transform
	var avant := joueur.global_position.direction_to(cible)
	avant.y = 0
	avant = avant.normalized() if avant.length_squared() > 0.01 else Vector3.FORWARD
	var droite := avant.cross(Vector3.UP)
	joueur.apparence.rotation.y = atan2(-avant.x, -avant.z)
	berger = joueur.apparence
	berger.en_visee = true
	berger.animer(0, 0.0)
	global_position = berger.poing()
	var centre := cible + Vector3.UP * 0.91
	var pivot := joueur.global_position + Vector3.UP * 1.85
	var recul := droite * 1.18 - avant * 2.15 + Vector3.UP * 0.45
	var rayon := PhysicsRayQueryParameters3D.create(pivot, pivot + recul, 1)
	var mur := get_world_3d().direct_space_state.intersect_ray(rayon)
	if not mur.is_empty():
		recul = (mur.position - pivot) * 0.88
	camera.global_position = pivot + recul
	camera.look_at(centre)
	plan = Plane(-camera.global_basis.z, centre)
	initial = camera.unproject_position(centre) + Vector2.DOWN * 102
	curseur = initial
	active = true
	visible = true

func actualiser(delta: float) -> void:
	global_position = berger.poing()
	angle = fposmod(angle + delta * 16.0, TAU)
	# La fronde tourne du côté du bras, sans traverser la tête.
	global_basis = berger.global_basis*Basis(Vector3.UP,-0.23)*Basis(Vector3.RIGHT,angle)
	if doigt == CLAVIER:
		var x := int(Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D)) - int(Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_Q))
		var y := int(Input.is_key_pressed(KEY_DOWN) or Input.is_key_pressed(KEY_S)) - int(Input.is_key_pressed(KEY_UP) or Input.is_key_pressed(KEY_Z))
		_deplacer(curseur + Vector2(x,y).limit_length() * 240.0 * delta)

func _deplacer(point: Vector2) -> void:
	curseur = point.clamp(Vector2(60, 98), Vector2(1220, 620))

# Seul le doigt qui a armé la fronde peut déclencher le lâcher.
func relache(e: InputEvent) -> bool:
	if doigt == CLAVIER:
		return e is InputEventKey and e.keycode == touche and not e.pressed
	if doigt == SOURIS:
		if e is InputEventMouseMotion or (e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT):
			_deplacer(initial + e.position - debut)
			return e is InputEventMouseButton and not e.pressed
	elif (e is InputEventScreenDrag or e is InputEventScreenTouch) and e.index == doigt:
		_deplacer(initial + e.position - debut)
		return e is InputEventScreenTouch and not e.pressed
	return false

func destination() -> Vector3:
	return plan.intersects_ray(camera.project_ray_origin(curseur), camera.project_ray_normal(curseur))

func fermer(joueur: CharacterBody3D) -> void:
	berger.en_visee = false
	camera.transform = ancien_cadre
	joueur.bloque = false
	active = false
	visible = false
