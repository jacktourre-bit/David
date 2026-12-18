extends RefCounted

const Plan := preload("res://bethleem/plan.gd")

# Le foyer détermine aussi la porte à franchir et les coordonnées des meubles.
const FOYERS := {
	"isai": {"nom": "Isaï", "metier": "Éleveur", "logis": "isai", "lit": -2.5},
	"eliab": {"nom": "Éliab", "metier": "Berger", "logis": "isai", "lit": 2.5},
	"abinadab": {"nom": "Abinadab", "metier": "Cultivateur", "logis": "isai", "lit": 4.0},
	"potier": {"nom": "Ner", "metier": "Potier", "logis": "atelier", "lit": -2.5},
	"voisine": {"nom": "Noémi", "metier": "Boulangère", "logis": "voisine", "lit": -2.5},
	"enfant": {"nom": "Joël", "metier": "Apprenti potier", "logis": "voisine", "lit": 2.5},
}

var journee: Array[Dictionary] = []
var maison: Vector3
var lit: float

func _init(id: String) -> void:
	maison = Plan.CENTRES[FOYERS[id].logis]
	lit = FOYERS[id].lit
	# Heures décimales. Espacer les départs évite une file dans l'embrasure.
	match id:
		"isai":
			_lever(5.5)
			_dehors(6.5, 1.45, 7, Vector3.BACK)
			_dehors(8.75, -2.8, 1.5, Vector3.RIGHT)
			_dehors(10, -3.2, -15.5, Vector3.LEFT)
			_repas(11.6, -0.85)
			_dehors(14.2, -3.1, -8, Vector3.FORWARD)
			_dehors(16, 2, 8, Vector3.LEFT)
			_discuter(17.5, -4.5, 2, Vector3.RIGHT)
			_repas(19.2, -0.85)
			_coucher(21.3)
		"eliab":
			_lever(5.25)
			_dehors(6, -3, -13, Vector3.LEFT)
			_dehors(9.75, 2, -16, Vector3.LEFT)
			_repas(11.9, 0.1)
			_dehors(14, 8, -21, Vector3.RIGHT)
			_dehors(16.2, -3, -13.5, Vector3.LEFT)
			_discuter(17.25, 2.8, -3, Vector3.RIGHT)
			_repas(19.45, 0.1)
			_coucher(21.1)
		"abinadab":
			_lever(5.75)
			_dehors(6.2, 8, -19, Vector3.FORWARD)
			_dehors(8.5, 15, -22, Vector3.RIGHT)
			_dehors(10.5, 3.2, -2, Vector3.BACK)
			_repas(12.35, 1.05)
			_dehors(13.6, 11, -22, Vector3.FORWARD)
			_dehors(15.8, 19, -20, Vector3.LEFT)
			_discuter(17, 4.6, -3, Vector3.LEFT)
			_repas(19.8, 1.05)
			_coucher(20.8)
		"potier":
			_lever(5.75)
			_dedans(6.25, "Travail", 1.25, 0, Vector3.RIGHT)
			_dehors(7.5, -7, 1.8, Vector3.RIGHT)
			_dehors(10.5, -3.2, -0.5, Vector3.RIGHT)
			_repas(12, 0)
			_dedans(13.25, "Travail", 1.25, 0, Vector3.RIGHT)
			_dehors(15.75, -7.5, -2, Vector3.LEFT)
			_discuter(17.5, -2.7, 2, Vector3.LEFT)
			_repas(19.6, 0)
			_coucher(21)
		"voisine":
			_lever(5)
			_dedans(5.5, "Travail", -1.15, 0, Vector3.LEFT)
			_dehors(7, 7, 1.8, Vector3.LEFT)
			_dehors(9.5, 2.5, 0, Vector3.LEFT)
			_dedans(11, "Travail", 1.5, 0, Vector3.RIGHT)
			_repas(11.75, -0.5)
			_dehors(13.75, 7, -1.6, Vector3.LEFT)
			_dehors(16, 3.5, 6, Vector3.FORWARD)
			_discuter(17.5, 3.2, 3, Vector3.LEFT)
			_repas(19, -0.5)
			_coucher(21.25)
		"enfant":
			_lever(6.25)
			_dehors(7.25, 3.4, -1.7, Vector3.LEFT)
			_dehors(8.2, -2.25, -1, Vector3.RIGHT)
			_dehors(8.8, -6.5, 0, Vector3.BACK)
			_dehors(10.75, 2, 3, Vector3.FORWARD)
			_repas(12, 0.5)
			_dehors(13.5, -6.5, -2, Vector3.LEFT)
			_dehors(16.6, 0, -2.5, Vector3.BACK)
			_discuter(17.5, 1.5, 3, Vector3.RIGHT)
			_repas(19.25, 0.5)
			_coucher(20.25)

func en_cours(heure: float) -> Dictionary:
	for i in range(journee.size() - 1, -1, -1):
		if heure >= journee[i].heure:
			return journee[i]
	return journee.back() # Le sommeil enjambe minuit.

func _lever(heure: float) -> void:
	_dedans(heure, "Lever", lit, -2, Vector3.BACK)

func _coucher(heure: float) -> void:
	_dedans(heure, "Sommeil", lit, -2, Vector3.FORWARD)

func _repas(heure: float, z: float) -> void:
	_dedans(heure, "Repas", -1.54, z, Vector3.LEFT)

func _dedans(heure: float, activite: String, x: float, z: float, regard: Vector3) -> void:
	journee.append({"heure": heure, "activite": activite, "dedans": true,
		"but": maison + Vector3(x, 0, z), "regard": regard})

func _dehors(heure: float, x: float, z: float, regard: Vector3, activite := "Travail") -> void:
	journee.append({"heure": heure, "activite": activite, "dedans": false,
		"but": Vector3(x, 0, z), "regard": regard})

func _discuter(heure: float, x: float, z: float, regard: Vector3) -> void:
	_dehors(heure, x, z, regard, "Discussion")
