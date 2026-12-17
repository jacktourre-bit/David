extends Node

const Jeu := preload("res://vallee.gd")
var jeu: Jeu
var erreurs := 0

func verifier(ok: bool, detail: String) -> void:
	if not ok:
		erreurs += 1
		push_error(detail)

func toucher(x := 640, y := 645) -> void:
	var evenement := InputEventScreenTouch.new()
	evenement.pressed = true
	# Safari sur iPhone numérote les doigts avec des identifiants arbitraires, jamais 0.
	evenement.index = 7
	evenement.position = Vector2(x, y)
	jeu._input(evenement)

func clavier(code := KEY_SPACE) -> void:
	var evenement := InputEventKey.new()
	evenement.pressed = true
	evenement.keycode = code
	jeu._input(evenement)

func demarrer() -> void:
	jeu = Jeu.new()
	add_child(jeu)
	jeu.set_process(false)

func titre() -> String:
	return jeu.ch().titre

# Laisse passer le temps jusqu’à ce que le viseur soit au centre et la cible découverte.
func attendre_ouverture() -> void:
	for i in 2000:
		if absf(jeu.ecart()) <= jeu.marge() * 0.4 and jeu.garde() < 0.2:
			return
		jeu._process(0.01)
	verifier(false, "Aucune ouverture dans " + titre())

# Termine le chapitre en cours. « option » sert aux chapitres à choix.
func reussir(option := 0) -> void:
	var depart := jeu.chapitre
	match jeu.genre():
		Jeu.Genre.RECIT:
			clavier()
		Jeu.Genre.FRONDE:
			clavier()
			while jeu.chapitre == depart and jeu.pierres > 0:
				attendre_ouverture()
				clavier()
				jeu._process(0.6)
		Jeu.Genre.MESURE:
			clavier()
			for i in 12:
				if jeu.chapitre != depart:
					break
				attendre_ouverture()
				clavier()
				jeu._process(jeu.periode() * 0.5)
		Jeu.Genre.CHOIX:
			toucher()
			verifier(jeu.en_choix(), "Choix ouvert dans " + titre())
			clavier()
			verifier(jeu.en_choix(), "Espace ne tranche pas dans " + titre())
			if option == 0:
				toucher(300, 650)
			else:
				clavier(KEY_RIGHT)
			verifier(jeu.phase == Jeu.Phase.ISSUE, "Issue du choix dans " + titre())
			toucher()
	verifier(jeu.chapitre > depart, "Chapitre terminé : " + nom_du_chapitre(depart))

func nom_du_chapitre(i: int) -> String:
	return Jeu.CHAPITRES[i].titre

func jusqu_a(nom: String, options := {}) -> void:
	for i in 40:
		if titre() == nom:
			return
		reussir(int(options.get(jeu.ch().get("cle", ""), 0)))
	verifier(false, "Chapitre introuvable : " + nom)

func _ready() -> void:
	# La sauvegarde du joueur ne doit jamais servir de fixture.
	if not OS.get_user_data_dir().contains("/.local/test-") or SaveManager.has_save():
		push_error("Utiliser tests/test.sh dans un dossier de données vierge.")
		get_tree().quit(2)
		return
	# La scène principale doit porter le script du jeu, comme au lancement réel.
	var scene: Node = load("res://vallee.tscn").instantiate()
	verifier(scene is Jeu, "Scène principale")
	scene.free()
	demarrer()
	await get_tree().process_frame
	verifier(jeu.chapitre == 0, "Ouverture")
	var squelette: Array = jeu.monde.david.find_children("*", "Skeleton3D", true, false)
	verifier(squelette.size() == 1 and squelette[0].get_bone_count() == 67, "David articulé")
	verifier(jeu.monde.pas.is_playing(), "Action du pas chargée")
	for c in Jeu.CHAPITRES:
		for champ in ["voix", "consigne", "bouton"]:
			verifier(c.genre == Jeu.Genre.FIN or c.has(champ), "Champ %s de %s" % [champ, c.titre])

	# Acte I : pause, échecs, reprise.
	toucher()
	toucher(1210, 50)
	jeu._process(99.0)
	verifier(jeu.pause and jeu.duree == 0, "Pause")
	clavier()
	jeu._process(0.1)
	verifier(jeu.monde.pas.current_animation_position > 0, "Pas animé")
	jeu._process(15.0)
	verifier(jeu.phase == Jeu.Phase.ECHEC, "Délai du lion")
	clavier()
	clavier()
	for i in 5:
		toucher()
		jeu._process(0.6)
	verifier(jeu.phase == Jeu.Phase.ECHEC and jeu.pierres == 0, "Sacoche vide")
	clavier()
	reussir()
	verifier(jeu.chapitre == 1 and SaveManager.has_save(), "Lion repoussé")
	reussir()
	verifier(jeu.chapitre == 2 and GameState.has_oil and GameState.faith == 1, "Onction")
	jeu.free()
	GameState.checkpoint = 0
	GameState.faith = 0
	demarrer()
	verifier(jeu.chapitre == 2 and GameState.faith == 1, "Reprise après fermeture")
	toucher()
	jeu._process(0.8)
	toucher()
	clavier()
	verifier(jeu.notes == 1, "Pas de double touche")
	jeu._process(3.2)
	toucher()
	verifier(jeu.notes == 1, "Mesure sautée")
	for i in 2:
		jeu._process(1.6)
		clavier()
	verifier(jeu.chapitre == 3 and GameState.faith == 2, "Harpe")
	clavier()
	jeu._process(0.05)
	clavier()
	jeu._process(0.5)
	verifier(jeu.pierres == 4 and jeu.chapitre == 3, "Tir manqué")
	jeu._process(PI/5.5 - 0.05)
	clavier()
	jeu._process(0.6)
	verifier(jeu.bloque and jeu.pierres == 3 and jeu.chapitre == 3, "Garde de Goliath")
	attendre_ouverture()
	clavier()
	jeu._process(0.6)
	verifier(jeu.chapitre == 4 and GameState.goliath_defeated, "Goliath vaincu")

	# Actes II à IV par la voie fidèle.
	jusqu_a("Tsiklag")
	verifier(GameState.current_act == 2 and GameState.faith == 4, "Saül et Nabal épargnés")
	clavier()
	attendre_ouverture()
	clavier()
	jeu._process(0.6)
	verifier(jeu.touches == 1 and titre() == "Tsiklag", "Première pierre sur le pillard")
	jeu._process(25.0)
	verifier(jeu.phase == Jeu.Phase.ECHEC, "Fuite des pillards")
	clavier()
	jusqu_a("La révolte d’Absalom")
	verifier(GameState.faith == 8 and GameState.choix.get("bethsabee") == 0, "Nathan absent de la voie fidèle")
	jeu.free()
	GameState.faith = 0
	GameState.choix = {}
	demarrer()
	verifier(titre() == "La révolte d’Absalom" and GameState.faith == 8 and int(GameState.choix.get("saul", -1)) == 0, "Choix sauvegardés")
	jusqu_a("Le chant du berger")
	verifier(jeu.phase == Jeu.Phase.FIN and GameState.faith == 9 and GameState.current_act == 5, "Fin fidèle")
	verifier(jeu.fin()[0] == 8, "Fin : un homme selon le cœur de Dieu")
	jeu.free()
	demarrer()
	verifier(jeu.phase == Jeu.Phase.FIN, "Fin sauvegardée")

	# Seconde partie par la voie de la chute.
	toucher()
	verifier(jeu.chapitre == 0 and GameState.faith == 0 and GameState.parties == 1 and GameState.choix.is_empty(), "Nouvelle partie")
	var chute := {"saul": 1, "nabal": 1, "sanctuaire": 1, "bethsabee": 1, "absalom": 1}
	jusqu_a("Nathan", chute)
	verifier(GameState.faith == 2, "Chute de David")
	jusqu_a("Le chant du berger", chute)
	verifier(GameState.faith == 3 and jeu.fin()[0] == 0, "Fin : un roi parmi les rois")
	jeu.free()
	GameState.reinitialiser()
	GameState.checkpoint = 999
	SaveManager.save_game()
	demarrer()
	verifier(jeu.phase == Jeu.Phase.FIN, "Chapitre borné à la campagne")
	print("Parcours de la campagne • erreurs = ", erreurs)
	get_tree().quit(1 if erreurs else 0)
