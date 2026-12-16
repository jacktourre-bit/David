extends Node

const SAVE_PATH := "user://savegame.dat"
const ENCRYPTION_KEY := "DavidLElu_SecretKey_2026"  # À changer en production

func save_game() -> void:
	var data := {
		"has_oil": GameState.has_oil,
		"faith": GameState.faith,
		"strength": GameState.strength,
		"has_met_samuel": GameState.has_met_samuel,
		"goliath_defeated": GameState.goliath_defeated,
		"current_act": GameState.current_act
	}
	
	var json_string := JSON.stringify(data)
	var json_bytes := json_string.to_utf8_buffer()
	var compressed := json_bytes.compress(FileAccess.COMPRESSION_GZIP)
	
	var file := FileAccess.open_encrypted_with_pass(SAVE_PATH, FileAccess.WRITE, ENCRYPTION_KEY)
	if file:
		file.store_buffer(compressed)
		file.close()
		print("Sauvegarde chiffrée + compressée effectuée")
	else:
		push_error("Échec de la sauvegarde")

func load_game() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	
	var file := FileAccess.open_encrypted_with_pass(SAVE_PATH, FileAccess.READ, ENCRYPTION_KEY)
	if not file:
		push_error("Impossible d'ouvrir la sauvegarde (clé incorrecte ou fichier corrompu)")
		return false
	
	var compressed := file.get_buffer(file.get_length())
	file.close()
	
	var json_bytes := compressed.decompress_dynamic(-1, FileAccess.COMPRESSION_GZIP)
	var json_string := json_bytes.get_string_from_utf8()
	
	var json := JSON.new()
	if json.parse(json_string) != OK:
		return false
	
	var data: Dictionary = json.data
	
	GameState.has_oil = data.get("has_oil", false)
	GameState.faith = data.get("faith", 0)
	GameState.strength = data.get("strength", 2)
	GameState.has_met_samuel = data.get("has_met_samuel", false)
	GameState.goliath_defeated = data.get("goliath_defeated", false)
	GameState.current_act = data.get("current_act", 1)
	
	print("Sauvegarde chiffrée + compressée chargée")
	return true

func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)
