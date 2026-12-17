extends Control

# Interface 2D posée au-dessus du monde 3D, dans le repère 1280 × 720.

var jeu: Node

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

const ENCRE := Color("142432")
const NUIT := Color("0d1925")
const PETROLE := Color("244752")
const BLANC := Color("fff3d4")
const OR := Color("ffd176")
const OCRE := Color("ba613c")
const TERRE := Color("773b34")
const OLIVE := Color("344e44")
const BRUME := Color("e6ad76")
const TURQUOISE := Color("80ebcb")

func ligne(x: float, y: float, u: float, v: float, c: Color, l := 2.0) -> void:
	draw_line(Vector2(x,y), Vector2(u,v), c, l, true)

func disque(x: float, y: float, r: float, c: Color) -> void:
	draw_circle(Vector2(x,y), r, c, true, -1.0, true)

func panneau(x: float, y: float, w: float, h: float, c: Color) -> void:
	draw_rect(Rect2(x,y,w,h),c)

func forme(p: Array, c: Color) -> void:
	var points := PackedVector2Array()
	for i in range(0,p.size(),2):
		points.append(Vector2(p[i],p[i+1]))
	draw_colored_polygon(points,c)

func texte(s: String, x: int, y: int, taille: int, couleur := BLANC, largeur := -1) -> void:
	var alignement := HORIZONTAL_ALIGNMENT_CENTER if largeur > 0 else HORIZONTAL_ALIGNMENT_LEFT
	draw_string(ThemeDB.fallback_font,Vector2(x,y),s,alignement,largeur,taille,couleur)

func texte_ajuste(s: String, x: int, y: int, taille: int, couleur: Color, largeur: float, centre := false) -> void:
	var police := ThemeDB.fallback_font
	while taille > 14 and police.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,taille).x > largeur:
		taille -= 1
	draw_string(police,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_CENTER if centre else HORIZONTAL_ALIGNMENT_LEFT,largeur if centre else -1.0,taille,couleur)

func hud() -> void:
	var c: Dictionary = jeu.ch()
	var acte := int(c.acte)
	panneau(0,0,1280,96,ENCRE)
	forme([55,24,71,48,55,72,39,48],OR)
	forme([55,37,62,48,55,59,48,48],ENCRE)
	texte("DAVID",91,45,28,BLANC)
	texte("L’ É L U",92,70,17,OR)
	# Une pastille par jeu.chapitre de l’acte en cours.
	var rang := 0
	var total := 0
	for i in jeu.CHAPITRES.size():
		if int(jeu.CHAPITRES[i].acte) == acte and jeu.ouvert(i) and jeu.CHAPITRES[i].genre != jeu.Genre.FIN:
			if i <= jeu.chapitre:
				rang += 1
			total += 1
	texte(jeu.ACTES[acte-1].to_upper(),221,40,16,OR)
	var pas_pastille := 168.0 / maxi(total,1)
	for i in total:
		panneau(221+i*pas_pastille,52,pas_pastille-8,6,OR if i < rang else PETROLE)
	texte_ajuste(c.titre,420,62,38,BLANC,460)
	texte("Foi   %d" % GameState.faith,890,59,25,OR,120)
	ligne(1030,24,1030,72,PETROLE)
	texte("Muet" if jeu.muet else "Son",1030,58,23,BLANC,120)
	ligne(1150,24,1150,72,PETROLE)
	texte("Suite" if jeu.pause else "Pause",1150,58,23,BLANC,130)
	panneau(0,580,1280,140,NUIT)
	panneau(0,580,1280,3,OR)
	if jeu.erreur_disque:
		panneau(0,96,1280,37,TERRE)
		texte("Sauvegarde inaccessible. Progression en mémoire uniquement.",0,123,22,BLANC,1280)
	if jeu.phase in [jeu.Phase.RECIT,jeu.Phase.ECHEC,jeu.Phase.ISSUE,jeu.Phase.FIN]:
		var accroche: String = jeu.message
		var suite := "Tes récompenses sont conservées."
		var bouton := "Réessayer"
		match jeu.phase:
			jeu.Phase.RECIT:
				accroche = c.voix
				suite = c.consigne
				bouton = c.bouton
			jeu.Phase.ISSUE:
				suite = "Ta foi grandit." if jeu.gain > 0 else ("Ta foi vacille." if jeu.gain < 0 else "Ta foi demeure.")
				bouton = "Continuer"
			jeu.Phase.FIN:
				accroche = jeu.fin()[2]
				suite = "Foi %d  ·  %d partie%s achevée%s" % [GameState.faith, GameState.parties + 1, "s" if GameState.parties else "", "s" if GameState.parties else ""]
				bouton = "Nouvelle partie"
		texte_ajuste(accroche,40,637,25,BLANC,880)
		texte_ajuste(suite,40,682,23,OR,880)
		panneau(958,607,280,86,OR)
		texte_ajuste(bouton,958,659,28,NUIT,280,true)
		if jeu.chapitre == 0 and jeu.phase == jeu.Phase.RECIT:
			texte("Touche l’écran ou appuie sur Espace",0,169,24,NUIT,1280)
		return
	if jeu.genre() == jeu.Genre.CHOIX:
		for i in 2:
			var x := 40 + i*620
			panneau(x,604,580,92,OR)
			panneau(x+6,610,568,80,NUIT)
			texte_ajuste(("←   " if i == 0 else "") + String(c.options[i].texte) + ("   →" if i == 1 else ""),x+20,660,28,BLANC,540,true)
	elif jeu.genre() == jeu.Genre.MESURE:
		var requis: int = int(c.notes)
		texte_ajuste(c.invite,160,630,28,BLANC,960,true)
		ligne(420,671,860,671,OLIVE,12)
		ligne(640-jeu.marge(),671,640+jeu.marge(),671,TURQUOISE,14)
		disque(640+jeu.ecart(),671,17,OR)
		for i in requis:
			disque(1010+i*44,672,12,OR if i < jeu.notes else PETROLE)
	else:
		texte("Fronde",40,665,28)
		for i in 5:
			disque(200+i*42,656,13,OR if i < jeu.pierres else PETROLE)
		var consigne: String = c.get("attente","Attends que le bouclier baisse") if jeu.garde() > 0.48 else "Tire quand le viseur devient vert"
		if jeu.touches > 1 and jeu.garde() <= 0.48:
			consigne = "Encore %d jeu.pierres au but" % jeu.touches
		texte_ajuste(consigne,404,661,28,BLANC,560,true)
		var restant: float = maxf(0,jeu.limite()-jeu.duree)
		texte("%d s" % ceili(restant),1005,666,31,OR,205)
		panneau(0,580,1280,6,PETROLE)
		panneau(0,580,1280*restant/jeu.limite(),6,OR if restant > 4 else Color("ff715b"))
		if jeu.phase == jeu.Phase.ACTION:
			# Le viseur suit la cible du monde 3D.
			var but: Vector2 = jeu.monde.ecran(jeu.cible())
			var point: Vector2 = jeu.monde.ecran(jeu.viser())
			var haut: Vector2 = jeu.monde.ecran(jeu.cible() - Vector2(0, amplitude_de(c)))
			var bas: Vector2 = jeu.monde.ecran(jeu.cible() + Vector2(0, amplitude_de(c)))
			var rayon: float = but.distance_to(jeu.monde.ecran(jeu.cible() + Vector2(0, jeu.marge())))
			var bon: bool = absf(jeu.ecart()) <= jeu.marge() and jeu.garde() <= 0.48
			var anneau := TURQUOISE if jeu.garde() <= 0.48 else Color("ff7757")
			var teinte := TURQUOISE if bon else BLANC
			draw_line(haut, bas, Color("fff3d476"), 2.0, true)
			draw_circle(but,rayon,Color("3bcfaf36"))
			draw_arc(but,rayon,0,TAU,68,NUIT,9,true)
			draw_arc(but,rayon,0,TAU,68,anneau,4,true)
			draw_arc(point,14,0,TAU,32,NUIT,8,true)
			draw_arc(point,14,0,TAU,32,teinte,4,true)
			ligne(point.x-36,point.y,point.x+36,point.y,NUIT,6)
			ligne(point.x-36,point.y,point.x+36,point.y,teinte,3)
			if bon:
				forme([point.x,point.y-10,point.x+10,point.y,point.x,point.y+10,point.x-10,point.y],TURQUOISE)
	if jeu.flash > 0:
		panneau(471,197,338,62,ENCRE)
		texte_ajuste(jeu.message,471,237,26,BLANC,338,true)

	if jeu.phase == jeu.Phase.FIN:
		panneau(0,104,1280,70,Color("0d1925cc"))
		texte(jeu.fin()[1],0,152,40,OR,1280)
	if jeu.pause:
		panneau(0,96,1280,624,Color("0d1925e6"))
		texte("En pause",0,364,54,OR,1280)
		texte("Touche l’écran ou appuie sur Espace pour reprendre.",0,420,26,BLANC,1280)

func amplitude_de(c: Dictionary) -> float:
	return float(c.get("amplitude", 100.0))

func _draw() -> void:
	hud()
