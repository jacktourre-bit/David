extends Node3D

# Coupes horizontales ajustées aux mesures de David, en mètres.
const COUPES := [
	Vector4(0.61,-0.064,0.266,0.304),
	Vector4(0.76,-0.077,0.262,0.24),
	Vector4(0.94,-0.094,0.241,0.197),
	Vector4(1.09,-0.092,0.198,0.149),
	Vector4(1.18,-0.09,0.182,0.154),
	Vector4(1.34,-0.095,0.207,0.167),
	Vector4(1.47,-0.117,0.244,0.168),
	Vector4(1.522,-0.125,0.204,0.151),
	Vector4(1.565,-0.125,0.143,0.129),
	Vector4(1.59,-0.125,0.08,0.075),
	Vector4(1.593,-0.125,0.049,0.046)
]
const CARRE := [Vector2.ZERO,Vector2.UP,Vector2.RIGHT,Vector2.RIGHT,Vector2.UP,Vector2(1,-1)]
const OR := Color("d1a459")
const LIN := Color("cfb991")
const CUIR := Color("5e311d")
const BLEU := Color("233952")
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
	pli *= 1.0-smoothstep(1.34,1.56,y)
	# Le lin retombe en plis couchés au-dessus de la ceinture.
	pli += exp(-pow((y-1.159+0.013*cos(3*a))/0.03,2))*0.021
	var ondulation := (0.012*sin(a*5)+0.02*sin(a+1))*(1-smoothstep(0.6,0.99,y))
	ondulation -= smoothstep(1.48,1.59,y)*0.041*pow(maxf(0,cos(a)),8)
	var z := 0.026 + 0.022*smoothstep(0.98,1.15,y)
	return Vector3(p.y + (p.z + pli + marge)*sin(a), y+ondulation, z+(p.w + pli + marge)*cos(a))

func _bande(bas: float, haut: float, couleur: Color, marge := 0.0, rangs := 1) -> void:
	for j in rangs:
		for i in 96:
			for coin: Vector2 in CARRE:
				var a := TAU*(i+coin.x)/96
				var y := lerpf(bas,haut,(j-coin.y)/rangs)
				surface.set_color(couleur.darkened(0.055*(1+sin(a*17+y*3))))
				surface.set_uv(Vector2(a*2.7,y*14))
				surface.add_vertex(_point(y,a,marge))

func _losanges(y: float, rayon: Vector2, nombre: int, marge: float) -> void:
	for i in nombre:
		var a := i*TAU/nombre
		for coin: Vector2 in [Vector2(-1,0),Vector2(0,1),Vector2(1,0),Vector2(-1,0),Vector2(1,0),Vector2(0,-1)]:
			surface.set_color(OR)
			surface.add_vertex(_point(y+coin.y*rayon.y,a+coin.x*rayon.x,marge))

func _ready() -> void:
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Les bandes se rejoignent sur les mêmes anneaux pour éviter le crénelage.
	_bande(0.61,0.621,BLEU)
	_bande(0.621,0.629,OR)
	_bande(0.629,0.646,LIN)
	_bande(0.646,0.698,BLEU,0,3)
	_bande(0.698,0.708,OR)
	_bande(0.708,1.035,LIN,0,14)
	_bande(1.035,1.046,CUIR)
	_bande(1.046,1.053,OR)
	_bande(1.053,1.113,CUIR,0,3)
	_bande(1.113,1.12,OR)
	_bande(1.12,1.129,CUIR)
	_bande(1.129,1.526,LIN,0,22)
	_bande(1.526,1.532,BLEU)
	_bande(1.532,1.537,OR)
	_bande(1.537,1.567,BLEU,0,4)
	_bande(1.567,1.572,OR)
	_bande(1.572,1.59,BLEU,0,3)
	# La bordure rentre sous le cou.
	_bande(1.59,1.593,BLEU)
	_losanges(1.552,Vector2(0.066,0.009),36,0.003)
	_losanges(0.672,Vector2(0.043,0.015),48,0.007)
	# Baudrier en cuir piqué, de la hanche droite à l’épaule gauche.
	for face in 2:
		var bords := [-0.165,-0.132,-0.119,0.119,0.132,0.165]
		for k in 5:
			var couleur: Color = [CUIR,OR,Color("845032"),OR,CUIR][k]
			for i in 36:
				for coin: Vector2 in CARRE:
					var t := (i-coin.y)/36
					var a := lerpf(-1.55,1.17,t) + float(bords[k+int(coin.x)])
					if face: a = PI-a
					a -= 0.29*(1.0-smoothstep(0,0.2,t))
					surface.set_color(couleur)
					surface.add_vertex(_point(lerpf(0.94,1.545,t),a,0.021))
	_sacoche()
	for sens in [-1,1]:
		_manche(sens)
	# Anneau de bronze et ardillon.
	for y in [1.052,1.118]:
		_piece(Vector3(-0.09,y,0.195),Vector3(0.092,0.009,0.017),OR)
	for x in [-0.132,-0.048]:
		_piece(Vector3(x,1.085,0.195),Vector3(0.009,0.065,0.017),OR)
	_piece(Vector3(-0.108,1.085,0.204),Vector3(0.062,0.009,0.01),OR)
	_piece(Vector3(-0.381,0.948,-0.135),Vector3(0.015,0.068,0.032),CUIR)
	_piece(Vector3(-0.391,0.944,-0.135),Vector3(0.012,0.017,0.017),OR)

	surface.generate_normals()
	surface.index()
	var tissu := MeshInstance3D.new()
	tissu.mesh = surface.commit()
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = 0.92
	# Trame croisée très fine, atténuée à distance par les niveaux de détail.
	var trame := Image.create_empty(32,32,false,Image.FORMAT_RGB8)
	for x in 32:
		for y in 32:
			var fil := sin(TAU*x/4.0)+cos(TAU*y/4.0)+sin(TAU*(x+y)/8.0)
			trame.set_pixel(x,y,Color.WHITE.darkened(0.065+0.021*fil))
	trame.generate_mipmaps()
	mat.albedo_texture = ImageTexture.create_from_image(trame)
	tissu.material_override = mat
	add_child(tissu)

# Bourse de cuir bombée, rabattue sur le côté extérieur de la hanche.
func _sacoche() -> void:
	var coupes := [Vector3(0.837,0,0),Vector3(0.847,0.046,0.094),
		Vector3(0.877,0.064,0.117),Vector3(0.962,0.067,0.114),
		Vector3(1.018,0.053,0.105),Vector3(1.038,0.03,0.088),Vector3(1.043,0,0)]
	for j in coupes.size()-1:
		for i in 32:
			for coin: Vector2 in CARRE:
				var p: Vector3 = coupes[j-int(coin.y)]
				var a := TAU*(i+coin.x)/32
				var rabat := j >= 3
				var y := p.x-0.017*maxf(0,-sin(a))*(1.0 if p.x == coupes[3].x else 0.0)
				surface.set_color(Color("935532") if rabat else CUIR)
				surface.add_vertex(Vector3(-0.311+p.y*sin(a),y,-0.135+p.z*cos(a)))

func _piece(point: Vector3, taille: Vector3, couleur: Color) -> void:
	# Même surface que le lin pour garder un seul appel de dessin.
	for axe: Vector3 in [Vector3.UP,Vector3.RIGHT,Vector3.BACK]:
		var largeur := Vector3(axe.z,axe.x,axe.y)
		var hauteur := axe.cross(largeur)
		for sens in [-1,1]:
			for coin: Vector2 in CARRE:
				var p: Vector3 = axe*sens*0.5+largeur*(coin.x-0.5)*sens+hauteur*(-coin.y-0.5)
				surface.set_color(couleur)
				surface.add_vertex(point+p*taille)

# Courtes manches de lin, resserrées par deux rangs de galon.
func _manche(sens: int) -> void:
	var coupes := [
		Vector4(1.321,0.26,0.113,0.153),Vector4(1.335,0.26,0.106,0.151),
		Vector4(1.362,0.259,0.106,0.144),Vector4(1.372,0.258,0.106,0.142),
		Vector4(1.447,0.22,0.122,0.134),Vector4(1.502,0.198,0.117,0.121),
		Vector4(1.537,0.158,0.11,0.099),Vector4(1.565,0.107,0.08,0.07),
		Vector4(1.56,0.09,0,0)]
	for j in coupes.size()-1:
		var couleur: Color = [OR,BLEU,OR,LIN,LIN,LIN,LIN,LIN][j]
		for i in 32:
			for coin: Vector2 in CARRE:
				var p: Vector4 = coupes[j-int(coin.y)]
				var a := TAU*(i+coin.x)/32
				surface.set_color(couleur.darkened(0.045*(1+sin(a*9))))
				var pli := 0.008*sin(8*a+p.x*4)*(1-smoothstep(1.36,1.54,p.x))
				var pente := sens*0.026*sin(a)*(1-smoothstep(1.36,1.51,p.x))
				surface.set_uv(Vector2(a*1.6,p.x*14))
				surface.add_vertex(Vector3(-0.102+sens*p.y+(p.z+pli)*sin(a),p.x+pente,0.042+(p.w+pli)*cos(a)))
