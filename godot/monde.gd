extends Node3D

# Le monde 3D : vallée, lumière, caméra, David et le décor du chapitre en cours.
# La logique du jeu raisonne dans un plan de 1280 × 720 ; plan() le convertit en mètres.

const F := preload("res://formes.gd")
const DECORS := [preload("res://decors/acte1.gd"), preload("res://decors/acte2.gd"), preload("res://decors/acte3.gd"), preload("res://decors/acte4.gd")]
const MAIN := Vector3(-3.35, 1.95, 0.25)

var jeu: Node
var camera: Camera3D
var david: Node3D
var pas: AnimationPlayer
var mouvement: StringName
var plateau: Node3D
var decor: Variant
var soleil: DirectionalLight3D
var contre_jour: DirectionalLight3D
var milieu := Environment.new()
var ciel := ProceduralSkyMaterial.new()
var astre: MeshInstance3D
var pierre: MeshInstance3D
var fronde: Node3D
var marche := 0.0

static func plan(p: Vector2, z := 0.0) -> Vector3:
	return Vector3((p.x - 640.0) / 100.0, (541.0 - p.y) / 100.0, z)

func _ready() -> void:
	camera = Camera3D.new()
	camera.fov = 40
	camera.far = 300
	add_child(camera)
	var sky := Sky.new()
	sky.sky_material = ciel
	milieu.background_mode = Environment.BG_SKY
	milieu.sky = sky
	milieu.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	milieu.fog_enabled = true
	milieu.fog_density = 0.0025
	var monde := WorldEnvironment.new()
	monde.environment = milieu
	add_child(monde)
	soleil = DirectionalLight3D.new()
	soleil.rotation_degrees = Vector3(-32, 150, 0)
	soleil.shadow_enabled = true
	soleil.directional_shadow_max_distance = 40
	add_child(soleil)
	contre_jour = DirectionalLight3D.new()
	contre_jour.rotation_degrees = Vector3(-20, -30, 0)
	contre_jour.light_energy = 0.35
	contre_jour.light_color = Color("a5bbd1")
	add_child(contre_jour)
	vallee()
	installer_david()
	pierre = F.sphere(self, 0.09, Vector3.ZERO, F.BLANC)
	pierre.visible = false

func vallee() -> void:
	F.boite(self, Vector3(240, 1, 120), Vector3(0, -0.5, -40), Color("b76e48"))
	F.sphere(self, 3.0, Vector3(4, -0.2, -3), Color("a8603f"), Vector3(4, 0.12, 1.6))
	# Collines en plans successifs, du plus proche au plus lointain.
	var plans := [[Color("46584a"), -16.0, 2.4], [Color("244752"), -26.0, 4.0], [Color("564651"), -40.0, 6.5], [Color("805152"), -58.0, 9.5], [Color("ae6150"), -78.0, 13.0], [Color("d68c61"), -104.0, 17.0]]
	for i in plans.size():
		for k in 7:
			var x := -90.0 + k * 30.0 + sin(i * 3.1 + k * 1.7) * 9.0
			var h: float = plans[i][2] * (0.65 + 0.35 * sin(k * 2.3 + i * 1.1))
			F.sphere(self, 1.0, Vector3(x, -1.0, plans[i][1]), plans[i][0], Vector3(22 + i * 4, h, 9))
	for i in 22:
		F.cypres(self, Vector3(-30 + i * 2.9 + sin(i * 4.0) * 1.2, 0, -9.0 - (i * 37 % 9)), 1.8 + (i * 13 % 10) * 0.16)
	# Village sur sa colline.
	for i in 16:
		var x := -4.0 + i * 1.3
		var y := 3.4 + 1.6 * sin(i * 0.2)
		F.boite(self, Vector3(1.6, 5.0, 2.0), Vector3(x, y, -34 - (i % 3)), F.BRUME)
		F.boite(self, Vector3(0.4, 0.6, 0.1), Vector3(x - 0.2, y + 1.4, -32.9 - (i % 3)), F.TERRE)
	F.olivier(self, Vector3(-7.4, 0, -1.6), 4.2)
	F.olivier(self, Vector3(7.6, 0, -2.2), 4.6)
	F.olivier(self, Vector3(-11, 0, -6), 3.6)
	F.olivier(self, Vector3(12, 0, -7), 3.8)
	for i in 40:
		F.sphere(self, 0.1 + (i % 4) * 0.04, Vector3(-9 + (i * 53 % 180) * 0.1, 0.02, -3.5 + (i * 29 % 60) * 0.1), F.TERRE if i % 2 else F.BRUME, Vector3(1.6, 0.4, 1))
	astre = F.sphere(self, 8.0, Vector3(-12, 21, -125), F.BLANC, Vector3.ONE, true)

func installer_david() -> void:
	david = preload("res://appuis.glb").instantiate() as Node3D
	add_child(david)
	david.scale = Vector3.ONE * 1.22
	david.rotation.y = 1.05
	pas = david.find_child("AnimationPlayer", true, false) as AnimationPlayer
	pas.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	for nom in pas.get_animation_list():
		if nom != "RESET":
			mouvement = nom
			break
	fronde = F.groupe(self, MAIN)
	F.barre(fronde, Vector3.ZERO, Vector3(0.55, 0, 0), 0.03, F.NUIT)
	F.sphere(fronde, 0.08, Vector3(0.55, 0, 0), F.ENCRE)

# Appelé à chaque entrée dans un chapitre.
func preparer() -> void:
	var c: Dictionary = jeu.ch()
	if plateau:
		plateau.free()
	plateau = F.groupe(self, Vector3.ZERO, "Plateau")
	decor = null
	for d in DECORS:
		if d.construire(String(c.scene), plateau):
			decor = d
			break
	if decor == null:
		F.personnage(plateau, Vector3(1.6, 0, 0), F.OLIVE, F.PEAU, F.BLANC)
	# Ambiance : couleur du ciel et part de nuit du chapitre.
	var teinte: Color = c.get("ciel", Color("b76258"))
	var nuit := float(c.get("nuit", 0.0))
	ciel.sky_top_color = teinte.darkened(0.15 + nuit * 0.5)
	ciel.sky_horizon_color = teinte.lerp(Color("ffdb91"), 0.75 - nuit * 0.5)
	ciel.ground_horizon_color = ciel.sky_horizon_color
	ciel.ground_bottom_color = Color("b76e48")
	milieu.fog_light_color = ciel.sky_horizon_color
	milieu.ambient_light_color = Color("c2d0e7").lerp(Color("3a4a78"), nuit)
	milieu.ambient_light_energy = 0.55 - nuit * 0.2
	soleil.light_color = Color("ffe4bd").lerp(Color("8fa3d8"), nuit)
	soleil.light_energy = 1.7 - nuit * 1.5
	astre.visible = nuit < 0.5
	david.position = Vector3(-5.6, 0, 0)
	marche = 1.0
	pas.play(mouvement)
	pas.seek(0, true)
	pierre.visible = false
	actualiser(0.0)

func etat() -> Dictionary:
	return {"temps": jeu.temps, "duree": jeu.duree, "action": jeu.phase == jeu.Phase.ACTION, "garde": jeu.garde(),
		"battement": fmod(jeu.duree, jeu.periode()) / jeu.periode(), "cible": plan(jeu.cible())}

func actualiser(delta: float) -> void:
	var action: bool = jeu.phase == jeu.Phase.ACTION
	# David entre en scène en marchant, puis marque le pas pendant l’épreuve.
	marche = maxf(0.0, marche - delta * 0.7)
	david.position.x = -3.7 - 1.9 * marche * marche
	if marche > 0 or action:
		pas.advance(delta)
	var cible := plateau.get_node_or_null("Cible") as Node3D
	if cible:
		cible.position = plan(jeu.cible())
	if decor != null:
		decor.animer(String(jeu.ch().scene), plateau, etat())
	var tir: bool = jeu.genre() == jeu.Genre.FRONDE
	fronde.visible = tir and jeu.phase != jeu.Phase.TRAJET and marche == 0
	fronde.rotation.z = jeu.temps * 10.0 if action else -1.15
	pierre.visible = jeu.phase == jeu.Phase.TRAJET
	if pierre.visible:
		var t := clampf(jeu.vol / jeu.DUREE_VOL, 0, 1)
		pierre.position = MAIN.lerp(plan(jeu.impact), t) + Vector3(0, sin(t * PI) * 1.0, 0)
	# La caméra respire lentement et se resserre pendant l’épreuve.
	var recul := 10.6 if action or jeu.phase == jeu.Phase.TRAJET else 11.4
	var visee := Vector3(0.15, 1.95, 0)
	var oeil := Vector3(-0.9 + 0.35 * sin(jeu.temps * 0.23), 2.7 + 0.1 * sin(jeu.temps * 0.31), recul)
	camera.position = camera.position.lerp(oeil, 1.0 if delta == 0.0 else minf(1.0, delta * 2.5))
	camera.look_at(visee)

# Position à l’écran (repère 1280 × 720) d’un point du plan de jeu.
func ecran(p: Vector2) -> Vector2:
	return camera.unproject_position(plan(p))
