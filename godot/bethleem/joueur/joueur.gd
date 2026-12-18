extends CharacterBody3D

const Manche := preload("res://bethleem/joueur/manche.gd")
const LIBRE := -1
const SOURIS := -2
const VITESSE := 5.0
const VITESSE_INTERIEUR := 3.0
const SENSIBILITE := 0.005
# Garder le bord supérieur du cadre sous le haut des murs de la pièce.
const PLONGEE_INTERIEUR := deg_to_rad(24.0)

@onready var camera: Camera3D = $Camera
@onready var _manche: Manche = $Commandes/Manche
var apparence := preload("res://bethleem/personnages/apparence.gd").new()
var angle := 0.0
var pas_rapide := false
var bloque := false:
	set(valeur):
		if valeur and not bloque:
			_relacher()
		bloque = valeur
		if _manche:
			_manche.visible = not bloque

var _dedans := false
var _inclinaison := 0.0
var _recul := 0.0
var _sonde := PhysicsShapeQueryParameters3D.new()
var _doigt_marche := LIBRE
var _doigt_vue := LIBRE
var _dernier_point := Vector2.ZERO
var _touches := {}
var _temps_tir := 0.0

func _ready() -> void:
	add_child(apparence)
	apparence.configurer("david")
	_manche.visible = not bloque
	var sphere := SphereShape3D.new()
	sphere.radius = 0.16
	_sonde.shape = sphere
	_sonde.collision_mask = 1
	placer(global_position, angle, false)

func placer(point: Vector3, direction: float, dedans: bool) -> void:
	_relacher()
	global_position = point
	angle = direction
	apparence.rotation.y = angle
	_dedans = dedans
	camera.far = 16.0 if dedans else 84.0
	_inclinaison = PLONGEE_INTERIEUR if dedans else deg_to_rad(14.0)
	_cadrer(0.0)
	reset_physics_interpolation()

func tirer(cible := Vector3.INF) -> void:
	if cible.is_finite():
		var vers := cible - global_position
		apparence.rotation.y = atan2(-vers.x, -vers.z)
	_temps_tir = 0.38
	apparence.tirer()

func _notification(quoi: int) -> void:
	if quoi in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT]:
		_relacher()
	elif quoi == NOTIFICATION_WM_MOUSE_EXIT:
		_pression(SOURIS, Vector2.ZERO, false)

func _relacher() -> void:
	_touches.clear()
	_doigt_vue = LIBRE
	_doigt_marche = LIBRE
	velocity = Vector3.ZERO
	if _manche:
		_manche.lacher()

# Le contrôleur du village a déjà réservé les pressions sur les boutons du HUD.
func entree(evenement: InputEvent) -> void:
	if bloque:
		return
	if evenement is InputEventKey and not evenement.echo:
		if evenement.pressed:
			_touches[evenement.keycode] = true
		else:
			_touches.erase(evenement.keycode)
	elif evenement is InputEventScreenTouch:
		_pression(evenement.index, evenement.position, evenement.pressed and not evenement.canceled)
	elif evenement is InputEventScreenDrag:
		_glisser(evenement.index, evenement.position)
	elif evenement is InputEventMouseButton and evenement.button_index == MOUSE_BUTTON_LEFT:
		_pression(SOURIS, evenement.position, evenement.pressed)
	elif evenement is InputEventMouseMotion:
		_glisser(SOURIS, evenement.position)

func _pression(doigt: int, point: Vector2, actif: bool) -> void:
	if not actif:
		if doigt == _doigt_marche:
			_doigt_marche = LIBRE
			_manche.lacher()
		if doigt == _doigt_vue:
			_doigt_vue = LIBRE
	elif point.x < 560 and point.y > 260:
		if _doigt_marche == LIBRE:
			_doigt_marche = doigt
			_manche.prendre(point)
	elif _doigt_vue == LIBRE:
		_doigt_vue = doigt
		_dernier_point = point

func _glisser(doigt: int, point: Vector2) -> void:
	if doigt == _doigt_marche:
		_manche.glisser(point)
	elif doigt == _doigt_vue:
		var glissement := (point - _dernier_point) * SENSIBILITE
		_dernier_point = point
		angle -= glissement.x
		var minimum := PLONGEE_INTERIEUR if _dedans else deg_to_rad(3)
		_inclinaison = clampf(_inclinaison + glissement.y, minimum, deg_to_rad(53))

func _direction() -> Vector2:
	var droite := int(KEY_D in _touches or KEY_RIGHT in _touches)
	var gauche := int(KEY_Q in _touches or KEY_A in _touches or KEY_LEFT in _touches)
	var avant := int(KEY_Z in _touches or KEY_W in _touches or KEY_UP in _touches)
	var arriere := int(KEY_S in _touches or KEY_DOWN in _touches)
	return (Vector2(droite - gauche, arriere - avant) + _manche.direction).limit_length()

func _physics_process(delta: float) -> void:
	if bloque:
		apparence.animer(0.0, delta)
		return
	angle += (int(KEY_J in _touches) - int(KEY_L in _touches)) * 2.5 * delta
	var commande := _direction()
	var marche := Vector3(commande.x, 0, commande.y).rotated(Vector3.UP, angle)
	marche *= VITESSE_INTERIEUR if _dedans else VITESSE * (1.15 if pas_rapide else 1.0)
	velocity = marche + Vector3.UP * minf(0.0, velocity.y - 20.0 * delta)
	move_and_slide()
	_temps_tir = maxf(0.0, _temps_tir - delta)
	if not marche.is_zero_approx() and _temps_tir <= 0.0:
		var cap := atan2(-marche.x, -marche.z)
		apparence.rotation.y = lerp_angle(apparence.rotation.y, cap, 1.0 - exp(-18.0 * delta))
	var reelle := get_real_velocity()
	apparence.animer(Vector2(reelle.x, reelle.z).length(), delta)
	_cadrer(delta)

# Balayage d’une petite sphère pour ne pas traverser les murs en pivotant.
func _fraction_libre(deplacement: Vector3) -> float:
	_sonde.motion = deplacement
	return get_world_3d().direct_space_state.cast_motion(_sonde)[0]

func _cadrer(delta: float) -> void:
	var pivot := Vector3.UP * (1.22 if _dedans else 1.36)
	var axe := Vector3(0, sin(_inclinaison), cos(_inclinaison)).rotated(Vector3.UP, angle)
	var distance := 3.75 if _dedans else 4.65
	_sonde.transform = Transform3D(Basis.IDENTITY, global_position + pivot)
	var libre := distance * _fraction_libre(axe * distance)
	# Rentrer immédiatement devant un obstacle puis reprendre du recul en douceur.
	_recul = libre if delta == 0.0 else minf(libre, _recul + delta * 8.0)
	var recul := axe * _recul
	# Dos au mur, surélever le point de vue pour garder David dans le champ.
	var hauteur := 1.55 * (1.0 - smoothstep(1.0, 3.7, _recul))
	if recul.y < hauteur:
		recul.y = hauteur
		recul *= _fraction_libre(recul)
	camera.position = pivot + recul
	var horizontal := Vector2(recul.x, recul.z).length()
	camera.rotation = Vector3(-atan2(recul.y, maxf(0.3, horizontal)), angle, 0.0)

# Plan de conversation depuis l’épaule, en gardant la tête de l’habitant
# au-dessus des choix. La caméra reprend son angle à la fin de la pause.
func cadrer_dialogue(personne: Node3D) -> void:
	var direction := global_position.direction_to(personne.global_position)
	direction.y = 0.0
	if direction.length_squared() < 0.01:
		direction = Vector3.FORWARD.rotated(Vector3.UP, angle)
	var hauteur := 1.1 if personne.id == "enfant" else 1.54
	var visage := personne.global_position + Vector3.UP * hauteur
	var epaule := direction.cross(Vector3.UP).normalized()
	var recul := -direction * 2.45 + epaule * 1.4 + Vector3.UP * 0.21
	_sonde.transform = Transform3D(Basis.IDENTITY, visage)
	var fraction := _fraction_libre(recul)
	if fraction < 0.8:
		var autre := recul - epaule * 2.8
		var place := _fraction_libre(autre)
		if place > fraction:
			recul = autre
			fraction = place
	if fraction > 0.32:
		camera.global_position = visage + recul * fraction
		camera.look_at(visage - Vector3.UP * 0.62 * fraction)
