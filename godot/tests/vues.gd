extends Node

# Un répertoire de données dédié protège les parties du joueur.
var jeu := preload("res://bethleem/bethleem.tscn").instantiate()

func _ready() -> void:
	if not OS.get_user_data_dir().contains("/.local/test-"):
		printerr("Utiliser le script vues.sh pour isoler les sauvegardes.")
		get_tree().quit(1)
		return
	DirAccess.make_dir_recursive_absolute("user://vues")
	var accueil := preload("res://bethleem/accueil.tscn").instantiate()
	add_child(accueil)
	await photo("accueil")
	accueil.free()
	add_child(jeu)
	await photo("depart")
	jeu.agir("guide")
	await photo("depart-guide")
	jeu.agir("fermer")
	for lieu in jeu.LIEUX:
		jeu.zone = lieu
		jeu._placer(jeu.Plan.CENTRES[lieu] + Vector3(0,0,1.3), 0.0)
		await photo(lieu)
	jeu.zone = ""
	jeu._placer(Vector3(-2,0,7), -0.27)
	await photo("matin")
	jeu.joueur.apparence.rotation.y = PI - 0.35
	await photo("berger")
	jeu.agir("portrait")
	await photo("portrait")
	jeu.agir("cadre")
	await photo("statue")
	# Examiner les deux raccords au poignet dans la lumière de la place.
	for cote in [-1,1]:
		var centre: Vector3 = jeu.joueur.global_position + Vector3(0.27*cote,0.758,0.17).rotated(Vector3.UP,jeu.joueur.angle)
		jeu.joueur.camera.global_position = centre + Vector3(0.255*cote,0.015,0.105).rotated(Vector3.UP,jeu.joueur.angle)
		jeu.joueur.camera.look_at(centre)
		await photo("main-gauche" if cote == 1 else "main-droite")
	jeu.agir("fermer")
	jeu.joueur.apparence.rotation.y = -0.27
	jeu.agir("guide")
	jeu.agir("voir/1")
	await photo("orientation")
	jeu.agir("fermer")
	jeu._placer(Vector3(1,0,9.3), -0.15)
	jeu.agir("parler/isai")
	await photo("dialogue")
	jeu.agir("journal")
	await photo("journal")
	jeu.agir("attendre/18")
	jeu._placer(Vector3(-2,0,7), -0.27)
	await photo("soir")
	jeu.agir("attendre/22")
	await photo("nuit")
	jeu.agir("attendre/8")
	jeu._placer(Vector3(0,0,-14.5), 0.0)
	jeu.agir("troupeau")
	await photo("lion")
	var pression := InputEventScreenTouch.new()
	pression.index = 17
	pression.pressed = true
	pression.position = Vector2(1090,615)
	jeu._input(pression)
	await photo("visee")
	jeu.visee.fermer(jeu.joueur)
	jeu._victoire()
	jeu.agir("journal")
	await photo("suite")
	jeu.agir("talents")
	await photo("talents")
	jeu.agir("apprendre/guide")
	jeu.agir("fermer")
	await photo("guide")
	jeu.agir("parler/isai")
	jeu.agir("reponse/0")
	jeu.agir("fermer")
	jeu.zone = "isai"
	jeu._placer(Vector3(100,0,0), 0)
	jeu.agir("parler/samuel")
	await photo("samuel")
	jeu.agir("reponse/0")
	await get_tree().create_timer(1.2).timeout
	await photo("onction")
	print("Vues dans ", ProjectSettings.globalize_path("user://vues"))
	get_tree().quit()

func photo(nom: String) -> void:
	for i in 4:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var fichier := "user://vues/" + nom + ".png"
	var sortie := get_viewport().get_texture().get_image().save_png(fichier)
	if sortie != OK:
		get_tree().quit(1)
