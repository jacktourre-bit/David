extends Node3D

const Plan = preload("res://bethleem/plan.gd")
const Sauvegarde = preload("res://bethleem/sauvegarde.gd")
const Suivi = preload("res://bethleem/quetes/suivi.gd")
const LIEUX := {"isai": "Maison d’Isaï", "atelier": "Atelier de Ner", "voisine": "Chez Noémi"}
@onready var joueur := $Joueur
@onready var village := $Village
@onready var interieurs := $Interieurs
@onready var population := $Population
@onready var horloge := $Horloge
@onready var paturage := $Paturage
@onready var tableau := $Interface/Tableau
var quetes := Suivi.new()
var zone := "isai"
var suivi := 0
var page := ""
var interlocuteur := ""
var entretien: Dictionary = {}
var actions: Dictionary = {}
var salues: Array[String] = []
var message := ""
var delai := 0.0
var attente := 0.0
var prochain_eclairage := 0.0
var prochain_enregistrement := 0.0
var portes_ouvertes := {}
var pret := false
var visee := preload("res://bethleem/joueur/visee.gd").new()

# Lecture seule pour le test de parcours web, sur demande explicite.
var trace := false

func _ready() -> void:
	if OS.has_feature("web"):
		trace = JavaScriptBridge.get_interface("location").search == "?parcours=1"
	add_child(visee)
	var partie := Sauvegarde.lire()
	var depart := Vector3(100, 0, 3.35)
	var angle := PI
	if not partie.is_empty():
		zone = partie.zone
		depart = partie.position
		angle = partie.angle
		horloge.heure = fposmod(partie.heure, 24.0)
		quetes.restaurer(partie.quetes)
		suivi = clampi(int(partie.suivi), 0, 2)
	var obstacles: Array[Rect2] = []
	obstacles.append_array(village.obstacles)
	obstacles.append_array(interieurs.obstacles)
	population.installer(obstacles, horloge.heure)
	population.passage.connect(_ouvrir)
	paturage.avis.connect(aviser)
	paturage.repousse.connect(_victoire)
	_placer(depart, angle)
	tableau.jeu = self
	pret = true

func _notification(quoi: int) -> void:
	if pret and quoi in [NOTIFICATION_WM_CLOSE_REQUEST, NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED]:
		if visee.active:
			visee.fermer(joueur)
		enregistrer()

func enregistrer() -> bool:
	prochain_enregistrement = 4.0
	var ok := Sauvegarde.ecrire(zone, joueur.position, joueur.angle, horloge.heure, suivi, quetes.donnees())
	if not ok:
		aviser("Impossible d’enregistrer sur cet appareil.")
	return ok

func _placer(point: Vector3, angle: float) -> void:
	var dedans := zone != ""
	village.visible = not dedans
	paturage.visible = not dedans
	interieurs.visible = dedans
	joueur.placer(point, angle, dedans)
	_eclairer()
	_voisinage()

func _eclairer() -> void:
	horloge.eclairer(zone != "")
	interieurs.regler_heure(horloge.heure)
	village.regler_heure(horloge.heure)
	prochain_eclairage = 0.5

func _ouvrir(id: String) -> void:
	village.ouvrir(id, true)
	interieurs.ouvrir(id, true)
	portes_ouvertes[id] = 1.15

func _franchir(id: String) -> void:
	_ouvrir(id)
	attente = 0.45
	joueur.bloque = true
	await get_tree().create_timer(0.23).timeout
	if zone.is_empty():
		zone = id
		_placer(Plan.CENTRES[id] + Vector3(0, 0, 3.35), PI)
	else:
		zone = ""
		var normale: Vector3 = Plan.NORMALES[id]
		_placer(Plan.PORTES[id] + normale * 1.75, atan2(-normale.x, -normale.z))
	enregistrer()

func _process(delta: float) -> void:
	if not pret:
		return
	tableau.queue_redraw()
	if trace:
		print("PARCOURS ", JSON.stringify([joueur.position.x, joueur.position.z, zone, page, actions.keys(), quetes.etapes, horloge.heure, attente, interlocuteur, entretien.get("choix", []).size()]))
	for id in portes_ouvertes.keys():
		portes_ouvertes[id] -= delta
		if portes_ouvertes[id] <= 0.0:
			village.ouvrir(id, false)
			interieurs.ouvrir(id, false)
			portes_ouvertes.erase(id)
	if attente > 0.0:
		attente -= delta
		if attente <= 0.0:
			joueur.bloque = false
		return
	if page != "":
		return
	horloge.avancer(delta)
	prochain_eclairage -= delta
	if prochain_eclairage <= 0.0:
		_eclairer()
	delai -= delta
	population.actualiser(horloge.heure, delta, joueur.position)
	if zone == "":
		if visee.active:
			visee.actualiser(delta)
		paturage.actualiser(delta * 0.18 if visee.active else delta, joueur.position, quetes.etapes.troupeau)
		if visee.active and not paturage.peut_tirer():
			visee.fermer(joueur)
	_voisinage()
	prochain_enregistrement -= delta
	if prochain_enregistrement <= 0.0:
		enregistrer()

func aviser(texte: String) -> void:
	message = texte
	delai = 3.8

func _voisinage() -> void:
	var david: Vector3 = joueur.position
	actions.clear()
	if zone == "":
		if quetes.etapes.troupeau == 2 and paturage.peut_tirer() and david.distance_to(paturage.lion.position) <= 14.0:
			actions["fronde"] = "Maintenir pour viser"
		if quetes.etapes.troupeau == 1 and david.distance_to(Plan.TROUPEAU) < 3.5:
			actions["troupeau"] = "Compter les brebis"
		if quetes.etapes.eau == 1 and david.distance_to(Plan.PUITS) < 3.3:
			actions["puits"] = "Remplir la cruche"
		for id in Plan.PORTES:
			if david.distance_to(Plan.PORTES[id]) < 2.6:
				actions["porte/" + id] = "Entrer"
	elif david.distance_to(Plan.CENTRES[zone] + Vector3(0, 0, 5)) < 2.6:
		actions["porte/" + zone] = "Sortir"
	var proches: Array = []
	for id in population.personnes:
		var personne: Node3D = population.personnes[id]
		var distance := david.distance_to(personne.position)
		if distance > 5.0:
			salues.erase(id)
		elif distance < 2.8 and personne.activite != "Sommeil":
			proches.append(personne)
	proches.sort_custom(func(a, b): return david.distance_squared_to(a.position) < david.distance_squared_to(b.position))
	for personne in proches.slice(0, 3 - actions.size()):
		actions["parler/" + personne.id] = "Parler à " + personne.prenom
		if not personne.id in salues and delai <= 0:
			salues.append(personne.id)
			aviser(personne.prenom + "   ·   " + quetes.salut(personne.id, horloge.heure))

func afficher(nom: String) -> void:
	page = nom
	joueur.bloque = page != ""
	tableau.boutons.clear()
	delai = 0.0

func _victoire() -> void:
	aviser(quetes.evenement("lion"))
	_suivre_suite()
	enregistrer()

func _suivre_suite() -> void:
	var liste := quetes.journal()
	if liste[suivi].cible == "":
		for i in liste.size():
			if liste[i].cible != "":
				suivi = i
				break

func agir(cle: String) -> void:
	if attente > 0.0 or cle == "":
		return
	var parametre := cle.get_slice("/", 1)
	match cle.get_slice("/", 0):
		"fermer": afficher("")
		"nord": joueur.angle = 0.0
		"journal": afficher("journal")
		"pause": afficher("pause")
		"accueil":
			if enregistrer():
				pret = false
				get_tree().change_scene_to_file("res://bethleem/accueil.tscn")
			else:
				afficher("")
				aviser("Échec de la sauvegarde. Vérifie le stockage disponible.")
		"suivre":
			suivi = int(parametre)
			afficher("")
			enregistrer()
		"attendre":
			horloge.heure = float(parametre)
			_eclairer()
			population.regler_heure(horloge.heure)
			salues.clear()
			afficher("")
			_voisinage()
			enregistrer()
		"porte": _franchir(parametre)
		"parler":
			interlocuteur = parametre
			var personne: Node3D = population.personnes[interlocuteur]
			entretien = quetes.dialogue(interlocuteur, horloge.heure, personne.activite)
			afficher("dialogue")
			joueur.cadrer_dialogue(personne)
		"reponse":
			var avant := quetes.etapes.duplicate()
			var suite := quetes.repondre(interlocuteur, int(parametre))
			entretien = {"texte": suite, "choix": []}
			tableau.boutons.clear()
			for i in 3:
				var id: String = ["troupeau", "pain", "eau"][i]
				if avant[id] != quetes.etapes[id]:
					suivi = i
			_suivre_suite()
			enregistrer()
		"troupeau", "puits":
			suivi = 0 if cle == "troupeau" else 2
			aviser(quetes.evenement(cle))
			enregistrer()

func _input(e: InputEvent) -> void:
	if not pret or attente > 0.0:
		return
	if visee.active:
		if (e is InputEventKey and e.keycode == KEY_ESCAPE and e.pressed) or (e is InputEventScreenTouch and e.index == visee.doigt and e.canceled):
			visee.fermer(joueur)
		elif visee.relache(e):
			var cible := visee.destination()
			visee.fermer(joueur)
			joueur.tirer(cible)
			paturage.lancer(visee.global_position, cible)
		return
	var commande: String = tableau.toucher(e)
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode in [KEY_ESCAPE, KEY_P]:
			commande = "pause" if page == "" else "fermer"
		elif e.keycode == KEY_TAB and page in ["", "journal"]:
			commande = "journal" if page == "" else "fermer"
		elif page == "":
			if e.keycode == KEY_N:
				commande = "nord"
			elif not actions.is_empty() and e.keycode in [KEY_E, KEY_SPACE, KEY_ENTER]:
				commande = actions.keys()[0]
			elif e.keycode >= KEY_1 and e.keycode < KEY_1 + actions.size():
				commande = actions.keys()[e.keycode - KEY_1]
		elif page == "dialogue":
			if entretien.choix.is_empty() and e.keycode in [KEY_ENTER, KEY_SPACE, KEY_E]:
				commande = "fermer"
			elif e.keycode >= KEY_1 and e.keycode < KEY_1 + entretien.choix.size():
				commande = "reponse/" + str(e.keycode - KEY_1)
	if commande == "fronde" and actions.has("fronde"):
		visee.armer(joueur, paturage.lion.position, e)
	elif commande != "":
		agir(commande)
	elif page == "":
		joueur.entree(e)
