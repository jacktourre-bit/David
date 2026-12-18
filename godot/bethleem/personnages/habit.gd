extends Node3D

# Coupes horizontales ajustées aux mesures de David, en mètres.
const COUPES := [
	Vector4(0.61,-0.064,0.265,0.255),
	Vector4(0.76,-0.077,0.262,0.215),
	Vector4(0.94,-0.094,0.241,0.197),
	Vector4(1.09,-0.092,0.198,0.149),
	Vector4(1.18,-0.09,0.182,0.154),
	Vector4(1.34,-0.095,0.207,0.167),
	Vector4(1.47,-0.117,0.244,0.168),
	Vector4(1.522,-0.125,0.204,0.151),
	Vector4(1.565,-0.125,0.143,0.129)
]
const OR := Color("e6ad56")
const LIN := Color("c7ae84")
const CUIR := Color("5e311d")
const BLEU := Color("165464")
var surface := SurfaceTool.new()

func _profil(y: float) -> Vector4:
	for i in range(1,COUPES.size()):
		var haut: Vector4 = COUPES[i]
		var bas: Vector4 = COUPES[i-1]
		if y <= haut.x:
			return bas.lerp(haut, inverse_lerp(bas.x,haut.x,y))
	return COUPES.back()

func _point(y: float, a: float, marge: float) -> Vector3:
	var p := _profil(y)
	var pli := sin(17*a + y*3) * 0.008 + sin(9*a - y*6)*0.007
	pli *= 0.35 + smoothstep(0,0.35,absf(y-1.11))
	var ondulation := (0.012*sin(a*5)+0.02*sin(a+1))*(1-smoothstep(0.6,0.99,y))
	var z := 0.026 + 0.022*smoothstep(0.98,1.15,y)
	return Vector3(p.y + (p.z + pli + marge)*sin(a), y+ondulation, z+(p.w + pli + marge)*cos(a))

func _bande(bas: float, haut: float, couleur: Color, marge := 0.0, rangs := 1) -> void:
	for j in rangs:
		for i in 96:
			for coin: Vector2 in [Vector2.ZERO,Vector2.UP,Vector2.RIGHT,Vector2.RIGHT,Vector2.UP,Vector2(1,-1)]:
				var a := TAU*(i+coin.x)/96
				var y := lerpf(bas,haut,(j-coin.y)/rangs)
				surface.set_color(couleur.darkened(0.055*(1+sin(a*17+y*3))))
				surface.add_vertex(_point(y,a,marge))

func _ready() -> void:
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	_bande(0.61,1.565,LIN,0.0,42)
	for y in [0.628,0.707,1.035,1.128,1.545]:
		_bande(y,y+0.009,OR,0.009)
	_bande(0.649,0.695,BLEU,0.005)
	_bande(1.046,1.127,CUIR,0.01,5)
	_bande(1.51,1.545,BLEU,0.006,3)
	# Losanges tissés dans le galon inférieur.
	for i in 48:
		var a := i*TAU/48
		for coin: Vector2 in [Vector2(-1,0),Vector2(0,1),Vector2(1,0),Vector2(-1,0),Vector2(1,0),Vector2(0,-1)]:
			surface.set_color(OR)
			surface.add_vertex(_point(0.672 + coin.y*0.015,a + coin.x*0.043,0.007))
	# Baudrier en cuir piqué, de la hanche droite à l’épaule gauche.
	for face in 2:
		for i in 32:
			for coin: Vector2 in [Vector2.ZERO,Vector2.UP,Vector2.RIGHT,Vector2.RIGHT,Vector2.UP,Vector2(1,-1)]:
				var t := (i-coin.y)/32
				var a := lerpf(-1.32,1.17,t) + (coin.x-0.5)*0.30
				if face: a = PI-a
				surface.set_color(CUIR.lightened(0.09))
				surface.add_vertex(_point(lerpf(0.94,1.545,t),a,0.023))
	surface.generate_normals()
	var tissu := MeshInstance3D.new()
	tissu.mesh = surface.commit()
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = 0.92
	tissu.material_override = mat
	add_child(tissu)
	_piece(Vector3(-0.31,0.945,-0.081), Vector3(0.125,0.185,0.205),CUIR)
	_piece(Vector3(-0.32,0.993,-0.081), Vector3(0.13,0.092,0.21),Color("935532"))
	_piece(Vector3(-0.386,0.965,-0.081), Vector3(0.012,0.036,0.032),OR)
	_piece(Vector3(-0.09,1.085,0.215), Vector3(0.08,0.061,0.016),OR)

	for y in [0.908,0.982]:
		_piece(Vector3(-0.385,y,-0.081), Vector3(0.008,0.008,0.175),Color("c68a53"))
	for x in [-0.125,-0.055]:
		_piece(Vector3(x,1.085,0.225), Vector3(0.008,0.06,0.01),Color("f4d791"))

func _piece(point: Vector3, taille: Vector3, couleur: Color) -> void:
	var piece := MeshInstance3D.new()
	var forme := BoxMesh.new()
	forme.size = taille
	piece.mesh = forme
	var mat := StandardMaterial3D.new()
	mat.albedo_color = couleur
	piece.material_override = mat
	piece.position = point
	add_child(piece)
