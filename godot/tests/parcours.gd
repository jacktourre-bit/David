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
	evenement.position = Vector2(x, y)
	jeu._input(evenement)

func espace() -> void:
	var evenement := InputEventKey.new()
	evenement.pressed = true
	evenement.keycode = KEY_SPACE
	jeu._input(evenement)

func demarrer() -> void:
	jeu = Jeu.new()
	add_child(jeu)
	jeu.set_process(false)

func _ready() -> void:
	# La sauvegarde du joueur ne doit jamais servir de fixture.
	if not OS.get_user_data_dir().contains("/.local/test-") or SaveManager.has_save():
		push_error("Utiliser tests/test.sh dans un dossier de données vierge.")
		get_tree().quit(2)
		return
	demarrer()
	await get_tree().process_frame
	verifier(jeu.chapitre == 0, "Ouverture")
	var squelette := jeu.marbre.find_children("*", "Skeleton3D", true, false)
	verifier(squelette.size() == 1 and squelette[0].get_bone_count() == 67, "David articulé")
	verifier(jeu.pas.is_playing(), "Action du pas chargée")
	toucher()
	toucher(1210,50)
	jeu._process(99.0)
	verifier(jeu.pause and jeu.duree == 0, "Pause")
	espace()
	jeu._process(0.1)
	verifier(jeu.pas.current_animation_position > 0, "Pas animé")
	jeu._process(15.0)
	verifier(jeu.phase == Jeu.Phase.ECHEC, "Délai du lion")
	espace()
	espace()
	for i in 5:
		toucher()
		jeu._process(0.6)
	verifier(jeu.phase == Jeu.Phase.ECHEC and jeu.pierres == 0, "Sacoche vide")
	espace()
	toucher()
	jeu._process(PI/4.1)
	toucher()
	await get_tree().process_frame
	jeu._process(0.6)
	verifier(jeu.chapitre == 1 and SaveManager.has_save(), "Lion repoussé")
	await get_tree().process_frame
	espace()
	verifier(jeu.chapitre == 2 and GameState.has_oil and GameState.faith == 1, "Onction")
	jeu.free()
	GameState.checkpoint = 0
	GameState.faith = 0
	demarrer()
	verifier(jeu.chapitre == 2 and GameState.faith == 1, "Reprise après fermeture")
	toucher()
	jeu._process(0.8)
	toucher()
	espace()
	verifier(jeu.notes == 1, "Pas de double touche")
	jeu._process(3.2)
	toucher()
	verifier(jeu.notes == 1, "Mesure sautée")
	await get_tree().process_frame
	for i in 2:
		jeu._process(1.6)
		espace()
	verifier(jeu.chapitre == 3 and GameState.faith == 2, "Harpe")
	espace()
	await get_tree().process_frame
	jeu._process(0.05)
	espace()
	jeu._process(0.5)
	verifier(jeu.pierres == 4 and jeu.chapitre == 3, "Tir manqué")
	jeu._process(PI/5.5 - 0.05)
	espace()
	jeu._process(0.6)
	verifier(jeu.bloque and jeu.pierres == 3 and jeu.chapitre == 3, "Garde de Goliath")
	jeu._process(4*PI/5.5)
	espace()
	jeu._process(0.6)
	verifier(jeu.phase == Jeu.Phase.VICTOIRE, "Victoire")
	verifier(GameState.current_act == 2 and GameState.goliath_defeated, "Récompense")
	await get_tree().process_frame
	toucher()
	verifier(jeu.chapitre == 0 and GameState.checkpoint == 4, "Rejouer")
	jeu.free()
	demarrer()
	verifier(jeu.phase == Jeu.Phase.VICTOIRE and GameState.faith == 2, "Victoire sauvegardée")
	print("Parcours de l’acte I • erreurs = ", erreurs)
	get_tree().quit(1 if erreurs else 0)
