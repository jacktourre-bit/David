extends Node

const SAVE_PATH := "user://savegame.dat"
const ENCRYPTION_KEY := "DavidLElu_SecretKey_2026"  # À changer en production

func save_game() -> bool:
	var data := {
		"checkpoint": GameState.checkpoint,
		"has_oil": GameState.has_oil,
		"faith": GameState.faith,
		"strength": GameState.strength,
		"has_met_samuel": GameState.has_met_samuel,
		"goliath_defeated": GameState.goliath_defeated,
		"current_act": GameState.current_act,
		"choix": GameState.choix,
		"parties": GameState.parties
	}
	
	var json_string := JSON.stringify(data)
	var json_bytes := json_string.to_utf8_buffer()
	var compressed := json_bytes.compress(FileAccess.COMPRESSION_GZIP)
	
	var file := FileAccess.open_encrypted_with_pass(SAVE_PATH + ".tmp", FileAccess.WRITE, ENCRYPTION_KEY)
	if not file:
		return false
	var ok := file.store_buffer(compressed)
	file.close()
	if not ok:
		return false
	return DirAccess.rename_absolute(SAVE_PATH + ".tmp", SAVE_PATH) == OK

func load_game() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	
	var file := FileAccess.open_encrypted_with_pass(SAVE_PATH, FileAccess.READ, ENCRYPTION_KEY)
	if not file:
		push_error("Impossible d'ouvrir la sauvegarde (clé incorrecte ou fichier corrompu)")
		return false
	
	var compressed := file.get_buffer(file.get_length())
	file.close()
	
	var json_bytes := compressed.decompress_dynamic(65536, FileAccess.COMPRESSION_GZIP)
	var json_string := json_bytes.get_string_from_utf8()
	
	var json := JSON.new()
	if json.parse(json_string) != OK:
		return false
	
	if typeof(json.data) != TYPE_DICTIONARY:
		return false
	var data: Dictionary = json.data
	for key in ["has_oil", "has_met_samuel", "goliath_defeated"]:
		if data.has(key) and typeof(data[key]) != TYPE_BOOL:
			return false
	for key in ["checkpoint", "faith", "strength", "current_act", "parties"]:
		if data.has(key) and typeof(data[key]) not in [TYPE_INT, TYPE_FLOAT]:
			return false
	var choix := {}
	if data.has("choix"):
		if typeof(data["choix"]) != TYPE_DICTIONARY:
			return false
		for cle in data["choix"]:
			if typeof(data["choix"][cle]) not in [TYPE_INT, TYPE_FLOAT]:
				return false
			choix[String(cle)] = clampi(int(data["choix"][cle]), 0, 1)
	# Le jeu borne lui-même le chapitre à la longueur de la campagne.
	GameState.checkpoint = maxi(int(data.get("checkpoint", 0)), 0)
	GameState.choix = choix
	GameState.parties = maxi(int(data.get("parties", 0)), 0)
	GameState.has_oil = data.get("has_oil", false)
	GameState.faith = maxi(int(data.get("faith", 0)), 0)
	GameState.strength = int(data.get("strength", 2))
	GameState.has_met_samuel = data.get("has_met_samuel", false)
	GameState.goliath_defeated = data.get("goliath_defeated", false)
	GameState.current_act = int(data.get("current_act", 1))
	
	print("Sauvegarde chiffrée + compressée chargée")
	return true

func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)
