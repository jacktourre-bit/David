extends Node3D

signal repousse
signal avis(texte: String)

const Plan := preload("res://bethleem/plan.gd")
const Brebis := preload("res://bethleem/quetes/brebis.glb")
# Emplacements par rapport au centre, en laissant le passage au berger.
const HERBAGES := [Vector2(-1.6, 1.1), Vector2(1.7, 0.2), Vector2(2.9, 1.1),
		Vector2(-2.2, -1.6), Vector2(3.4, -2.0), Vector2(-4.5, 0)]
const DUREE_CHARGE := 9.0
const PORTEE := 14.0
@onready var lion: Node3D = $Lion
var brebis: Array[Node3D] = []
var pierre := MeshInstance3D.new()
var eclats: Array[MeshInstance3D] = []
var temps := 0.0
var charge := 0.0
var touches := 0
var repli := false
var sursaut := 0.0
var origine := Vector3.ZERO
var but := Vector3.ZERO
var vitesse := Vector3.ZERO
var vol := 0.0

func _ready() -> void:
	lion.position = Plan.LION
	for i in HERBAGES.size():
		var bete := Brebis.instantiate() as Node3D
		add_child(bete)
		brebis.append(bete)
		bete.scale = Vector3.ONE * (0.65 if i == 2 else 1.0)
		bete.position = _pre(i)
		bete.rotation.y = sin(i * 6.9) * 2.8
	# Le GLB stocke la palette en couleurs de sommets, sans texture.
	var pelage := StandardMaterial3D.new()
	pelage.vertex_color_use_as_albedo = true
	pelage.roughness = 0.95
	pelage.albedo_color = Color("c2c2c2")
	for modele in [lion] + brebis:
		for partie in modele.get_children():
			partie.material_override = pelage
	var galet := SphereMesh.new()
	galet.radius = 0.105
	galet.height = 0.15
	galet.radial_segments = 8
	galet.rings = 4
	pierre.mesh = galet
	pierre.visible = false
	add_child(pierre)
	var etincelle := BoxMesh.new()
	etincelle.size = Vector3(0.035, 0.22, 0.035)
	var or_pale := StandardMaterial3D.new()
	or_pale.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	or_pale.albedo_color = Color("ffdf80")
	etincelle.material = or_pale
	for i in 8:
		var eclat := MeshInstance3D.new()
		eclat.mesh = etincelle
		eclat.rotation.z = TAU * i / 8.0
		eclat.visible = false
		add_child(eclat)
		eclats.append(eclat)

func _pre(i: int) -> Vector3:
	var p: Vector2 = HERBAGES[i]
	return Plan.TROUPEAU + Vector3(p.x, 0, p.y)

func actualiser(delta: float, david: Vector3, etape: int) -> void:
	temps += delta
	if etape == 2:
		lion.visible = true
		_attaquer(delta, david)
		if pierre.visible:
			_trajectoire(delta)
	elif lion.visible:
		_fuir(delta)
	if sursaut > 0.0:
		sursaut = maxf(0.0, sursaut - delta)
		for eclat in eclats:
			eclat.visible = sursaut > 0.0
			eclat.position = but + eclat.basis.y * (0.95 - 2.8 * sursaut)
	for i in brebis.size():
		_paitre(i, delta, david, etape == 2)

func _paitre(i: int, delta: float, david: Vector3, alerte: bool) -> void:
	var bete := brebis[i]
	var phase := temps + i * 7.5
	var cible := _pre(i)
	if alerte:
		cible += Vector3(signf(cible.x) * 1.1, 0, 1.6)
	else:
		cible += Vector3(cos(phase * 0.5), 0, sin(phase * 0.4)) * 0.32
	var ecart := cible - david
	if ecart.length() < 1.25:
		cible += ecart.normalized() * (1.25 - ecart.length())
	var mouvement := cible - bete.position
	var marche := mouvement.length() > 0.25
	if marche:
		bete.position = bete.position.move_toward(cible, delta * (2.4 if alerte else 0.65))
		bete.rotation.y = lerp_angle(bete.rotation.y, atan2(mouvement.x, mouvement.z), minf(delta * 6, 1.0))
	_animer(bete, phase, 0.34 if marche else 0.0)
	# Le pivot du cou est à la jonction du poitrail et de la tête.
	var broute := 0.0 if alerte or marche else smoothstep(-0.3, 0.7, sin(phase * 0.9))
	bete.get_node("Tete").rotation.x = broute * 1.18 + 0.06 * cos(phase * 4)

func _animer(bete: Node3D, phase: float, allure: float) -> void:
	var pas := sin(phase * 10) * allure
	bete.get_node("AvantG").rotation.x = pas
	bete.get_node("ArriereD").rotation.x = pas
	bete.get_node("AvantD").rotation.x = -pas
	bete.get_node("ArriereG").rotation.x = -pas
	bete.get_node("Queue").rotation.z = 0.37 * sin(phase * 3)
	bete.get_node("Corps").position.y = sin(phase * 3) * 0.012 + absf(pas) * 0.09

func _course(t: float) -> Vector3:
	var point := Plan.LION.lerp(Plan.TROUPEAU, t)
	point.x += sin(t * TAU) * 1.75
	return point

func _attaquer(delta: float, david: Vector3) -> void:
	if repli:
		_fuir(delta)
		return
	if david.distance_to(Plan.TROUPEAU) > 18 and not pierre.visible:
		return
	charge = minf(charge + delta / DUREE_CHARGE, 1.0)
	lion.position = _course(charge)
	var direction := _course(charge + 0.01) - lion.position
	lion.rotation.y = atan2(direction.x, direction.z)
	lion.get_node("Tete").rotation.x = -sursaut * 1.7 + 0.09 * cos(temps * 10)
	_animer(lion, temps, 0.24)
	if charge >= 1.0 and not pierre.visible:
		avis.emit("Les brebis se dispersent ! Repousse le prochain assaut.")
		touches = 0
		repli = true

func _fuir(delta: float) -> void:
	var refuge := Plan.LION if repli else Vector3(-3.2, 0, -31.5)
	var direction := refuge - lion.position
	lion.rotation.y = lerp_angle(lion.rotation.y, atan2(direction.x, direction.z), minf(delta * 15, 1.0))
	lion.position = lion.position.move_toward(refuge, 5.2 * delta)
	_animer(lion, temps * 1.65, 0.5)
	if lion.position.is_equal_approx(refuge):
		charge = 0.0
		if repli:
			repli = false
			avis.emit("Le lion revient. Deux pierres pour le faire fuir !")
		else:
			lion.visible = false

func peut_tirer() -> bool:
	return lion.visible and not repli and not pierre.visible and touches < 2

func lancer(depart: Vector3, cible: Vector3) -> void:
	if not peut_tirer():
		return
	origine = depart
	# Compenser la chute au point visé, sans prédire les déplacements du lion.
	var duree := maxf(0.06, origine.distance_to(cible) / 31.0)
	vitesse = (cible - origine) / duree + Vector3.UP * 4.905 * duree
	vol = 0.0
	pierre.visible = true
	pierre.position = origine

func _trajectoire(delta: float) -> void:
	var precedent := pierre.position
	vol += delta
	var suivant := origine + vitesse * vol + Vector3.DOWN * 4.905 * vol * vol
	# Balayer tout le segment pour que la pierre ne saute pas la cible à faible cadence.
	var trajet := PhysicsRayQueryParameters3D.create(precedent, suivant, 1)
	var mur := get_world_3d().direct_space_state.intersect_ray(trajet)
	if not mur.is_empty():
		suivant = mur.position
	pierre.position = suivant
	var centre := lion.position + Vector3.UP * 0.91
	var proche := Geometry3D.get_closest_point_to_segment(centre, precedent, suivant)
	if proche.distance_to(centre) < 0.83:
		pierre.visible = false
		but = proche
		sursaut = 0.28
		touches += 1
		if touches == 1:
			avis.emit("Touché ! Encore une pierre pour le faire fuir.")
		else:
			repousse.emit()
	elif not mur.is_empty() or suivant.y <= 0.0 or vol >= 0.78:
		pierre.visible = false
		avis.emit("Manqué ! Vise un peu devant le lion.")
