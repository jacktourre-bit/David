extends Node3D

const Plan := preload("res://bethleem/plan.gd")
const Decor := preload("res://bethleem/interieurs/decor.gd")
const Mobilier := preload("res://bethleem/interieurs/mobilier.glb")
const BOIS := Color("805033")
const LIN := Color("f5ddaf")
const ARGILE := Color("c86539")
const PAON := Color("397c79")
const OCRE := Color("e6c690")
const FER := Color("453329")

var obstacles: Array[Rect2] = []
var _portes: Dictionary = {}
var _ouvrants: Dictionary = {}
var _meubles: Dictionary = {}
var _fenetres: Array[OmniLight3D] = []
var _lampe := StandardMaterial3D.new()
var _jour := StandardMaterial3D.new()
var _matieres := preload("res://bethleem/interieurs/matieres.gd").new()
var _bois: Material
var _piece: StaticBody3D
var _decor: Decor


func _ready() -> void:
	var lot := Mobilier.instantiate()
	for meuble: MeshInstance3D in lot.get_children():
		_meubles[meuble.name] = meuble.mesh
		if not _bois:
			var mat := meuble.get_active_material(0) as StandardMaterial3D
			if mat and mat.albedo_texture:
				_bois = _matieres.bois(mat.albedo_texture)
	lot.free()
	_lampe.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_lampe.albedo_color = Color("ffe28a")
	_jour.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	for id: String in Plan.CENTRES:
		_piece = StaticBody3D.new()
		_piece.position = Plan.CENTRES[id]
		_piece.name = id
		add_child(_piece)
		_decor = Decor.new()
		var couleur := PAON if id == "isai" else (ARGILE if id == "atelier" else Color("97384a"))
		_bati(id, couleur)
		_decor.toile = true
		_tapis(couleur)
		_lit(-2.5, couleur)
		if id != "atelier":
			_lit(2.5, couleur)
		if id == "isai":
			_lit(4, couleur)
		_decor.toile = false
		_repas()
		_etagere(id, couleur)
		match id:
			"atelier": _potier()
			"voisine": _four()
			"isai": _berger()
		_decor.poser(_piece, _matieres.matiere)
	_decor = null
	regler_heure(8)


func regler_heure(heure: float) -> void:
	var soleil := smoothstep(-.1, .5, sin((heure - 6) * TAU / 24))
	_jour.albedo_color = Color("49547b").lerp(Color("fff3c6"), soleil)
	for fenetre in _fenetres:
		fenetre.light_energy = lerpf(.32, 1.85, soleil)


func ouvrir(id: String, ouvert: bool) -> void:
	if _ouvrants.has(id):
		_ouvrants[id].kill()
	var mouvement := create_tween().set_trans(Tween.TRANS_SINE)
	mouvement.tween_property(_portes[id], "rotation:y", -1.45 if ouvert else 0.0, .22)
	_ouvrants[id] = mouvement


func _collision(p: Vector3, taille: Vector3, pour_navigation := true) -> void:
	var boite := BoxShape3D.new()
	boite.size = taille
	var volume := CollisionShape3D.new()
	volume.position = p
	volume.shape = boite
	_piece.add_child(volume)
	if pour_navigation:
		var coin := _piece.position + p - taille * .5
		obstacles.append(Rect2(coin.x, coin.z, taille.x, taille.z))


func _meuble(nom: String, p: Vector3, echelle: Vector3, angle := 0.0) -> void:
	var meuble := MeshInstance3D.new()
	meuble.mesh = _meubles[nom]
	meuble.material_override = _bois
	meuble.position = p
	meuble.rotation.y = angle
	meuble.scale = echelle
	_piece.add_child(meuble)


func _lueur(p: Vector3, taille: Vector3, couleur: Color, rayon: float, energie: float, jour := false) -> void:
	var source := MeshInstance3D.new()
	var forme := BoxMesh.new()
	forme.size = taille
	source.mesh = forme
	source.position = p
	source.material_override = _jour if jour else _lampe
	_piece.add_child(source)
	var halo := OmniLight3D.new()
	halo.position = p + (Vector3(.0, .0, .85) if jour else Vector3.UP*.38)
	halo.light_color = couleur
	halo.omni_range = rayon
	halo.light_energy = energie
	halo.omni_attenuation = .63
	_piece.add_child(halo)
	if jour:
		_fenetres.append(halo)


func _bati(id: String, couleur: Color) -> void:
	_collision(Vector3(0,-.1,0), Vector3(10,.2,10), false)
	_decor.bloc(Vector3(0,-.12,0), Vector3(10,.21,10), BOIS)
	# Dallage à joints décalés. Seules les faces supérieures sont visibles.
	for j in 16:
		var x := -5.0
		for i in 11:
			var fin := minf(5, i - 4.0 - 0.5 * (j%2))
			if fin > x:
				var p := Vector3(x+.006,0,j*.625-4.994)
				var u := Vector3.RIGHT * (fin-x-.012)
				var v := Vector3.BACK * .613
				var pierre := Color("d2a571").darkened((i*3+j*5)%7 * .019)
				_decor.face(p,p+u,p+u+v,p+v,pierre)
			x = fin
	for i in 4:
		var base := Basis(Vector3.UP, PI/2 * i)
		var paroi := Vector3(10.5,3.8,.25)
		_collision(base * Vector3(0,1.9,-5.125), (base * paroi).abs(), false)
		_decor.repere = Transform3D(base, Vector3.ZERO)
		if i == 2:
			for s: float in [-1.0,1.0]:
				_decor.bloc(Vector3(2.92*s,1.9,-5.125), Vector3(4.17,3.8,.25), OCRE)
				_decor.bloc(Vector3(3*s,.33,-4.985), Vector3(4.14,.66,.05), couleur)
				_decor.bloc(Vector3(.93*s,1.18,-4.94), Vector3(.2,2.36,.26), LIN)
			_decor.bloc(Vector3(0,3.075,-5.125), Vector3(1.7,1.45,.25), OCRE)
			_decor.bloc(Vector3(0,2.47,-4.92), Vector3(2.32,.24,.31), BOIS)
			_decor.bloc(Vector3(0,1.2,-6.9), Vector3(6,3,.1), LIN)
		else:
			_decor.bloc(Vector3(0,1.9,-5.125), paroi, Color("b5946b"))
			_decor.bloc(Vector3(0,.33,-4.985), Vector3(10,.66,.05), couleur)
			_decor.bloc(Vector3(0,.73,-4.965), Vector3(10,.06,.05), couleur)
		_parement(i == 2, couleur)
		for x: float in [-4.85, 4.85]:
			_decor.bloc(Vector3(x,1.85,-4.85), Vector3(.26,3.7,.26), BOIS)
		_decor.bloc(Vector3(0,3.36,-4.88), Vector3(10,.2,.29), BOIS)
	_decor.repere = Transform3D.IDENTITY
	_fenetre(couleur)
	_porte(id, couleur)
	for s: float in [-1.0,1.0]:
		_decor.bloc(Vector3(2*s,1.54,4.78), Vector3(.48,.1,.48), BOIS)
		_decor.tourner(Vector3(2*s,1.59,4.76), .14, [.12,.2,.09], [ARGILE])
		_lueur(Vector3(2*s,1.8,4.76), Vector3(.065,.15,.065), Color("ffbe6c"), 6.4, 1.6)


func _parement(porte: bool, couleur: Color) -> void:
	# La face des moellons est légèrement en retrait sous les poutres.
	for rang in 8:
		var x := -5.0
		for i in 14:
			var fin := minf(5.0,x+.70+.09*((i+rang*3)%6))
			var y := .78 + rang*.31
			if not porte or y>2.58 or fin<-.98 or x>.98:
				var p := Vector3(x+.009,y,-4.986)
				var u := Vector3.RIGHT*(fin-x-.018)
				var v := Vector3.UP*.296
				var pierre := Color("f7dfb3").darkened((i*3+rang*5)%7*.017)
				_decor.face(p,p+v,p+v+u,p+u,pierre)
				_decor.face(p+v,p+v+Vector3.FORWARD*.013,p+v+u+Vector3.FORWARD*.013,p+v+u,pierre.darkened(.12))
			x = fin
			if x >= 5:
				break
	for s: float in [-1,1]:
		for i in 8:
			var p := Vector3((1.24+.46*i)*s,.42,-4.952)
			_decor.face(p+Vector3.LEFT*.15,p+Vector3.UP*.11,p+Vector3.RIGHT*.15,p+Vector3.DOWN*.11,OCRE)
			p.z += .004
			_decor.face(p+Vector3.LEFT*.09,p+Vector3.UP*.058,p+Vector3.RIGHT*.09,p+Vector3.DOWN*.058,couleur)
		_decor.bloc(Vector3(2.9*s,.16,-4.95),Vector3(3.81,.035,.035),OCRE)


func _fenetre(couleur: Color) -> void:
	_lueur(Vector3(0,1.94,-4.97), Vector3(2.32,1.46,.04), Color("bce0ff"), 9, 1, true)
	# Deux panneaux de lin plissés et retenus par un lien doré.
	_decor.toile = true
	_decor.bloc(Vector3(0,2.88,-4.7),Vector3(3.84,.06,.06),BOIS)
	for x in [-1,1]:
		for i in 8:
			var q := Vector3(x*(1.16+i*.081),1.95,-4.71+0.045*(i%2))
			_decor.bloc(q,Vector3(.09,1.79+.045*(i%3),.074),couleur.lightened(.16*(i%2)))
			for y: float in [-.77,-.7,.76]:
				_decor.bloc(q+Vector3(0,y,.041),Vector3(.089,.035,.01),LIN)
		_decor.bloc(Vector3(1.43*x,1.83,-4.625),Vector3(.67,.065,.09),OCRE)
	_decor.toile = false
	for x in [-1,1]:
		_decor.bloc(Vector3(1.21*x,1.94,-4.89), Vector3(.1,1.55,.18), BOIS)
		_decor.bloc(Vector3(0,1.94+.79*x,-4.89), Vector3(2.78,.13,.3), BOIS)
	for i in range(-4,5):
		_decor.bloc(Vector3(i*.25,1.94,-4.91), Vector3(.045,1.46,.065), BOIS)
	_decor.bloc(Vector3(0,1.94,-4.9), Vector3(2.38,.05,.06), BOIS)


func _porte(id: String, couleur: Color) -> void:
	var pivot := Node3D.new()
	pivot.position = Vector3(-.825,0,4.94)
	_piece.add_child(pivot)
	_portes[id] = pivot
	var porte := Decor.new()
	for i in 7:
		var planche := couleur if id == "voisine" else BOIS
		porte.bloc(Vector3(.118+i*.236,1.175,0), Vector3(.232,2.35,.1), planche.lightened(i%3*.045))
	for y: float in [.41,1.89]:
		porte.bloc(Vector3(.65,y,-.075), Vector3(1.31,.1,.06), FER)
		for i in 4:
			porte.bloc(Vector3(.11+i*.35,y,-.12), Vector3(.043,.043,.04), OCRE)
	porte.bloc(Vector3(1.42,1.12,-.1), Vector3(.18,.28,.13), FER)
	porte.bloc(Vector3(1.42,1.12,-.18), Vector3(.12,.12,.08), OCRE)
	porte.poser(pivot, _matieres.matiere)


func _tapis(couleur: Color) -> void:
	# Laine rayée et motifs en losanges, sans texture additionnelle.
	_decor.bloc(Vector3(0,.01,0), Vector3(3.35,.02,6.7), couleur)
	for s: float in [-1,1]:
		for i in 3:
			var fil := LIN if i == 1 else OCRE
			_decor.bloc(Vector3(s*(1.34+.1*i),.024,0), Vector3(.045,.009,5.75), fil)
			_decor.bloc(Vector3(0,.024,s*(2.94+.14*i)), Vector3(3.35,.009,.074), fil)
		for i in 26:
			_decor.bloc(Vector3(1.57-.126*i,.012,s*3.415), Vector3(.05,.01,.17), LIN)
		for i in 11:
			_decor.bloc(Vector3(1.125*s,.025,i*.53-2.65), Vector3(.167,.005,.167), LIN, PI/4)
	for i in 24:
		for s: float in [-1,1]:
			var p := Vector3(s*.911,.025,i*.237-2.73)
			_decor.bloc(p,Vector3(.093,.005,.093),OCRE,PI/4)
			_decor.bloc(p+Vector3(s*.22,.004,0),Vector3(.055,.007,.055),couleur.darkened(.5),PI/4)
	for z in [-2,0,2]:
		_decor.bloc(Vector3(0,.025,z), Vector3(1.22,.005,1.22), LIN, PI/4)
		_decor.bloc(Vector3(0,.029,z), Vector3(1.04,.005,1.04), couleur.darkened(.24), PI/4)
		_decor.bloc(Vector3(0,.033,z), Vector3(.73,.005,.73), ARGILE, PI/4)
		_decor.bloc(Vector3(0,.037,z), Vector3(.48,.005,.48), OCRE, PI/4)
		_decor.bloc(Vector3(0,.041,z), Vector3(.33,.005,.33), couleur, PI/4)


func _lit(x: float, couleur: Color) -> void:
	_meuble("Lit", Vector3(x,0,-3.68), Vector3(.73,.53,.7))
	_collision(Vector3(x,.23,-3.68), Vector3(1.1,.46,2.1))
	_decor.bloc(Vector3(x,.428,-3.28), Vector3(1.075,.082,1.09), couleur)
	for i in 3:
		_decor.bloc(Vector3(x,.47,-2.87-.065*i), Vector3(1.078,.008,.025), LIN)


func _pain(p: Vector3) -> void:
	_decor.tourner(p,.135,[.16,.205,.168,.085],[Color("a05825"),Color("dc903d"),OCRE])
	for i in [-1,0,1]:
		_decor.bloc(p+Vector3(i*.07,.125,0),Vector3(.019,.016,.143),Color("92502e"),.35)


func _repas() -> void:
	_meuble("Table", Vector3(-2.87,0,0), Vector3(.73,.77,.625))
	_collision(Vector3(-2.87,.385,0), Vector3(1.46,.77,2.5))
	for i in [-1,0,1]:
		_meuble("Tabouret", Vector3(-4.05,0,i*.865), Vector3.ONE*.88)
		_meuble("Assiette", Vector3(-2.53,.77,i*.85), Vector3.ONE*.51)
		_pain(Vector3(-2.53,.805,i*.85))
		_decor.tourner(Vector3(-3.23,.77,i*.85), .14, [.077,.095,.105], [PAON, LIN, FER])
	_collision(Vector3(-4.05,.22,0), Vector3(.665,.44,2.4))
	_decor.jarre(Vector3(-3.08,.77,.42),.59,ARGILE)
	_decor.tourner(Vector3(-3.03,.77,-.44),.17,[.14,.24,.25],[ARGILE,LIN,BOIS])
	for i in 7:
		var cote := Vector3.RIGHT.rotated(Vector3.UP,TAU*i/7)
		_decor.tourner(Vector3(-3.03,.9,-.44)+cote*.13,.11,[.04,.075,.046],[Color("91803c")],7)
	_lueur(Vector3(-2.96,2.12,0), Vector3(.115,.19,.115), Color("ffcb83"), 6.4, 1.53)
	_decor.bloc(Vector3(-2.96,2.92,0),Vector3(.025,1.32,.025),BOIS)
	_decor.tourner(Vector3(-2.96,1.91,0), .13, [.105,.27,.25], [FER,BOIS])
	_decor.tourner(Vector3(-2.96,2.2,0), .12, [.25,.17,.073], [BOIS,FER])
	for i in 5:
		var t := TAU*i/5
		_decor.bloc(Vector3(-2.96+.212*cos(t),2.12,.212*sin(t)),Vector3(.018,.19,.018),FER)


func _etagere(id: String, couleur: Color) -> void:
	# Les jarres du logis et les séries du potier sèchent contre le mur d'entrée.
	var nb := 3 if id == "atelier" else 2
	for s: float in [-1,1]:
		_decor.bloc(Vector3(3.55+s,1.17,4.52),Vector3(.1,2.34,.66),BOIS)
	for j in nb+1:
		_decor.bloc(Vector3(3.55,.18+j*.72,4.52),Vector3(2,.08,.66),BOIS)
		if j < nb:
			for i in 4:
				var glacure := couleur if (j+i)%2 == 1 else ARGILE
				_decor.jarre(Vector3(2.84+.47*i,.22+j*.72,4.52), .56-.055*((i+j)%3), glacure)
	_collision(Vector3(3.55,1.18,4.52),Vector3(2.1,2.36,.66))
	_meuble("Coffre", Vector3(-3.3,0,4.32), Vector3(1.7,.96,.96), PI)
	_collision(Vector3(-3.3,.35,4.32),Vector3(1.62,.7,.84))
	for i in 2:
		_decor.jarre(Vector3(-4.25+.68*i,0,3.35),1.01-.18*i, ARGILE)
	_collision(Vector3(-3.93,.44,3.35),Vector3(1.37,.88,.68))


func _potier() -> void:
	var p := Vector3(2.58,0,0)
	_decor.tourner(p,.7,[.53,.55,.44,.19,.18,.17,.23], [BOIS, FER, BOIS])
	_decor.tourner(p+Vector3.UP*.7,.12,[.63,.65,.64],[BOIS,OCRE])
	_decor.jarre(p+Vector3.UP*.82,.64,ARGILE)
	_collision(p+Vector3.UP*.65, Vector3(1.24,1.3,1.24))
	_meuble("Tabouret",Vector3(2.6,0,-1),Vector3.ONE*.85)
	_collision(Vector3(2.6,.2,-1),Vector3(.64,.4,.64))
	for i in 3:
		_decor.jarre(Vector3(4.35,0,1.43-i*1.13),1.22-.21*i, PAON if i == 0 else ARGILE)
	_collision(Vector3(4.35,.58,.3),Vector3(.92,1.16,3.22))
	_meuble("Table",Vector3(3.33,0,-4),Vector3(.66,.83,.62),PI/2)
	_collision(Vector3(3.33,.41,-4),Vector3(2.48,.83,1.32))
	for i in 4:
		_decor.jarre(Vector3(2.43+i*.59,.83,-4), .73-.075*i, ARGILE)
	_lueur(Vector3(4.61,1.72,.31),Vector3(.11,.18,.11),Color("ffcc92"),6.2,1.7)
	_decor.bloc(Vector3(4.78,1.56,.31),Vector3(.55,.14,.4),BOIS)


func _four() -> void:
	# Four de terre bombé, bouche en briques et pains au sortir du feu.
	var p := Vector3(3.72,0,.25)
	_decor.tourner(p,2.1,[1.15,1.16,1.13,1.16,1.12,1.04,.92,.72,.44,.25],
			[BOIS,ARGILE,ARGILE,OCRE,ARGILE,ARGILE,ARGILE,ARGILE,ARGILE,FER],16)
	_decor.bloc(p+Vector3(-1.1,.89,0),Vector3(.23,.82,1.28),FER)
	for i in 9:
		var a := PI*i/8
		_decor.bloc(p+Vector3(-1.07,1+.63*sin(a),.71*cos(a)),Vector3(.32,.23,.27),OCRE)
	for i in [-1,0,1]:
		_lueur(p+Vector3(-1.24,.63,.24*i),Vector3(.09,.24-.1*abs(i),.18),Color("ff9744"),4.6,.76)
	_decor.bloc(p+Vector3(-1.05,.45,0),Vector3(.83,.17,1.74),BOIS)
	_collision(p+Vector3(-.14,1.05,0),Vector3(2.6,2.1,2.35))
	for i in 2:
		_meuble("Caisse",Vector3(3.73+.72*i,0,-4.23),Vector3(.67,.67,.67))
	_collision(Vector3(4.09,.34,-4.23),Vector3(1.39,.67,.67))


func _berger() -> void:
	_meuble("Table", Vector3(3.48,0,.19), Vector3(.69,.78,.62))
	_collision(Vector3(3.48,.39,.19),Vector3(1.38,.78,2.48))
	for i in 3:
		_decor.bloc(Vector3(3.42,.84+.12*i,.79),Vector3(.75,.11,.73),LIN if i != 1 else PAON, i*.09)
	# Lyre à sept cordes dressée sur la table.
	_decor.bloc(Vector3(3.45,.95,-.47),Vector3(.28,.34,.72),BOIS)
	for s in [-1,1]:
		_decor.bloc(Vector3(3.45,1.37,-.47+.335*s),Vector3(.11,.81,.09),BOIS)
	_decor.bloc(Vector3(3.45,1.72,-.47),Vector3(.1,.085,.89),OCRE)
	for i in 7:
		_decor.bloc(Vector3(3.45,1.41,-.26-.071*i),Vector3(.014,.63,.014),LIN)
	_lueur(Vector3(3.05,.985,.08),Vector3(.077,.16,.077),Color("ffcf89"),5.9,1.21)
	_decor.tourner(Vector3(3.05,.78,.08),.14,[.1,.15,.074],[ARGILE])
