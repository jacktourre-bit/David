extends Node

# Sons et motifs originaux. Les courtes formes d’onde sont préparées une
# seule fois à l’entrée du village, sans générateur audio actif en continu.
const Plan := preload("res://bethleem/plan.gd")
const FREQUENCE := 16000
const DUREES := {
	"pas": 0.145, "porte": 0.45, "tir": 0.22, "impact": 0.19, "eau": 0.26,
	"corde": 1.22, "oiseau": 0.34, "grillon": 0.23, "vent": 1.75,
	"cloche": 0.50, "brebis": 0.56,
}
# Intervalles à partir du ré. Les silences laissent résonner les cordes.
const AIRS := [
	[0, 7, 12, 14, 15, 14, 12, 7],
	[5, 12, 10, 7, 5, 3, 2, 0],
]
const RYTHME := [0.41, 0.42, 0.76, 0.23, 0.57, 0.31, 0.79, 0.65]
const ACCORD := [0, 7, 12, 15, 19]

var _sons: Dictionary[String, AudioStreamWAV] = {}
var _voix: Array[AudioStreamPlayer] = []
var _hasard := RandomNumberGenerator.new()
var _distance := 0.0
var _nature := 0.68
var _brise := 2.8
var _troupeau := 0.4
var _attente_air := 6.0
var _air := 0
var _note := 0
var _accord := 0
var _attente_note := 0.0
var _attente_accord := 0.0
var muet := false:
	set(valeur):
		muet = valeur
		if muet:
			for lecteur in _voix:
				lecteur.stop()
			_accord = 0
			_note = 0

func _ready() -> void:
	for i in 8:
		var lecteur := AudioStreamPlayer.new()
		add_child(lecteur)
		_voix.append(lecteur)
	_hasard.seed = 131
	for id in DUREES:
		_sons[id] = _fabriquer(id, DUREES[id])
	_hasard.randomize()

func jouer(id: String) -> void:
	if muet:
		return
	match id:
		"quete":
			_accord = ACCORD.size()
			_attente_accord = 0.0
			_note = 0
			_attente_air = 30.0
		"porte": _emettre(id, -8, _hasard.randf_range(0.94, 1.04))
		"tir": _emettre(id, -5)
		"impact": _emettre(id, -4, _hasard.randf_range(0.92, 1.04))
		"eau": _emettre(id, -7)

func _emettre(id: String, niveau: float, hauteur := 1.0) -> void:
	for lecteur in _voix:
		if not lecteur.playing:
			lecteur.stream = _sons[id]
			lecteur.pitch_scale = hauteur
			lecteur.volume_db = niveau
			lecteur.play()
			return

func actualiser(delta: float, jeu: Node) -> void:
	if muet:
		return
	# La récompense peut accompagner la dernière réplique d’un dialogue.
	if _accord > 0:
		_attente_accord -= delta
		if _attente_accord <= 0.0:
			_emettre("corde", -10, pow(2.0, ACCORD[ACCORD.size() - _accord] / 12.0))
			_accord -= 1
			_attente_accord += 0.112
	if jeu.page != "" or jeu.attente > 0.0:
		return

	var dehors: bool = jeu.zone == ""
	# La vitesse effective exclut les pas contre un mur et les téléportations.
	var vitesse: Vector3 = jeu.joueur.get_real_velocity()
	if not jeu.joueur.bloque and jeu.joueur.is_on_floor():
		var allure := Vector2(vitesse.x, vitesse.z).length()
		_distance += minf(allure, 5.0) * delta
		if _distance >= (1.38 if allure > 3.2 else 0.78):
			_distance = 0.0
			var ton := 0.94 if dehors else 1.19
			_emettre("pas", -13 if dehors else -11, ton * _hasard.randf_range(0.92, 1.08))

	var combat: bool = dehors and jeu.quetes.etapes.troupeau == 2 and jeu.joueur.position.distance_to(Plan.TROUPEAU) < 18.0
	if combat:
		_note = 0
		_attente_air = 12.0
		return
	_harpe(delta)
	if not dehors:
		return

	_nature -= delta
	_brise -= delta
	if _nature <= 0.0:
		var jour: bool = jeu.horloge.heure >= 5.5 and jeu.horloge.heure < 19.0
		_emettre("oiseau" if jour else "grillon", -19, _hasard.randf_range(0.89, 1.09))
		_nature = _hasard.randf_range(4.0, 9.0) if jour else _hasard.randf_range(1.0, 3.1)
	if _brise <= 0.0:
		_emettre("vent", -13, _hasard.randf_range(0.71, 0.91))
		_brise = _hasard.randf_range(5.5, 11.0)

	var distance: float = jeu.joueur.position.distance_to(Plan.TROUPEAU)
	if distance < 15.0:
		_troupeau -= delta
		if _troupeau <= 0.0:
			var id := "brebis" if _hasard.randf() < 0.42 else "cloche"
			_emettre(id, -12.0 - 1.2 * distance, _hasard.randf_range(0.89, 1.18))
			_troupeau = _hasard.randf_range(2.8, 6.0)

func _harpe(delta: float) -> void:
	_attente_air -= delta
	if _attente_air > 0.0:
		return
	_attente_note -= delta
	if _attente_note <= 0.0:
		_emettre("corde", -16, pow(2.0, AIRS[_air][_note] / 12.0))
		_attente_note = RYTHME[_note]
		_note += 1
		if _note == AIRS[_air].size():
			_note = 0
			_air = (_air + 1) % AIRS.size()
			_attente_air = _hasard.randf_range(33, 54)

func _fabriquer(id: String, duree: float) -> AudioStreamWAV:
	var onde := AudioStreamWAV.new()
	onde.format = AudioStreamWAV.FORMAT_16_BITS
	onde.mix_rate = FREQUENCE
	var donnees := PackedByteArray()
	var nombre := roundi(duree * FREQUENCE)
	donnees.resize(nombre * 2)
	var grave := 0.0
	var phase := 0.0
	for i in nombre:
		var t := float(i) / FREQUENCE
		var u := t / duree
		var bruit := _hasard.randf_range(-1.0, 1.0)
		grave += (bruit - grave) * 0.14
		var x := 0.0
		match id:
			"pas":
				x = (0.53 * sin(TAU * t * 144) + grave) * exp(-46 * t)
				x += 0.25 * bruit * exp(-62 * absf(t - 0.053))
			"porte":
				phase += TAU * (178 + 38 * sin(u * PI) + 7 * sin(110 * t)) / FREQUENCE
				x = (0.21 * sin(phase) + 0.11 * sin(phase * 3) + 0.14 * grave) * sin(PI * u)
				x += (0.54 * sin(TAU * t * 116) + 0.3 * bruit) * exp(-51 * absf(t - 0.36))
			"tir":
				x = (grave + 0.25 * bruit + 0.24 * sin(TAU * t * (1720 - 640 * u))) * pow(sin(PI * u), 3)
			"impact":
				x = (0.54 * sin(TAU * t * (174 - 98 * u)) + 0.62 * bruit) * exp(-24 * t)
			"eau":
				x = (0.45 * grave + 0.18 * sin(TAU * t * (360 + 740 * u))) * sin(PI * u)
			"corde":
				phase = TAU * 293.66 * t
				x = 0.57 * sin(phase) * exp(-3.2 * t)
				x += (0.23 * sin(2.002 * phase) + 0.11 * sin(3.008 * phase)) * exp(-7 * t)
				x += 0.12 * bruit * exp(-115 * t)
			"oiseau":
				var trille := fmod(u, 0.5) * 2
				phase += TAU * (2100 + 850 * sin(PI * trille) + 390 * u) / FREQUENCE
				x = 0.42 * sin(phase) * pow(sin(PI * trille), 3)
			"grillon":
				x = 0.35 * sin(TAU * t * 3950) * pow(sin(PI * 5 * u), 6) * sin(PI * u)
			"vent":
				x = grave * 0.58 * sin(u * PI) * (0.71 + 0.29 * sin(11 * t))
			"cloche":
				x = (0.44 * sin(675 * TAU * t) + 0.21 * sin(1587 * TAU * t) + 0.14 * sin(2470 * TAU * t)) * exp(-10 * t)
			"brebis":
				phase += TAU * (285 + 57 * sin(PI * u) + 13 * sin(51 * t)) / FREQUENCE
				x = (0.31 * sin(phase) + 0.27 * sin(phase * 2) + 0.17 * sin(phase * 3) + 0.09 * grave) * sin(PI * u)
		var enveloppe := smoothstep(0, 0.004, t) * smoothstep(0, 0.022, duree - t)
		donnees.encode_s16(2 * i, roundi(clampf(x * enveloppe, -1.0, 1.0) * 32767))
	onde.data = donnees
	return onde
