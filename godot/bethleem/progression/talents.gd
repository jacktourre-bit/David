extends RefCounted

# Identifiants stables, dans l’ordre du livre du berger.
const IDS := ["pas", "attention", "guide"]
var _appris: Array[String] = []

# Déduire le solde de l’état des quêtes évite de payer deux fois une quête
# et crédite aussi les parties sauvegardées avant l’arrivée des talents.
func points(etapes: Dictionary) -> int:
	var solde := -_appris.size()
	for etape in etapes.values():
		if (etape is int or etape is float) and etape == 3:
			solde += 1
	return maxi(0, solde)

func acquis(id: String) -> bool:
	return id in _appris

func apprendre(id: String, etapes: Dictionary) -> bool:
	if id not in IDS or acquis(id) or points(etapes) == 0:
		return false
	_appris.append(id)
	return true

func donnees() -> Array:
	return _appris.duplicate()

func restaurer(d: Variant, etapes: Dictionary) -> void:
	_appris.clear()
	if d is Array:
		for id in d:
			if id is String:
				apprendre(id, etapes)
