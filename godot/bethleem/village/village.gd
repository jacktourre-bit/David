extends Node3D

const Plan := preload("res://bethleem/plan.gd")
const Relief := preload("res://bethleem/village/relief.gd")
const Paysage := preload("res://bethleem/village/paysage.gd")
const FENETRE := preload("res://bethleem/village/fenetre.glb")
const PORTE := preload("res://bethleem/village/porte.glb")
const MUR := preload("res://bethleem/village/mur.glb")
const BOIS := Color("75412d")
const CHENE := Color("995936")
const LIN := Color("ffe6ad")
const BLEU := Color("297a7d")
const BRIQUE := Color("bd5137")
const OCRE := Color("ec983b")
const SABLE := Color("e6c690")

var obstacles: Array[Rect2] = []
var portes := {}
var volumes := StaticBody3D.new()
var decor := Relief.new()
var calcaire := _matiere(true)
var vantaux := _matiere(true, true)
var fenetres := Relief.new()
var mouvements := {}

func _matiere(modele: bool, vantail := false) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://bethleem/village/patine.gdshader")
	mat.set_shader_parameter("matieres", preload("res://bethleem/village/matieres.png"))
	mat.set_shader_parameter("modele", modele)
	mat.set_shader_parameter("vantail", vantail)
	return mat

func _ready() -> void:
	decor.enduit = _matiere(false)
	decor.surface.set_material(decor.enduit)
	fenetres.matiere.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	volumes.name = "Collisions"
	add_child(volumes)
	_solide(Vector3(0,-0.5,0), Vector3(66,1,66), false)
	_puits()
	for id: String in Plan.PORTES:
		var n: Vector3 = Plan.NORMALES[id]
		var toile: Color = {"atelier":BRIQUE, "voisine":OCRE, "isai":BLEU}[id]
		_maison(Plan.PORTES[id], atan2(n.x,n.z), toile, id)
	for lieu: Vector3 in [Vector3(-22,0,-10),Vector3(14,0,-8),Vector3(-14,0,9),Vector3(13,0,10),
			Vector3(-23,0,0), Vector3(22,0,2), Vector3(-9,0,23), Vector3(9,0,24)]:
		var angle := 0.0
		if lieu.z>7 and lieu.z<20:
			angle = PI
		if absf(lieu.x)>20 and lieu.z>=0 or lieu.z>20:
			angle = PI*0.5 if lieu.x<0 else -PI*0.5
		_maison(lieu,angle,BRIQUE if lieu.x<0 else BLEU)
	fenetres.livrer(self,"Lumière des maisons",false)
	regler_heure(8.0)
	_bergerie()
	var paysage := Paysage.new()
	paysage.construire(self)
	decor = null

func regler_heure(heure: float) -> void:
	var soir := smoothstep(16.5,19.5,heure) * (1.0-smoothstep(21.0,22.0,heure))
	var matin := smoothstep(4.5,5.5,heure) * (1.0-smoothstep(5.5,7.0,heure))
	fenetres.matiere.albedo_color = Color("372934").lerp(Color("ffd382"),soir+matin)

func _solide(p: Vector3, taille: Vector3, obstacle := true) -> void:
	var forme := BoxShape3D.new()
	forme.size = taille
	var collision := CollisionShape3D.new()
	collision.shape = forme
	collision.position = p
	volumes.add_child(collision)
	if obstacle:
		var emprise := Vector2(taille.x,taille.z)
		obstacles.append(Rect2(Vector2(p.x,p.z)-emprise*0.5,emprise))

func ouvrir(id: String, ouvert: bool) -> void:
	if portes.has(id):
		if mouvements.has(id):
			mouvements[id].kill()
		var vantail: Node3D = portes[id]
		var mouvement := vantail.create_tween().set_trans(Tween.TRANS_SINE)
		mouvement.tween_property(vantail,"rotation:y",1.56 if ouvert else 0.0,0.22)
		mouvements[id] = mouvement

func _panneau(modele: PackedScene, x: float, z: float, largeur: float, hauteur: float) -> Node3D:
	var mur := modele.instantiate() as Node3D
	for panneau: MeshInstance3D in mur.find_children("*","MeshInstance3D",true,false):
		panneau.material_override = vantaux if panneau.name == &"wall_doorway_door" else calcaire
	var taille := Vector3(largeur/4,hauteur/4,0.44)
	mur.transform = decor.repere * Transform3D(Basis.from_scale(taille),Vector3(x,0,z))
	add_child(mur)
	return mur

func _maison(seuil: Vector3, angle: float, toile: Color, id := "") -> void:
	decor.placer(seuil,angle)
	fenetres.placer(seuil,angle)
	var h := 3.42 if id!="" else 3.1+0.38*cos(seuil.x)
	var p := 6.6
	var l := 8.2
	var centre := Vector3(0,h*0.5,-p*0.5)
	_solide(decor.repere*centre,abs(decor.repere.basis*Vector3(l,h,p)))
	# La chambre sombre laisse un jour derrière le linteau quand le battant pivote.
	decor.bloc(centre+Vector3(0,0,-0.5),Vector3(l-0.1,h-0.05,p-1.0),Color("392832"))
	var porte := _panneau(PORTE,0,-0.22,3.2,h)
	if id!="":
		portes[id] = porte.find_child("wall_doorway_door",true,false)
	for sens: int in [-1,1]:
		_panneau(FENETRE,2.85*sens,-0.22,2.5,h)
		fenetres.bloc(Vector3(sens*2.85,h*0.5,-0.52),Vector3(2.26,h*0.9,0.06),Color.WHITE)
		decor.bloc(Vector3(sens*4,h*0.5,-p*0.5-0.2),Vector3(0.2,h,p-0.4),SABLE)
		decor.bloc(Vector3(sens*4,0.3,-p*0.5-0.2),Vector3(0.23,0.6,p-0.4),Color("b17b50"))
		decor.bloc(Vector3(sens*2.85,1.08,-0.04),Vector3(1.42,0.13,0.34),CHENE)
		# Volets ajourés et chaînes de pierres angulaires.
		for i in 5:
			var x := sens * (2.85 + (i-2)*0.18)
			decor.bloc(Vector3(x, h*0.52,0.04),Vector3(0.044, h*0.35,0.06),BOIS)
		for j in 7:
			var largeur := 0.38 + 0.18*(j%2)
			decor.bloc(Vector3(sens*(4.12-largeur/2), (j+0.5)*h/7,0), Vector3(largeur,h/7-0.012,0.13), SABLE.darkened(0.04*(j%3)))
	_panneau(MUR,0,0.22-p,l-0.4,h)
	# Solives saillantes, terrasse d'argile, parapet et pièce haute.
	decor.bloc(Vector3(0,h,-p*0.5),Vector3(l+0.2,0.28,p+0.2),Color("d19b63"))
	for i in 12:
		decor.bloc(Vector3(-3.85+0.7*i,h-0.2,0),Vector3(0.17,0.16,0.55),BOIS)
	decor.bloc(Vector3(0,h+0.34,-0.15),Vector3(l,0.42,0.29),SABLE)
	if id=="isai" or seuil.x<0 or seuil.z>10:
		var cote := 1.45 if seuil.x<0 else -1.45
		decor.bloc(Vector3(cote,h+1.25,-3.84),Vector3(4.5,2.4,4.2),SABLE)
		decor.bloc(Vector3(cote,h+2.55,-3.84),Vector3(4.7,0.23,4.4),Color("ce945b"))
		for i in 6:
			decor.bloc(Vector3(cote-1.95+i*0.78,h+2.32,-1.7),Vector3(0.15,0.15,0.39),BOIS)
		for i in 3:
			decor.bloc(Vector3(cote-1.2+i*1.2,h+0.99,-1.71),Vector3(0.67,0.09,0.23),CHENE)
			decor.bloc(Vector3(cote-1.2+i*1.2,h+1.99,-1.71),Vector3(0.63,0.09,0.16),BOIS)
			fenetres.bloc(Vector3(cote-1.2+i*1.2,h+1.5,-1.72),Vector3(0.45,0.92,0.1),Color.WHITE)
	if id!="":
		_auvent(toile)
		# Sur le côté du seuil, une petite exposition du métier de la famille.
		for sens: int in [-1,1]:
			var coin := Vector3(sens*2.8,0.27,0.46)
			_solide(decor.repere*coin,abs(decor.repere.basis*Vector3(1.65,0.54,0.92)))
			decor.bloc(coin,Vector3(1.65,0.54,0.92),Color("bb824e"))
			decor.bloc(coin+Vector3(0,0.28,0),Vector3(1.7,0.05,0.96),toile)
			for j in 4:
				decor.bloc(coin+Vector3(0,(j-1.5)*0.132,0.465),Vector3(1.63,0.121,0.04),CHENE.lightened(j%2*0.06))
			for j in [-1,1]:
				decor.bloc(coin+Vector3(j*0.66,0,0.489),Vector3(0.083,0.52,0.048),BOIS)
			for i in 3:
				var base := coin+Vector3(-0.49+i*0.49,0.3,0)
				if id=="voisine":
					decor.tour(base,[Vector2(0.2,0),Vector2(0.22,0.08),Vector2(0.15,0.16),Vector2(0.01,0.17)],[OCRE,LIN,LIN])
				else:
					_jarre(base,0.88-0.18*i,BRIQUE if i!=1 else OCRE)
	else:
		decor.bloc(Vector3(0,2.38,0.09),Vector3(2.2,0.15,0.47),CHENE)
		decor.bloc(Vector3(2.85,1.22,0.1),Vector3(1,1.1,0.03),toile)
		decor.bloc(Vector3(2.85,0.8,0.13),Vector3(1,0.12,0.03),LIN)
	decor.livrer(self,"Terrasse")

func _auvent(toile: Color) -> void:
	# La toile descend du mur vers la place, cousue en lés de lin.
	_solide(decor.repere*Vector3(0,2.72,0.87),abs(decor.repere.basis*Vector3(7.5,0.53,1.82)),false)
	for i in 15:
		var x := (i-7)*0.49
		var couleur := LIN if i%4==1 else toile
		decor.bloc(Vector3(x,2.77,0.87),Vector3(0.49,0.055,1.85),couleur,Basis(Vector3.RIGHT,0.21))
		decor.bloc(Vector3(x,2.47,1.76),Vector3(0.49,0.22+0.04*(i%2),0.05),couleur)
		var galon := toile if couleur == LIN else LIN
		decor.bloc(Vector3(x,2.42,1.79),Vector3(0.49,0.025,0.015),galon)
		decor.bloc(Vector3(x,2.46,1.79),Vector3(0.49,0.015,0.015),galon)
		for j in 3:
			decor.bloc(Vector3(x+0.12*(j-1),2.35-0.02*(i%2),1.76),Vector3(0.025,0.11,0.025),galon)
	for x: float in [-3.48,3.48]:
		decor.barre(Vector3(x,1.68,0),Vector3(x,2.58,1.73),0.105,BOIS)
	decor.bloc(Vector3(0,2.49,1.55),Vector3(7.6,0.12,0.11),CHENE)

func _jarre(p: Vector3, taille: float, teinte: Color) -> void:
	for sens in [-1,1]:
		var a := p + Vector3(sens*0.09,0.53,0)*taille
		var b := p + Vector3(sens*0.29,0.52,0)*taille
		var c := p + Vector3(sens*0.21,0.34,0)*taille
		decor.barre(a,b,0.042*taille,teinte)
		decor.barre(b,c,0.042*taille,teinte)
	decor.tour(p,[Vector2(0.12,0),Vector2(0.25,0.32),Vector2(0.22,0.41),Vector2(0.1,0.49),
		Vector2(0.1,0.57),Vector2(0.12,0.59),Vector2(0.12,0.63),Vector2(0.01,0.62)],
		[teinte,LIN,teinte,teinte,teinte,LIN,BOIS],10,Vector3.ONE*taille)

func _puits() -> void:
	_solide(Vector3(0,0.47,0),Vector3(2.62,0.94,2.62))
	for rang in 3:
		for i in 14:
			var a := TAU*(i+0.5*rang)/14
			var axe := Basis(Vector3.UP,a)
			var pierre := SABLE.lightened(0.17) if rang==2 else SABLE.darkened(0.07*((i+rang)%4))
			decor.bloc(axe*Vector3(0,0.15+rang*0.3,1.1),Vector3(0.51,0.3,0.39+0.05*rang),pierre,axe)
	decor.tour(Vector3.ZERO,[Vector2(1,0.34),Vector2(0,0.34)],[Color("235469")],14)
	for s: float in [-1,1]:
		decor.bloc(Vector3(s*1.06,1.57,0),Vector3(0.19,1.74,0.19),BOIS)
		decor.bloc(Vector3(s*1.06,1.21,0),Vector3(0.24,0.14,0.24),CHENE)
		for i in 3:
			decor.bloc(Vector3(s*1.06,2.0+0.045*i,0), Vector3(0.22,0.032,0.22), SABLE)
		decor.barre(Vector3(s*1.06,1.58,0),Vector3(s*0.57,2.14,0),0.097,BOIS)
	decor.bloc(Vector3(0,2.14,0),Vector3(2.76,0.16,0.16),CHENE)
	# Treuil enroulé et corde tressée qui plonge vers le seau.
	for i in 10:
		var x := 0.037*(i-4.5)
		for j in 8:
			var a := TAU*j/8.0
			var b := TAU*(j+1)/8.0
			decor.barre(Vector3(x,2.14+0.14*sin(a),0.14*cos(a)),Vector3(x,2.14+0.14*sin(b),0.14*cos(b)),0.034,LIN.darkened((i%3)*0.09))
	decor.bloc(Vector3(1.35,1.96,0),Vector3(0.1,0.45,0.1),BOIS)
	decor.bloc(Vector3(1.48,1.79,0),Vector3(0.33,0.075,0.075),CHENE)
	decor.tour(Vector3(0,0.58,0),[Vector2(0.19,0),Vector2(0.2,0.035),Vector2(0.22,0.29),Vector2(0.23,0.32),Vector2(0,0.31)],[BOIS,CHENE,BOIS,Color("214359")],12)
	for sens in [-1,1]:
		decor.barre(Vector3(0,1.1,0),Vector3(0.22*sens,0.88,0),0.026,BOIS)
	decor.bloc(Vector3(0,1.57,0),Vector3(0.035,0.96,0.035),BOIS)
	_jarre(Vector3(0,0.91,1.06),0.85,BRIQUE)
	decor.livrer(self,"Puits")

func _bergerie() -> void:
	decor.placer(Vector3(-8,0,-17))
	_solide(decor.repere*Vector3(0,2.8,0),Vector3(5.3,0.21,8.8),false)
	for i in 3:
		var p := Vector3(-1,0.47,(i-1)*8)
		var taille := Vector3(10,0.94,0.44)
		if i==1:
			p.x = -6
			taille = Vector3(0.44,0.94,8)
		_solide(p+decor.repere.origin,taille)
		decor.bloc(p,taille,Color("c49c71"))
		for j in 10:
			var tuile := Vector3(taille.x/10,0.22,0.55) if i!=1 else Vector3(0.55,0.22,0.8)
			decor.bloc(p+Vector3(0,0.55,0)+Vector3((j-4.5)*taille.x/10,0,(j-4.5)*taille.z/10) * (Vector3.RIGHT if i!=1 else Vector3.BACK),tuile,SABLE.darkened(0.05*(j%3)))
	for s: float in [-1,1]:
		for z: float in [-3.75,3.75]:
			var poteau := Vector3(s*2.15,1.3,z)
			decor.bloc(poteau,Vector3(0.2,2.6,0.2),BOIS)
			_solide(poteau+decor.repere.origin,Vector3(0.2,2.6,0.2))
		decor.bloc(Vector3(s*2.15,2.6,0),Vector3(0.2,0.2,8.48),CHENE)
	for j in 20:
		decor.bloc(Vector3(0,2.8,-4.18+j*0.44),Vector3(5.3,0.21,0.44),OCRE.lerp(SABLE,(j%4)*0.16))
	# Roseaux liés sous les poutres du toit et contrefiches des poteaux.
	for i in 45:
		var x := -2.52 + i*0.115
		for sens in [-1,1]:
			var long := 0.38+0.12*cos(i*27)
			decor.bloc(Vector3(x,2.71,4.31*sens),Vector3(0.109,0.069,long),SABLE.darkened((i%5)*0.043),Basis(Vector3.RIGHT,sens*0.22))
	for s in [-1,1]:
		for z in [-3.75,3.75]:
			decor.barre(Vector3(s*2.15,1.87,z),Vector3(s*1.42,2.7,z),0.122,CHENE)
			for i in 3:
				decor.bloc(Vector3(s*2.15,2.24+i*0.041,z),Vector3(0.236,0.035,0.236),LIN)
	decor.livrer(self,"Bergerie")
