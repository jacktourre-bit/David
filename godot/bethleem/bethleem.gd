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
var consulte := 0
const Guide = preload("res://bethleem/interface/guide.gd")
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
var talents := preload("res://bethleem/progression/talents.gd").new()
var son := preload("res://bethleem/son/ambiance.gd").new()
var samuel := preload("res://bethleem/samuel/prophete.gd").new()
var personnes := {}
var temps_onction := 0.0
var portrait := preload("res://bethleem/joueur/portrait.gd").new()
var pret := false
var visee := preload("res://bethleem/joueur/visee.gd").new()

# Lecture seule pour le test de parcours web, sur demande explicite.
var trace := false

func _ready() -> void:
	if OS.has_feature("web"):
		trace = JavaScriptBridge.get_interface("location").search == "?parcours=1"
	add_child(visee)
	add_child(son)
	add_child(samuel)
	var partie := Sauvegarde.lire()
	var depart := Vector3(100, 0, 3.35)
	var angle := PI
	if not partie.is_empty():
		zone = partie.zone
		depart = partie.position
		angle = partie.angle
		horloge.heure = fposmod(partie.heure, 24.0)
		quetes.restaurer(partie.quetes)
		suivi = clampi(int(partie.suivi), 0, quetes.journal().size()-1)
		talents.restaurer(partie.quetes.get("talents"), quetes.etapes)
		son.muet = partie.quetes.get("muet", false) == true
		if quetes.etapes.onction == 1 and suivi == 0:
			suivi = 3
	joueur.pas_rapide = talents.acquis("pas")
	var obstacles: Array[Rect2] = []
	obstacles.append_array(village.obstacles)
	obstacles.append_array(interieurs.obstacles)
	population.installer(obstacles, horloge.heure)
	personnes = population.personnes.duplicate()
	_inviter()
	population.passage.connect(_ouvrir)
	paturage.avis.connect(aviser)
	paturage.repousse.connect(_victoire)
	_placer(depart, angle)
	tableau.jeu = self
	pret = true

func _inviter() -> void:
	samuel.visible = quetes.etapes.onction >= 2
	if samuel.visible:
		personnes["samuel"] = samuel

func _notification(quoi: int) -> void:
	if pret and quoi in [NOTIFICATION_WM_CLOSE_REQUEST, NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED]:
		if visee.active:
			visee.fermer(joueur)
		enregistrer()

func enregistrer() -> bool:
	prochain_enregistrement = 4.0
	var donnees := quetes.donnees()
	donnees.talents = talents.donnees()
	donnees.muet = son.muet
	var ok := Sauvegarde.ecrire(zone, joueur.position, joueur.angle, horloge.heure, suivi, donnees)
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
	son.jouer("porte")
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
	son.actualiser(delta, self)
	if page == "onction":
		temps_onction = minf(3, temps_onction + delta)
		samuel.oindre(delta, temps_onction)
		if temps_onction >= 3:
			samuel.disperser()
			afficher("dialogue")
			joueur.cadrer_dialogue(samuel)
		return
	if page == "dialogue":
		personnes[interlocuteur].parler(delta, joueur.position)
	elif samuel.visible and zone == "isai":
		samuel.parler(delta, joueur.position)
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
		var avant: int = paturage.touches
		var ralenti := 0.09 if talents.acquis("attention") else 0.18
		paturage.actualiser(delta * ralenti if visee.active else delta, joueur.position, quetes.etapes.troupeau)
		if paturage.touches > avant:
			son.jouer("impact")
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
	for id in personnes:
		var personne: Node3D = personnes[id]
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
	if page == "portrait":
		portrait.restaurer(joueur)
	page = nom
	joueur.bloque = page != ""
	tableau.boutons.clear()
	delai = 0.0

func _victoire() -> void:
	aviser(quetes.evenement("lion"))
	suivi = 3
	son.jouer("quete")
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
		"guide":
			consulte = suivi if suivi != 0 or quetes.etapes.troupeau != 3 else 3
			afficher("guide")
		"voir": consulte = int(parametre)
		"orienter":
			suivi = consulte
			var d := Guide.destination(self, quetes.journal()[suivi].cible)
			if d.dort:
				agir("attendre/8")
				afficher("guide")
			else:
				joueur.angle = d.angle
				joueur.apparence.rotation.y = d.angle
				afficher("")
				aviser(d.etape + "  ·  " + d.direction)
				enregistrer()
		"pause": afficher("pause")
		"portrait":
			afficher("portrait")
			portrait.ouvrir(joueur)
		"cadre": portrait.cadrer(joueur, not portrait.proche)
		"son":
			son.muet = not son.muet
			enregistrer()
		"talents": afficher("talents")
		"apprendre":
			if talents.apprendre(parametre, quetes.etapes):
				joueur.pas_rapide = talents.acquis("pas")
				son.jouer("quete")
				enregistrer()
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
			var personne: Node3D = personnes[interlocuteur]
			entretien = quetes.dialogue(interlocuteur, horloge.heure, personne.activite)
			afficher("dialogue")
			joueur.cadrer_dialogue(personne)
		"reponse":
			var avant := quetes.etapes.duplicate()
			var suite := quetes.repondre(interlocuteur, int(parametre))
			entretien = {"texte": suite, "choix": []}
			tableau.boutons.clear()
			for i in quetes.journal().size():
				var id: String = ["troupeau", "pain", "eau", "onction"][i]
				if avant[id] != quetes.etapes[id]:
					suivi = i
					if quetes.etapes[id] == 3:
						son.jouer("quete")
			_inviter()
			if avant.onction == 2 and quetes.etapes.onction == 3:
				temps_onction = 0
				afficher("onction")
				samuel.reunir(personnes)
				joueur.placer(Vector3(100,0,-0.97), 0, true)
				joueur.camera.global_position = Vector3(97.8,1.76,-1.1)
				joueur.camera.look_at(Vector3(100,1.46,-1.35))
			_suivre_suite()
			enregistrer()
		"troupeau", "puits":
			suivi = 0 if cle == "troupeau" else 2
			aviser(quetes.evenement(cle))
			if cle == "puits":
				son.jouer("eau")
			enregistrer()

func _input(e: InputEvent) -> void:
	if not pret or attente > 0.0 or page == "onction":
		return
	if visee.active:
		if (e is InputEventKey and e.keycode == KEY_ESCAPE and e.pressed) or (e is InputEventScreenTouch and e.index == visee.doigt and e.canceled):
			visee.fermer(joueur)
		elif visee.relache(e):
			var cible := visee.destination()
			visee.fermer(joueur)
			son.jouer("tir")
			joueur.tirer(cible)
			paturage.lancer(visee.global_position, cible)
		return
	var commande: String = tableau.toucher(e)
	if page == "portrait" and commande == "":
		portrait.tourner(joueur, e)
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode in [KEY_ESCAPE, KEY_P]:
			commande = "pause" if page == "" else "fermer"
		elif e.keycode == KEY_TAB and page in ["", "journal"]:
			commande = "journal" if page == "" else "fermer"
		elif page == "":
			if e.keycode == KEY_G:
				commande = "guide"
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
