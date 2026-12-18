extends Node3D
## Les gestes de métier se superposent au repos du GLB. Ils ne pilotent
## ni les jambes ni la navigation et ne s’appliquent jamais au joueur.

const Apparence := preload("res://bethleem/personnages/apparence.gd")

var corps: Apparence
var id: String
var temps := 0.0
var parole := 0.0
var travail := 0.0
var inclinaison := 0.0
var outil := MeshInstance3D.new()

func installer(modele: Apparence, identifiant: String) -> void:
	corps = modele
	id = identifiant
	temps = float(id.hash() % 600) / 100.0
	add_child(outil)
	outil.visible = false
	# Profils de révolution. Un seul petit maillage par artisan.
	match id:
		"isai", "eliab":
			_faconner([Vector2(0,0), Vector2(.022,0), Vector2(.018,1.35),
					Vector2(.034,1.42), Vector2(.026,1.47), Vector2(0,1.48)], Color("754729"))
		"voisine":
			_faconner([Vector2(0,-.038), Vector2(.119,-.027), Vector2(.15,0),
					Vector2(.127,.03), Vector2(.065,.046), Vector2(0,.05)], Color("da8d3c"))
		"potier", "enfant":
			_faconner([Vector2(0,-.16), Vector2(.07,-.16), Vector2(.07,-.138),
					Vector2(.119,-.06), Vector2(.114,.032), Vector2(.062,.092),
					Vector2(.06,.13), Vector2(.076,.137), Vector2(.076,.152),
					Vector2(.051,.152), Vector2(.051,.08), Vector2(0,.03)], Color("b45731"))
			if id == "enfant":
				outil.scale = Vector3.ONE * 0.69

func _faconner(profil: Array[Vector2], teinte: Color) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_smooth_group(-1)
	for i in profil.size() - 1:
		for j in 12:
			var a := Vector3.RIGHT.rotated(Vector3.UP, j * TAU / 12)
			var b := Vector3.RIGHT.rotated(Vector3.UP, (j+1) * TAU / 12)
			var bas := profil[i]
			var haut := profil[i+1]
			var p := a * bas.x + Vector3.UP * bas.y
			var q := b * bas.x + Vector3.UP * bas.y
			var r := b * haut.x + Vector3.UP * haut.y
			var s := a * haut.x + Vector3.UP * haut.y
			if bas.x > 0:
				surface.add_vertex(p)
				surface.add_vertex(r)
				surface.add_vertex(q)
			if haut.x > 0:
				surface.add_vertex(p)
				surface.add_vertex(s)
				surface.add_vertex(r)
	surface.generate_normals()
	outil.mesh = surface.commit()
	var mat := StandardMaterial3D.new()
	mat.albedo_color = teinte
	outil.material_override = mat

func actualiser(delta: float, activite: String, distance: float) -> void:
	temps += delta
	var discours := activite == "Parole" or activite == "Discussion"
	var occupe := activite == "Travail"
	parole = move_toward(parole, 1.0 if discours else 0.0, delta * 4.2)
	travail = move_toward(travail, 1.0 if occupe else 0.0, delta * 4.2)
	outil.visible = travail > 0.6 and outil.mesh != null
	if activite == "En chemin" or activite == "Sommeil":
		parole = 0
		travail = 0
		outil.visible = false
		return

	var regard := 0.0
	var tour := 0.0
	if travail > 0.0:
		match id:
			"isai", "eliab":
				# Le berger s’appuie sur sa houlette et balaie l’horizon.
				var poids := sin(temps * 1.5)
				_bras(".R", Vector3(.3,-.88,-.43), Vector3(.25,.62+.09*poids,-.74), travail)
				outil.global_position = corps.poing()
				outil.position.y = 0
				tour = .32 * sin(temps * .84)
			"voisine", "potier", "enfant":
				var geste := sin(temps * (3.4 if id == "enfant" else 2.0))
				var hauteur := .33 + .29 * geste
				for cote in [-1, 1]:
					_bras(".R" if cote > 0 else ".L", Vector3(.12*cote,-.88,-.5),
							Vector3(-.26*cote,hauteur,-.9), travail)
				var gauche := corps.squelette.find_bone("Fist.L")
				var paume := corps.squelette.to_global(corps.squelette.get_bone_global_pose(gauche).origin)
				outil.global_position = (paume + corps.poing()) * .5
				outil.position.y += .065 if id == "voisine" else .04
				outil.rotation.y = .7 * geste
				outil.rotation.z = .12 * cos(temps*2.0)
				regard = -.23 + .06*geste
			"abinadab":
				# Le semeur prend une poignée à gauche et l’écarte d’un geste ample.
				var semis := smoothstep(-.4,.85,sin(temps*2.6))
				_bras(".L", Vector3(-.2,-1,-.28), Vector3(.62,-.13,-.7), travail)
				_bras(".R", Vector3(.59*semis-.18,-.93,-.33),
						Vector3(1.43*semis-.83,-.2,-.68), travail)
				tour = .45 * semis - .2
				regard = -.18

	if parole > 0.0:
		# Une phrase ponctuée d’un geste, suivie d’une pause d’écoute.
		var accent := smoothstep(-.3,.82,sin(temps*2.1))
		var ouverture := sin(temps*4.2)
		_bras(".R", Vector3(.33,-.77,-.32-.54*accent),
				Vector3(-.25+.49*ouverture,.43+.49*accent,-.56), parole)
		regard = .082 * sin(temps*6.4) * accent
		tour = .09 * ouverture
	if distance < 3.3 and distance > .18:
		tour *= .12
		regard = (regard if discours else 0.0) + clampf(atan2(1.7 - corps._taille, distance), -.15, .35)
	inclinaison = lerpf(inclinaison, regard, minf(1, delta * 6))
	var tete := corps.squelette.find_bone("Neck")
	var parent := corps.squelette.get_bone_global_pose(corps.squelette.get_bone_parent(tete))
	var base := (corps.squelette.global_basis * parent.basis).orthonormalized()
	var rotation_locale := Quaternion(base.inverse() * global_basis.x, inclinaison)
	rotation_locale = Quaternion(base.inverse() * global_basis.y, tour) * rotation_locale
	corps.squelette.set_bone_pose_rotation(tete, rotation_locale * corps.squelette.get_bone_pose_rotation(tete))

func _bras(cote: String, bras: Vector3, avant_bras: Vector3, poids: float) -> void:
	corps._lever_bras("UpperArm"+cote, "LowerArm"+cote, bras, poids)
	corps._lever_bras("LowerArm"+cote, "Fist"+cote, avant_bras, poids)
