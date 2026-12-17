extends RefCounted

# Décors de l’acte 3. Voir decors/acte1.gd pour le modèle.

const F := preload("res://formes.gd")

static func construire(_scene: String, _p: Node3D) -> bool:
	return false

static func animer(_scene: String, _p: Node3D, _etat: Dictionary) -> void:
	pass
