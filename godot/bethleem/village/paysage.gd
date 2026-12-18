extends RefCounted

const Relief := preload("res://bethleem/village/relief.gd")
const SABLE := Color("e7bf8f")
const HERBE := Color("939f54")
const PIERRE := Color("bd9567")
const BOIS := Color("75523d")
const ROC := [Vector2(1,0), Vector2(0.82,0.65), Vector2(0.34,0.98), Vector2(0,1.05)]

var feuilles := Relief.new()
var m := Relief.new()
var hasard := RandomNumberGenerator.new()

func construire(village: Node3D) -> void:
	hasard.seed = 1734
	_sol(village)
	feuilles.matiere.albedo_texture = preload("res://bethleem/village/rameau.webp")
	feuilles.matiere.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	feuilles.matiere.alpha_scissor_threshold = 0.39
	feuilles.matiere.cull_mode = BaseMaterial3D.CULL_DISABLED
	hasard.seed = 1924
	for i in 4:
		var rot := Basis(Vector3.UP,PI*0.5*i)
		# La collision du bord suit le muret continu, tout autour du plateau.
		village._solide(rot*Vector3(0,0.65,32),abs(rot*Vector3(65,1.3,1)),false)
		m.placer(Vector3.ZERO,PI*0.5*i)
		for j in 32:
			m.bloc(Vector3(-31+j*2,0.61,32),Vector3(2,1.26+hasard.randf()*0.32,1),PIERRE.lightened(hasard.randf()*0.28))
			m.bloc(Vector3(-31+j*2,0.28,31.48),Vector3(2,0.6,0.16),PIERRE.darkened(hasard.randf()*0.14))
		for j in 14:
			var p := Vector3(-37+5.8*j,-1,41+hasard.randf()*5)
			var tons := [PIERRE,Color("d3a573"),Color("c69066")]
			m.tour(p,ROC,tons,7,Vector3(11,hasard.randf_range(3,10),9))
			m.tour(p+Vector3(0,0,15),ROC,[Color("af7e6a"),Color("cb9370")],6,Vector3(17,hasard.randf_range(10,21),14))
		m.livrer(village,"Collines",false)
	# Des oliviers à l'entrée de la place, puis des vergers et des cyprès.
	for p: Vector2 in [Vector2(6,6), Vector2(-6,6), Vector2(6,-6), Vector2(-6,-6),
			Vector2(-6,14),Vector2(7,17),Vector2(-20,-8),Vector2(20,-12),Vector2(-17,-21),
			Vector2(-9,-25),Vector2(21,8),Vector2(-20,17),Vector2(25,23),Vector2(1,24),
			Vector2(-24,22),Vector2(-25,-20),Vector2(27,-24),Vector2(7,-27),Vector2(22,-28)]:
		var tronc := Vector3(p.x,0,p.y)
		village._solide(tronc+Vector3.UP*1.1,Vector3(0.45,2.2,0.45))
		m.placer(tronc,hasard.randf()*TAU)
		_olivier()
	for i in 24:
		var direction := Basis(Vector3.UP,TAU*i/24)*Vector3.BACK
		var tronc := direction * 37.0 / maxf(absf(direction.x),absf(direction.z))
		m.placer(tronc,0)
		m.bloc(Vector3.UP*1.6,Vector3(0.36,3.2,0.36),BOIS)
		_cypres()
	m.livrer(village,"Oliviers")
	feuilles.livrer(village,"Rameaux")

func _olivier() -> void:
	var taille := hasard.randf_range(0.9,1.35)
	var fourche := Vector3(0.18,1.47,-0.04)*taille
	m.tour(Vector3.ZERO,[Vector2(0.43,-0.06),Vector2(0.28,0.31),Vector2(0.18,1.26)],[BOIS.darkened(0.28),BOIS],8,Vector3(1,taille,1))
	m.barre(Vector3.UP*0.4*taille,fourche,0.32,BOIS)
	for j in 6:
		var racine := Vector3.RIGHT.rotated(Vector3.UP,j*1.05)*hasard.randf_range(0.34,0.83)
		m.barre(Vector3.UP*0.21,racine-Vector3.UP*0.08,0.12,BOIS.darkened(0.2))
	for i in 5:
		var a := i*2.15
		var branche := fourche+Vector3(cos(a),hasard.randf_range(1.0,1.75),sin(a))*taille
		if i==4:
			branche = fourche+Vector3.UP*2.3*taille
		m.barre(fourche,branche,0.17,BOIS)
		# Chaque bouquet naît sur la branche, avant son extrémité.
		var pied := branche.lerp(fourche,0.19)
		for j in 9:
			var axe := Vector3.RIGHT.rotated(Vector3.UP,j*TAU/9.0)
			var pente := hasard.randf_range(0.55,0.95) if j%2 == 0 else hasard.randf_range(0.04,0.42)
			var pousse := (axe + Vector3.UP*pente).normalized()
			var ton := Color.WHITE.darkened(hasard.randf_range(0.0,0.18))
			_rameau(pied,axe,pousse*taille*2.15,taille*1.04,ton)

func _cypres() -> void:
	var hauteur := hasard.randf_range(5.5,8.0)
	# Les étages plus sombres se resserrent vers la flèche.
	for i in 4:
		var pied := Vector3.UP*(1.15 + i*hauteur*0.17)
		var largeur := 1.07 - i*0.16
		for j in 4:
			var axe := Vector3.RIGHT.rotated(Vector3.UP,j*PI/4 + i*0.47)
			_rameau(pied,axe,Vector3.UP*hauteur*0.53,largeur,Color("98b5ad"))

func _rameau(pied: Vector3, axe: Vector3, pousse: Vector3, largeur: float, ton: Color) -> void:
	# La tige sur rameau.webp se situe à mi-largeur et à 78 % de la hauteur.
	const UV := [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN]
	var x := Vector3.UP.cross(axe)*largeur
	var haut := pied + pousse*0.78
	var bas := pied - pousse*0.22
	var points := [haut-x,haut+x,bas+x,bas-x]
	feuilles.surface.set_color(ton)
	feuilles.surface.set_normal(m.repere.basis * (axe + Vector3.UP*0.65).normalized())
	for k in [0,1,2,0,2,3]:
		feuilles.surface.set_uv(UV[k])
		feuilles.surface.add_vertex(m.repere * points[k])

func _sol(village: Node3D) -> void:
	# La carte des tons dessine les axes de passage. La texture répétée ajoute le
	# grain du calcaire et les éclats de gravier sans multiplier les polygones.
	const COINS := [Vector3(-1,0,-1),Vector3.FORWARD,Vector3.ZERO,Vector3.LEFT]
	const TONS := [-69,-68,-1,-2]
	var terre := Relief.new()
	terre.matiere.albedo_texture = preload("res://bethleem/village/calcaire.webp")
	terre.matiere.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	terre.surface.set_normal(Vector3.UP)
	var herbes := Relief.new()
	herbes.matiere.cull_mode = BaseMaterial3D.CULL_DISABLED
	var tons: Array[Color] = []
	var bruit := FastNoiseLite.new()
	bruit.frequency = 0.28
	bruit.seed = 655
	for z in range(-33,34):
		for x in range(-33,34):
			var p := Vector3(x,0,z)
			var axe := minf(absf(x+1.35*sin(z*0.32)),absf(z+sin(x*0.49)))
			var rue := minf(axe,p.length()-3.6)
			var grain := bruit.get_noise_2d(x,z)
			var jardin := smoothstep(1.2,3.8,rue + grain * 2.8)
			var couleur := SABLE.lerp(HERBE,jardin*(0.66 if z > -11 else 1.0))
			var sillon := 0.09 if absf(axe-0.8)<0.36 and p.length()>4 else 0.0
			var ombre := 0.35 * (1.0-smoothstep(1.0,2.7,p.length()))
			tons.append(couleur.darkened(clampf(0.07 + grain*0.27 + sillon + ombre,-0.1,0.52)))
			if z > -33 and x > -33:
				for k in [0,1,2,0,2,3]:
					var v: Vector3 = p + COINS[k]
					terre.surface.set_color(tons[TONS[k]])
					terre.surface.set_uv(Vector2(v.x,v.z)*0.18)
					terre.surface.add_vertex(v)
			if hasard.randf()<0.17 and rue>1:
				var r := hasard.randf_range(0.04,0.17)
				m.tour(p,ROC,[PIERRE.lightened(hasard.randf_range(0.06,0.34))],4,Vector3(r,r*0.41,r*0.77))
			if jardin>0.29 and hasard.randf()<0.53:
				var haut := hasard.randf_range(0.12,0.38)
				var touffe := p+Vector3(hasard.randf(),0,hasard.randf())
				for k in 6:
					var direction := Vector3.RIGHT.rotated(Vector3.UP,k*2.39)
					var v := touffe + direction*hasard.randf()*0.32
					var brin := v+(direction*0.6 + Vector3.UP*hasard.randf_range(0.6,1.4))*haut
					var orge := Color("ceb369") if k%3==1 else Color("82944a")
					var bord := direction.cross(Vector3.UP)*0.043
					herbes.surface.set_normal(Vector3.UP)
					herbes.surface.set_color(orge.darkened(0.35))
					herbes.surface.add_vertex(v-bord)
					herbes.surface.add_vertex(v+bord)
					herbes.surface.set_color(orge)
					herbes.surface.add_vertex(brin)
	herbes.livrer(village,"Herbes",false)
	terre.livrer(village,"Chemins",false)
	m.livrer(village,"Terres",false)
