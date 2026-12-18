extends RefCounted

# Un grain commun aux étoffes, au bois et au calcaire, généré une seule
# fois pour les trois pièces. Les UV suivent la face et le sens des fibres.
var grain := ImageTexture.new()
var matiere := ShaderMaterial.new()

func _init() -> void:
	var bruit := FastNoiseLite.new()
	bruit.frequency = 0.045
	bruit.fractal_octaves = 5
	bruit.fractal_gain = 0.68
	bruit.seed = 713
	var image := bruit.get_seamless_image(256, 256, false, false, 0.15)
	image.generate_mipmaps()
	grain.set_image(image)
	matiere.shader = preload("res://bethleem/interieurs/patine.gdshader")
	matiere.set_shader_parameter("grain", grain)

func bois(palette: Texture2D) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://bethleem/interieurs/bois.gdshader")
	mat.set_shader_parameter("palette", palette)
	mat.set_shader_parameter("grain", grain)
	return mat
