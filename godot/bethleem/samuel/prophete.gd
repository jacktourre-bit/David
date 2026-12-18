extends Node3D

var prenom := "Samuel"
var id := "samuel"
var metier := "Prophète"
var activite := "Discussion"
var logis := "isai"
var dedans := true
var corps := preload("res://bethleem/personnages/apparence.gd").new()
var corne := MeshInstance3D.new()
var lueur := OmniLight3D.new()

func _ready() -> void:
	add_child(corps)
	corps.configurer(id)
	position = Vector3(100,0,-1.7)
	var forme := CylinderMesh.new()
	forme.top_radius = 0.075
	forme.bottom_radius = 0.018
	forme.height = 0.37
	var ivoire := StandardMaterial3D.new()
	ivoire.albedo_color = Color("eab95a")
	corne.mesh = forme
	corne.material_override = ivoire
	add_child(corne)
	add_child(lueur)
	lueur.position = Vector3(0,2.1,-0.75)
	lueur.light_color = Color("ffcb71")
	lueur.light_energy = 0

func parler(delta: float, david: Vector3) -> void:
	var vers := david - position
	rotation.y = atan2(-vers.x, -vers.z)
	corps.animer(0, delta)
	corne.global_position = corps.poing()

func oindre(delta: float, temps: float) -> void:
	rotation.y = PI
	corps.animer(0, delta)
	var t := smoothstep(0,0.9,temps) * (1-smoothstep(2.1,3,temps))
	corps._lever_bras("UpperArm.R","LowerArm.R",Vector3(0.45,lerpf(-1,0.95,t),-t))
	corps._lever_bras("LowerArm.R","Fist.R",Vector3(-0.45*t,lerpf(-1,1.6,t),-1))
	corne.global_position = corps.poing()
	corne.rotation.x = -1.75*t
	lueur.light_energy = t*1.1

# Pendant le plan, les témoins gardent leur itinéraire en mémoire.
var temoins := {}

func reunir(personnes: Dictionary) -> void:
	for i in 2:
		var frere: Node3D = personnes[["eliab","abinadab"][i]]
		temoins[frere] = [frere.transform, frere.posture.transform]
		frere.posture.transform = Transform3D.IDENTITY
		frere.position = Vector3(101.45,0,-2.36 + 2.05*i)
		frere.look_at(Vector3(100,0,-1.35))

func disperser() -> void:
	for frere in temoins:
		frere.transform = temoins[frere][0]
		frere.posture.transform = temoins[frere][1]
	temoins.clear()
