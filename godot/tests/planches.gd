extends Node

# Enregistre une capture par chapitre dans user://planches pour contrôler les illustrations.
# xvfb-run godot --path godot res://tests/planches.tscn
func _ready() -> void:
	var jeu := preload("res://vallee.gd").new()
	add_child(jeu)
	jeu.set_process(false)
	DirAccess.make_dir_recursive_absolute("user://planches")
	var filtre := OS.get_environment("PLANCHES")
	for i in jeu.CHAPITRES.size():
		if filtre != "" and not ("%02d" % i) in filtre.split(","):
			continue
		for action in 2:
			jeu.chapitre = i
			jeu.entree()
			if action:
				if jeu.genre() in [jeu.Genre.RECIT, jeu.Genre.FIN]:
					continue
				jeu.jouer()
				jeu._process(1.9)
			jeu.monde.actualiser(0.0); jeu.hud.queue_redraw()
			for k in 3:
				await get_tree().process_frame
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("user://planches/%02d-%d.png" % [i, action])
	get_tree().quit()
