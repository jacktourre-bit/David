extends Node3D

const DUREE_JOUR := 900.0
var heure := 8.0
var soleil := DirectionalLight3D.new()
var ambiance := Environment.new()
var ciel := ProceduralSkyMaterial.new()

func _ready() -> void:
	var monde := WorldEnvironment.new()
	add_child(monde)
	monde.environment = ambiance
	ambiance.background_mode = Environment.BG_SKY
	ambiance.sky = Sky.new()
	ambiance.sky.sky_material = ciel
	ambiance.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ambiance.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	ambiance.fog_light_energy = 0.85
	ambiance.fog_density = 0.014
	ambiance.fog_sky_affect = 0.08
	ambiance.fog_depth_begin = 12.0
	ambiance.fog_depth_end = 95.0
	ambiance.fog_mode = Environment.FOG_MODE_DEPTH
	ciel.sky_curve = 0.28
	add_child(soleil)
	soleil.shadow_enabled = true
	soleil.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	soleil.directional_shadow_max_distance = 31.0
	soleil.shadow_normal_bias = 1.1
	soleil.shadow_bias = 0.065

func avancer(delta: float) -> void:
	heure = fposmod(heure + delta * 24.0 / DUREE_JOUR, 24.0)

func cadran() -> String:
	return "%02d:%02d" % [int(heure), int(60 * heure) % 60]

func eclairer(dedans: bool) -> void:
	var jour := smoothstep(5.0, 7.5, heure) * (1.0 - smoothstep(17.5, 20.0, heure))
	var midi := smoothstep(6.0, 9.0, heure) * (1.0 - smoothstep(16.0, 19.0, heure))
	soleil.visible = not dedans
	ambiance.fog_enabled = not dedans
	if dedans:
		ambiance.ambient_light_color = Color("b7cafa").lerp(Color("ffdbb0"), jour)
		ambiance.ambient_light_energy = lerpf(0.25, 0.45, jour)
		return
	var hauteur := clampf(sin((heure - 6) * PI / 13.0), 0.0, 1.0)
	soleil.rotation_degrees = Vector3(-16.0 - 43.0 * hauteur, 70.0 - 11.0 * (heure - 6), 0)
	soleil.light_color = Color("a6c1fd").lerp(Color("ffab6a").lerp(Color("fff1d2"), midi), jour)
	soleil.light_energy = lerpf(0.36, 0.63, jour)
	ambiance.ambient_light_color = Color("94adf7").lerp(Color("e5efff"), jour)
	ambiance.ambient_light_energy = lerpf(0.38, 0.47, jour)
	ciel.sky_top_color = Color("08122f").lerp(Color("3169ab"), jour)
	ciel.sky_horizon_color = Color("384377").lerp(Color("ffb77d").lerp(Color("ffefd1"), midi), jour)
	ciel.ground_horizon_color = ciel.sky_horizon_color
	ambiance.fog_light_color = ciel.sky_horizon_color
