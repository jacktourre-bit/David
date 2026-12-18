extends RefCounted

const Dialogues := preload("res://bethleem/quetes/dialogues.gd")
const DEBUT := {"troupeau": 1, "pain": 0, "eau": 0, "onction": 0}
const PERSONNES := ["isai", "eliab", "abinadab", "voisine", "potier", "enfant", "samuel"]

var etapes := DEBUT.duplicate()
var conversations := {}
var foi := 0
var _interlocuteur := ""
var _echange := {}


func salut(id: String, heure: float) -> String:
	return Dialogues.salut(id, heure, etapes, foi)


func dialogue(id: String, heure: float, activite: String) -> Dictionary:
	_interlocuteur = id
	var voeu: int = conversations.get("samuel", {}).get("onction", -1)
	_echange = Dialogues.ouvrir(id, heure, activite, etapes, conversations.get(id, {}), foi, voeu)
	if _echange.is_empty():
		return {}
	return {"texte": _echange.texte, "choix": _echange.choix}


func repondre(id: String, index: int) -> String:
	if id != _interlocuteur or _echange.is_empty() or index < 0 or index >= _echange.choix.size():
		return ""
	var replique: String = _echange.suites[index]
	var carnet: Dictionary = conversations.get(id, {})
	# Le père envoie David et Samuel lui donne l’onction dans les deux cas.
	# La manière de répondre change la foi et les souvenirs de la famille.
	match _echange.action:
		"convocation":
			etapes.onction = 2
			if _echange.cle == "retour" and index == 0:
				foi += 1
		"onction":
			etapes.onction = 3
			if index == 0:
				foi += 1
	if index == 0:
		match _echange.action:
			"prendre_pain": etapes.pain = 1
			"prendre_eau": etapes.eau = 1
			"donner_pain":
				etapes.pain = 3
				foi += 1
			"donner_eau":
				etapes.eau = 3
				foi += 1
	carnet[_echange.cle] = index
	conversations[id] = carnet
	_echange = {}
	return replique


func evenement(cle: String) -> String:
	match cle:
		"puits":
			if etapes.eau == 1:
				etapes.eau = 2
				return "Cruche remplie ! Rapporte-la à Ner."
			return "L’eau du puits est fraîche."
		"troupeau":
			if etapes.troupeau == 1:
				etapes.troupeau = 2
				return "Maintiens, glisse vers le lion puis relâche."
		"lion":
			if etapes.troupeau == 2:
				etapes.troupeau = 3
				etapes.onction = 1
				foi += 2
				return "Le lion s’enfuit. Le troupeau est sauf !  ·  Foi +2"
	return ""


func journal() -> Array:
	var mission := {"titre": "Le troupeau", "texte": "Rejoins les bêtes d’Isaï au nord du puits.", "cible": "troupeau"}
	match etapes.troupeau:
		2: mission.merge({"texte": "Repousse le lion à la fronde, près du troupeau.", "cible": "lion"}, true)
		3: mission.merge({"texte": "Le troupeau est sauf.  ·  Foi +2", "cible": ""}, true)
	var pain := {"titre": "Le pain d’orge", "texte": "Parle à Noémi, la voisine.", "cible": "voisine"}
	match etapes.pain:
		1: pain.merge({"texte": "Porte la galette de Noémi à ton frère Éliab.", "cible": "eliab"}, true)
		3: pain.merge({"texte": "Pain partagé avec Éliab.  ·  Foi +1", "cible": ""}, true)
	var eau := {"titre": "L’eau du potier", "texte": "Parle à Ner, le potier.", "cible": "potier"}
	match etapes.eau:
		1: eau.merge({"texte": "Remplis la cruche de Ner au puits de la place.", "cible": "puits"}, true)
		2: eau.texte = "Rapporte la cruche pleine à Ner."
		3: eau.merge({"texte": "Ner a pu pétrir son argile.  ·  Foi +1", "cible": ""}, true)
	var liste := [mission, pain, eau]
	if etapes.onction > 0:
		var appel := {"titre": "L’onction", "texte": "Retourne auprès de ton père, Isaï.", "cible": "isai"}
		if etapes.onction == 2:
			appel.texte = "Rejoins Samuel dans la maison d’Isaï."
			appel.cible = "samuel"
		elif etapes.onction == 3:
			appel.texte = "Samuel t’a oint devant tes frères."
			appel.cible = ""
		liste.append(appel)
	return liste


func donnees() -> Dictionary:
	return {"etapes": etapes.duplicate(), "conversations": conversations.duplicate(true), "foi": foi}


static func _entier(valeur: Variant, plafond: int) -> bool:
	return typeof(valeur) in [TYPE_INT, TYPE_FLOAT] and valeur >= 0 and valeur <= plafond and int(valeur) == valeur


func restaurer(d: Dictionary) -> void:
	# Les champs manquants ou illisibles reprennent leur valeur initiale.
	_echange = {}
	etapes = DEBUT.duplicate()
	conversations = {}
	if d.get("etapes") is Dictionary:
		for cle in DEBUT:
			var valeur: Variant = d.etapes.get(cle)
			if _entier(valeur, 3) and valeur >= DEBUT[cle]:
				if cle != "pain" or valeur != 2:
					etapes[cle] = int(valeur)
	# Les premières parties de Bethléem s’arrêtaient après le lion.
	etapes.onction = maxi(1, etapes.onction) if etapes.troupeau == 3 else 0
	if d.get("conversations") is Dictionary:
		for id in PERSONNES:
			var carnet: Variant = d.conversations.get(id)
			if carnet is Dictionary:
				for cle in carnet:
					if cle is String and _entier(carnet[cle], 1):
						if not conversations.has(id):
							conversations[id] = {}
						conversations[id][cle] = int(carnet[cle])
	foi = int(d.foi) if _entier(d.get("foi"), 6) else 0
