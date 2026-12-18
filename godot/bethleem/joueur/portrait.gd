extends RefCounted

var proche := true
var cadre: Transform3D
var angle := 0.0
var doigt := -1

func ouvrir(joueur: CharacterBody3D) -> void:
	cadre = joueur.camera.transform
	angle = joueur.apparence.rotation.y
	joueur.apparence.rotation.y = joueur.angle + PI - 0.26
	cadrer(joueur, true)

func cadrer(joueur: CharacterBody3D, visage: bool) -> void:
	proche = visage
	var centre := joueur.global_position + Vector3.UP * (1.62 if proche else 0.90)
	var recul := Vector3(0,0.014 if proche else 0.28,0.76 if proche else 2.45).rotated(Vector3.UP,joueur.angle)
	var test := PhysicsRayQueryParameters3D.create(centre, centre + recul, 1)
	var mur := joueur.get_world_3d().direct_space_state.intersect_ray(test)
	if not mur.is_empty():
		recul = (mur.position-centre)*0.87
	joueur.camera.global_position = centre + recul
	joueur.camera.look_at(centre)

func tourner(joueur: CharacterBody3D, e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		if e.pressed and doigt == -1:
			doigt = e.index
		elif not e.pressed and e.index == doigt:
			doigt = -1
	elif e is InputEventScreenDrag and e.index == doigt:
		joueur.apparence.rotation.y += e.relative.x*0.009
	elif e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_LEFT:
		joueur.apparence.rotation.y += e.relative.x*0.009
	elif e is InputEventKey and e.pressed and e.keycode in [KEY_LEFT,KEY_RIGHT]:
		joueur.apparence.rotation.y += 0.12 if e.keycode == KEY_RIGHT else -0.12

func restaurer(joueur: CharacterBody3D) -> void:
	joueur.camera.transform = cadre
	joueur.apparence.rotation.y = angle
	doigt = -1
