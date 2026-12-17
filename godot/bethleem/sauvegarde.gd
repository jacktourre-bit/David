extends RefCounted

# Le récit garde son propre fichier et sa propre gestion des chapitres.
const FICHIER := "user://bethleem.json"
const Plan = preload("res://bethleem/plan.gd")

static func ecrire(zone: String, position: Vector3, angle: float, heure: float, suivi: int, quetes: Dictionary) -> bool:
	var fichier := FileAccess.open(FICHIER + ".tmp", FileAccess.WRITE)
	if not fichier:
		return false
	fichier.store_string(JSON.stringify({
		"version": 1, "zone": zone, "x": position.x, "z": position.z,
		"angle": angle, "heure": heure, "suivi": suivi, "quetes": quetes
	}))
	var erreur := fichier.get_error()
	fichier.close()
	return erreur == OK and DirAccess.rename_absolute(FICHIER + ".tmp", FICHIER) == OK

static func lire() -> Dictionary:
	if not FileAccess.file_exists(FICHIER):
		return {}
	var contenu: Variant = JSON.parse_string(FileAccess.get_file_as_string(FICHIER))
	if not contenu is Dictionary or contenu.get("version") != 1:
		return {}
	var zone: Variant = contenu.get("zone")
	if not zone is String or (zone != "" and not zone in Plan.CENTRES):
		return {}
	for cle in ["x", "z", "heure", "angle", "suivi"]:
		if not contenu.get(cle) is float or not is_finite(contenu[cle]):
			return {}
	var lieu := Vector3(contenu.x, 0, contenu.z)
	var centre: Vector3 = Plan.CENTRES.get(zone, Vector3.ZERO)
	var limite := 4.9 if zone != "" else 35.0
	if absf(lieu.x - centre.x) > limite or absf(lieu.z - centre.z) > limite:
		return {}
	if not contenu.get("quetes") is Dictionary:
		return {}
	contenu.position = lieu
	return contenu
