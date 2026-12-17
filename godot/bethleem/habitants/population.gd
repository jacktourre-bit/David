extends Node3D

signal passage(porte: String)

const Plan := preload("res://bethleem/plan.gd")
const Navigation := preload("res://bethleem/habitants/navigation.gd")
const Emploi := preload("res://bethleem/habitants/emploi_du_temps.gd")
const Habitant := preload("res://bethleem/habitants/habitant.tscn")

var personnes: Dictionary = {}

func installer(obstacles: Array[Rect2], heure: float) -> void:
	add_child(Navigation.region(Rect2(-29, -29, 58, 58), obstacles))
	for centre: Vector3 in Plan.CENTRES.values():
		var origine := Vector2(centre.x, centre.z) - Vector2(4.5, 4.5)
		add_child(Navigation.region(Rect2(origine, Vector2(9, 9)), obstacles))
	for id in Emploi.FOYERS:
		var habitant := Habitant.instantiate()
		add_child(habitant)
		habitant.installer(id)
		habitant.passage.connect(passage.emit)
		personnes[id] = habitant
	regler_heure(heure)

func regler_heure(heure: float) -> void:
	for id in personnes:
		personnes[id].regler_heure(heure)

func actualiser(heure: float, delta: float, david: Vector3) -> void:
	for id in personnes:
		personnes[id].actualiser(heure, delta, david)
