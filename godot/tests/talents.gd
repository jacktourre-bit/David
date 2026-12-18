extends RefCounted

const Talents := preload("res://bethleem/progression/talents.gd")

static func _verifier(ok: bool, detail: String) -> int:
	if ok:
		return 0
	push_error(detail)
	return 1

static func verifier() -> int:
	var erreurs := 0
	var livre := Talents.new()
	var etapes := {"pain": 1, "eau": 2, "troupeau": 1}
	erreurs += _verifier(not livre.apprendre("attention", etapes), "Aucun point avant une quête terminée")
	etapes.pain = 3
	livre.restaurer(null, etapes)
	erreurs += _verifier(livre.points(etapes) == 1, "Récompense d’une ancienne partie")
	erreurs += _verifier(not livre.apprendre("inconnu", etapes), "Talent inconnu refusé")
	erreurs += _verifier(livre.apprendre("attention", etapes), "Premier achat au choix")
	erreurs += _verifier(livre.points(etapes) == 0 and not livre.apprendre("guide", etapes), "Solde épuisé")
	etapes.eau = 3
	erreurs += _verifier(not livre.apprendre("attention", etapes) and livre.points(etapes) == 1, "Pas de double dépense")
	erreurs += _verifier(livre.apprendre("pas", etapes), "Deuxième quête, deuxième talent")
	var copie := Talents.new()
	copie.restaurer(JSON.parse_string(JSON.stringify(livre.donnees())), etapes)
	erreurs += _verifier(copie.acquis("attention") and copie.acquis("pas") and copie.points(etapes) == 0, "Reprise du livre")
	copie.restaurer([false, "guide", "guide", "autre", "pas", "attention"], etapes)
	erreurs += _verifier(copie.donnees() == ["guide", "pas"], "Filtrage des doublons et dépassements de solde")
	copie.restaurer({}, etapes)
	erreurs += _verifier(copie.points(etapes) == 2 and copie.donnees().is_empty(), "Livre illisible réinitialisé")
	return erreurs
