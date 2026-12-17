extends Node

# Variables utilisées dans les dialogues et les sauvegardes
var has_oil: bool = false
var faith: int = 0
var strength: int = 2
var has_met_samuel: bool = false
var goliath_defeated: bool = false
var current_act: int = 1

# 0 = troupeau, 1 = onction, 2 = harpe, 3 = duel, 4 = victoire
var checkpoint: int = 0

func _ready() -> void:
	# Permet à Dialogue Manager d’accéder à ces variables
	var manager := get_node_or_null("/root/DialogueManager")
	if manager and "game_states" in manager:
		manager.game_states = [self]

# Fonctions appelables depuis le dialogue avec "do"
func give_oil() -> void:
	has_oil = true

func add_faith(amount: int = 1) -> void:
	faith += amount

func set_act(act: int) -> void:
	current_act = act
