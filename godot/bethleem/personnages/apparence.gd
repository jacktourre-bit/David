extends Node3D
## Une armature partagée et des pièces de costume interchangeables.
## Le personnage regarde vers -Z. Son parent s’occupe de la physique.

const MODELE := preload("res://bethleem/personnages/villageois.glb")
# Taille, accessoires, puis teint, tunique, bas, cheveux, châle et galon.
const TENUES := {
	"samuel": [1.84, ["Robe", "Tempes", "Barbe", "Coiffe"], "aa6749", "f7e3bb", "805337", "f5f0dc", "432552", "f2bd50"],
	"david": [1.70, ["Tunique", "Boucles", "Sacoche", "Fronde"], "ca8456", "f8dca6", "966239", "733523", "116477", "e6ad58"],
	"isai": [1.74, ["Robe", "Tempes", "Barbe", "Coiffe"], "b97850", "dcb480", "795539", "ece1c7", "913f2a", "ebcc89"],
	"eliab": [1.82, ["Tunique", "Boucles", "Barbe"], "ba7650", "914234", "6b4432", "372225", "e5b263", "ffe3a2"],
	"abinadab": [1.78, ["Tunique", "Tempes", "Coiffe"], "cc8956", "758043", "533a2a", "422221", "d79943", "ebdcac"],
	"potier": [1.73, ["Tunique", "Tempes", "Barbe"], "aa6342", "426371", "553935", "38211e", "c86530", "e9c691"],
	"voisine": [1.68, ["Robe", "Nattes", "Coiffe"], "ca855d", "527688", "455669", "402820", "eec992", "a6402c"],
	"enfant": [1.24, ["Tunique", "Boucles"], "d48b5f", "edaf48", "86513a", "422825", "99523a", "f6df9e"],
}

var _lecteur: AnimationPlayer
var _taille: float
var squelette: Skeleton3D
var en_visee := false


func configurer(id: String) -> void:
	var tenue: Array = TENUES[id]
	_taille = tenue[0]
	var corps := MODELE.instantiate() as Node3D
	add_child(corps)
	corps.rotation.y = PI
	corps.scale = Vector3(0.73, 1, 0.83) * (_taille / 2.74)
	corps.position.y = 0.06 * corps.scale.y
	# Les UV du modèle pointent vers le centre d’une des quinze
	# couleurs du costume. Un seul matériau par personnage.
	var teintes := [tenue[2], "281d22", tenue[3], tenue[4], "623f30", tenue[5], tenue[6],
		tenue[7], "e4aa50", "502d22", "99542e", Color(tenue[6]).lightened(0.13).to_html()]
	var palette := Image.create_empty(16, 1, false, Image.FORMAT_RGB8)
	teintes.append_array(["a75443", "53302a", "f4e6cd"])
	for i in teintes.size():
		palette.set_pixel(i, 0, Color(teintes[i]))
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://bethleem/personnages/toile.gdshader")
	mat.set_shader_parameter("teintes", ImageTexture.create_from_image(palette))
	mat.set_shader_parameter("tissage", _toile())
	squelette = corps.get_node("Villageois/Skeleton3D") as Skeleton3D
	for piece in squelette.get_children():
		if piece.name == &"Corps" or String(piece.name) in tenue[1]:
			piece.material_override = mat
		else:
			piece.free()
	_lecteur = corps.get_node("AnimationPlayer") as AnimationPlayer
	_lecteur.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	for nom in ["Repos", "Marche", "Course"]:
		_lecteur.get_animation(nom).loop_mode = Animation.LOOP_LINEAR
	_lecteur.play("Repos")
	_lecteur.seek(0.1 * (id.hash() % 30), true)


func animer(vitesse: float, delta: float) -> void:
	if _lecteur.current_animation != "Lancer":
		var nom := "Repos"
		var cadence := 1.0
		var allure := vitesse * 1.70 / _taille
		if allure > 2.4:
			nom = "Course"
			cadence = clampf(allure / 2.35, 1.2, 2.35)
		elif allure > 0.06:
			nom = "Marche"
			cadence = clampf(allure / 1.06, 0.60, 2.0)
		if _lecteur.current_animation != nom:
			_lecteur.play(nom, 0.14)
		_lecteur.speed_scale = cadence
	_lecteur.advance(delta)
	if en_visee:
		_lever_bras("UpperArm.R", "LowerArm.R", Vector3(0.65, 0.62, 0.18))
		_lever_bras("LowerArm.R", "Fist.R", Vector3(-0.02, 1, -0.15))


func tirer() -> void:
	_lecteur.speed_scale = 1.85
	_lecteur.play("Lancer", 0.05)

func _lever_bras(nom: String, suivant: String, direction: Vector3, poids := 1.0) -> void:
	var os := squelette.find_bone(nom)
	var enfant := squelette.find_bone(suivant)
	var parent := squelette.get_bone_global_pose(squelette.get_bone_parent(os))
	var repere := (squelette.global_basis * parent.basis).orthonormalized()
	var cible := repere.inverse() * global_basis * direction.normalized()
	var rotation_os := squelette.get_bone_pose_rotation(os)
	var axe := rotation_os * squelette.get_bone_pose_position(enfant).normalized()
	squelette.set_bone_pose_rotation(os, Quaternion.IDENTITY.slerp(Quaternion(axe, cible.normalized()), poids) * rotation_os)

func poing() -> Vector3:
	return squelette.to_global(squelette.get_bone_global_pose(squelette.find_bone("Fist.R")).origin)

# Un échantillon de lin partagé et filtré à distance pour éviter le moiré.
static var _lin: ImageTexture

static func _toile() -> ImageTexture:
	if not _lin:
		var image := Image.create_empty(128, 128, false, Image.FORMAT_R8)
		var hasard := RandomNumberGenerator.new()
		hasard.seed = 1924
		for i in 128:
			for j in 128:
				var fil := 0.16 * sin(i * PI / 2) + 0.13 * cos(j * PI / 2)
				image.set_pixel(i, j, Color(0.5 + fil + hasard.randf_range(-0.15, 0.15), 0, 0))
		image.generate_mipmaps()
		_lin = ImageTexture.create_from_image(image)
	return _lin
