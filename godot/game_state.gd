extends Node

# Variables utilisées dans les dialogues et les sauvegardes
var has_oil: bool = false
var faith: int = 0
var strength: int = 2
var has_met_samuel: bool = false
var goliath_defeated: bool = false
var current_act: int = 1

# Indice du chapitre atteint dans la campagne (0 à 3 : acte I, 4 : géant tombé, puis actes II à IV).
var checkpoint: int = 0
# Choix moraux, par clé de chapitre : 0 pour la première option, 1 pour la seconde.
var choix: Dictionary = {}
# Nombre de campagnes déjà menées à leur terme.
var parties: int = 0

func _ready() -> void:
	# Permet à Dialogue Manager d’accéder à ces variables
	var manager := get_node_or_null("/root/DialogueManager")
	if manager and "game_states" in manager:
		manager.game_states = [self]

# Fonctions appelables depuis le dialogue avec "do"
func give_oil() -> void:
	has_oil = true

func add_faith(amount: int = 1) -> void:
	faith = maxi(0, faith + amount)

func set_act(act: int) -> void:
	current_act = act

# Recommence la campagne en gardant le compte des parties achevées.
func reinitialiser() -> void:
	has_oil = false
	faith = 0
	strength = 2
	has_met_samuel = false
	goliath_defeated = false
	current_act = 1
	checkpoint = 0
	choix = {}
	parties += 1
