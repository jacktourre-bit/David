extends RefCounted

const Horloge := preload("res://bethleem/horloge.gd")
const PAS := 0.1
const PAS_PAR_HEURE := int(Horloge.DUREE_JOUR / 24 / PAS)

static func _echec(detail: String) -> int:
	push_error(detail)
	return 1

static func verifier(population: Node3D, obstacles: Array[Rect2]) -> int:
	var carte := population.get_world_3d().navigation_map
	for i in 12:
		if NavigationServer3D.map_get_iteration_id(carte) > 0:
			break
		await population.get_tree().physics_frame
	if NavigationServer3D.map_get_iteration_id(carte) == 0:
		return _echec("La carte de navigation du village n’est pas synchronisée")
	var habitants: Array = population.personnes.values()
	if habitants.size() < 6:
		return _echec("Il manque des habitants à Bethléem")
	var matin := {}
	var activites := {}
	var passages := {}
	var positions := {}
	var dedans := {}
	population.regler_heure(0.0)
	for personne in habitants:
		activites[personne.id] = {}
		passages[personne.id] = 0
		positions[personne.id] = personne.position
		dedans[personne.id] = personne.dedans

	# Une seule mise à l’heure. Les habitants trouvent ensuite leur chemin sur
	# les régions réelles du village et des maisons, pendant 900 secondes de jeu.
	for pas in 24 * PAS_PAR_HEURE:
		var heure := float(pas) / PAS_PAR_HEURE
		population.actualiser(heure, PAS, Vector3.ZERO)
		for personne in habitants:
			var id: String = personne.id
			var lieu: Vector3 = personne.position
			var activite: String = personne.activite
			activites[id][activite] = true
			if personne.dedans != dedans[id]:
				passages[id] += 1
				dedans[id] = personne.dedans
			elif lieu.distance_to(positions[id]) > personne.vitesse * PAS + 0.001:
				return _echec("%s se téléporte hors d’une porte" % id)
			positions[id] = lieu
			if activite == "En chemin":
				if heure - personne.etape.heure > 0.75:
					return _echec("%s reste bloqué à %.2f h en %s" % [id, heure, lieu])
				for rectangle in obstacles:
					if rectangle.has_point(Vector2(lieu.x, lieu.z)):
						return _echec("%s traverse un obstacle en %s" % [id, lieu])
				for voisin in habitants:
					if voisin != personne and lieu.distance_to(voisin.position) < 0.53:
						return _echec("%s et %s se superposent à %.2f h" % [id, voisin.id, heure])
			elif lieu.distance_to(personne.etape.but) > 0.2:
				return _echec("%s n’a pas atteint son lieu de %s" % [id, activite])
			if pas == 8 * PAS_PAR_HEURE:
				if activite != "Travail" or personne.dedans:
					return _echec("%s ne travaille pas dehors à 8 h" % id)
				matin[id] = lieu
			if pas == 18 * PAS_PAR_HEURE:
				if activite != "Discussion" or lieu.distance_to(matin[id]) < 1:
					return _echec("%s n’a pas changé de lieu pour la discussion du soir" % id)
			if pas == 23 * PAS_PAR_HEURE and (activite != "Sommeil" or not personne.dedans):
				return _echec("%s ne dort pas chez lui à 23 h" % id)
	for id in activites:
		for etape in ["Lever", "Travail", "Repas", "Discussion", "Sommeil", "En chemin"]:
			if not activites[id].has(etape):
				return _echec("%s a manqué l’activité %s" % [id, etape])
		if passages[id] < 2:
			return _echec("%s n’a pas franchi sa porte à l’aller et au retour" % id)
	return 0
