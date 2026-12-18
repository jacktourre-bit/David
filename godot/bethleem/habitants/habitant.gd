extends Node3D

signal passage(porte: String)

const Plan := preload("res://bethleem/plan.gd")
const Emploi := preload("res://bethleem/habitants/emploi_du_temps.gd")
const Apparence := preload("res://bethleem/personnages/apparence.gd")

@onready var trajet: NavigationAgent3D = $Trajet
@onready var posture: Node3D = $Posture

var id: String
var prenom: String
var metier: String
var logis: String
var activite: String
var dedans: bool
var horaire: Emploi
var apparence := Apparence.new()
var gestes := preload("res://bethleem/personnages/gestes.gd").new()
var etape: Dictionary
var vitesse: float
var attente_porte := 0.0

func installer(cle: String) -> void:
	id = cle
	var foyer: Dictionary = Emploi.FOYERS[id]
	prenom = foyer.nom
	metier = foyer.metier
	logis = foyer.logis
	name = prenom
	horaire = Emploi.new(id)
	vitesse = 2.3 if id == "enfant" else (1.55 if id == "isai" else 1.9)
	posture.add_child(apparence)
	apparence.configurer(id)
	apparence.add_child(gestes)
	gestes.installer(apparence, id)

# Au chargement et après un repos de David, le trajet a déjà eu lieu.
func regler_heure(heure: float) -> void:
	etape = horaire.en_cours(heure)
	dedans = etape.dedans
	position = etape.but
	attente_porte = 0.0
	_arriver()
	apparence.animer(0, 0)
	gestes.actualiser(1.0, activite, INF)

func actualiser(heure: float, delta: float, david: Vector3) -> void:
	var prochain := horaire.en_cours(heure)
	if prochain.heure != etape.heure:
		etape = prochain
		activite = "En chemin"
		posture.transform = Transform3D.IDENTITY
		attente_porte = 0.0
		# Chaque habitant va et vient entre sa propre maison et le village.
		trajet.target_position = etape.but if dedans == etape.dedans else _seuil()
	var allure := 0.0
	if activite == "En chemin":
		allure = _marcher(delta)
	elif activite != "Sommeil":
		var vers_david := david - position
		vers_david.y = 0
		var distance := vers_david.length()
		_orienter(vers_david if distance < 3.3 and distance > 0.3 else etape.regard, delta)
	apparence.animer(allure, delta)
	gestes.actualiser(delta, activite, david.distance_to(position))

func parler(delta: float, david: Vector3) -> void:
	var direction := david - position
	direction.y = 0
	if direction.length_squared() > .01:
		_orienter(direction, delta)
	apparence.animer(0, delta)
	gestes.actualiser(delta, "Parole", direction.length())

func _seuil() -> Vector3:
	if dedans:
		return horaire.maison + Vector3(0, 0, 4.1)
	return Plan.PORTES[logis] + Plan.NORMALES[logis] * 0.9

func _marcher(delta: float) -> float:
	if attente_porte > 0:
		attente_porte = maxf(0, attente_porte - delta)
		if attente_porte == 0:
			dedans = not dedans
			position = _seuil()
			trajet.target_position = etape.but
		return 0
	# Le serveur synchronise la carte au premier pas de physique.
	if NavigationServer3D.map_get_iteration_id(trajet.get_navigation_map()) == 0:
		return 0
	var prochain := trajet.get_next_path_position()
	if trajet.is_navigation_finished():
		if dedans != etape.dedans:
			attente_porte = 0.3
			passage.emit(logis)
		else:
			_arriver()
		return 0
	_orienter(prochain - position, delta)
	position = position.move_toward(prochain, vitesse * delta)
	return vitesse

func _orienter(direction: Vector3, delta: float) -> void:
	rotation.y = lerp_angle(rotation.y, atan2(-direction.x, -direction.z), minf(1, delta * 9))

func _arriver() -> void:
	activite = etape.activite
	posture.transform = Transform3D.IDENTITY
	_orienter(etape.regard, 1)
	if activite == "Sommeil":
		# Couché sur le dos, la tête au nord et les pieds au bord du lit.
		posture.rotation = Vector3(PI / 2, PI, 0)
		posture.position = Vector3(0, 0.62, -1.35 if id == "enfant" else -0.8)
