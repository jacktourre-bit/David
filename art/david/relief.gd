extends SceneTree

# Échange hors jeu avec relief.py. L'ordre est celui du maillage Godot final.
func _initialize() -> void:
	var chemin := OS.get_cmdline_user_args()[0]
	if chemin.ends_with(".rgba"):
		var octets := FileAccess.get_file_as_bytes(chemin)
		var image := Image.create_from_data(256,octets.size()/1024,false,Image.FORMAT_RGBA8,octets)
		var erreur := ResourceSaver.save(image,"res://bethleem/personnages/patine.res",ResourceSaver.FLAG_COMPRESS)
		quit(erreur)
		return
	var david = load("res://bethleem/personnages/statue.gd").new()
	root.add_child(david)
	david.configurer("david")
	var a: Array = david.squelette.get_node("David").mesh.surface_get_arrays(0)
	var fichier := FileAccess.open(chemin,FileAccess.WRITE)
	fichier.store_buffer(a[Mesh.ARRAY_VERTEX].to_byte_array())
	fichier.store_buffer(a[Mesh.ARRAY_NORMAL].to_byte_array())
	fichier.store_buffer(a[Mesh.ARRAY_INDEX].to_byte_array())
	fichier.store_32(a[Mesh.ARRAY_VERTEX].size())
	fichier.close()
	quit()
