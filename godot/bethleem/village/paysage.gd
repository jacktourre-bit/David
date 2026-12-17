extends RefCounted

const Relief := preload("res://bethleem/village/relief.gd")
const SABLE := Color("dcb078")
const HERBE := Color("97a252")
const PIERRE := Color("bd9567")
const FEUILLAGE := [Color("758442"), Color("465f3c"), Color("92a451"), Color("b1b458")]
const BOIS := Color("75523d")
const ROC := [Vector2(1,0), Vector2(0.82,0.65), Vector2(0.34,0.98), Vector2(0,1.05)]
const COUPE := [Vector2(0.44,-0.65),Vector2(0.96,-0.32),Vector2(1,0.2),Vector2(0.67,0.71),Vector2(0.03,0.95)]

var m := Relief.new()
var hasard := RandomNumberGenerator.new()

func construire(village: Node3D) -> void:
	hasard.seed = 1734
	_sol(village)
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
		m.tour(Vector3.UP*3.9,COUPE,[Color("365743"),Color("4e673c")],7,Vector3(1,hasard.randf_range(3.2,5.4),1))
	m.livrer(village,"Oliviers")

func _olivier() -> void:
	var taille := hasard.randf_range(0.9,1.35)
	var fourche := Vector3(0.18,1.47,-0.04)*taille
	m.barre(Vector3.DOWN*0.12,fourche,0.41,BOIS)
	for i in 5:
		var a := i*2.15
		var branche := fourche+Vector3(cos(a),hasard.randf_range(1.0,1.75),sin(a))*taille
		if i==4:
			branche = fourche+Vector3.UP*2.3*taille
		m.barre(fourche,branche,0.17,BOIS)
		var couleur: Color = FEUILLAGE[(i+hasard.randi_range(0,1))%3]
		m.tour(branche,COUPE,[couleur.darkened(0.23),couleur,couleur.lightened(0.09),couleur.lightened(0.19)],
			7,Vector3(1.45,1.07,1.15)*taille)

func _sol(village: Node3D) -> void:
	# La poussière est plus claire aux abords des portes, sur la place et
	# le long des sentiers. Un semis de galets souligne les bords du chemin.
	var tons: Array[Color] = []
	for z in range(-33,34):
		for x in range(-33,34):
			var p := Vector3(x,0,z)
			var axe := minf(absf(x+1.35*sin(z*0.32)),absf(z+sin(x*0.49)))
			var rue := minf(axe,p.length()-3.6)
			var jardin := smoothstep(1.5,4.2,rue+hasard.randf()*1.3)
			var couleur := SABLE.lerp(HERBE,jardin*(0.6 if z > -11 else 1.0))
			tons.append(couleur.darkened(hasard.randf()*0.08))
			if z > -33 and x > -33:
				m.parcelle(p - Vector3(1,0,1),[tons[-69],tons[-68],tons[-1],tons[-2]])
			if hasard.randf()<0.11 and rue>1:
				m.tour(p,ROC,[PIERRE.lightened(0.3)],5,Vector3(0.14,0.065,0.11))
			if jardin>0.38 and hasard.randf()<0.48:
				var haut := hasard.randf_range(0.13,0.41)
				for k in 3:
					var v := p+Vector3(hasard.randf(),0,hasard.randf())
					var brin := v+Vector3(0.11*k-0.1,haut,0.05)
					var orge := Color("dec767") if k==1 else Color("93913b")
					m.face(v-Vector3.RIGHT*0.09,brin,brin+Vector3.RIGHT*0.03,v+Vector3.RIGHT*0.09,orge)
					m.face(v+Vector3.BACK*0.09,brin,brin-Vector3.BACK*0.03,v-Vector3.BACK*0.09,orge)
	m.livrer(village,"Terres",false)
