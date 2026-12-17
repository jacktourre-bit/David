extends Node2D

# Les scènes de liaison ne consomment pas le temps imparti au joueur.
enum Phase { RECIT, ACTION, TRAJET, ECHEC, VICTOIRE }
const CHAPITRES := ["Le troupeau", "L’onction", "À la cour de Saül", "La vallée d’Éla", "Le géant est tombé"]
const RECITS := [
	"Isaï    « David, les bêtes reviennent. Va voir le troupeau. »",
	"Samuel    « L’Éternel regarde au cœur. »",
	"Saül    « Berger, joue pour moi. »",
	"Goliath    « Suis-je un chien pour que tu viennes avec un bâton ? »",
	"David remporte l’épée de Goliath. L’acte II l’attend."
]
const CONSIGNES := [
	"Repousse le lion avant qu’il n’atteigne le troupeau.",
	"Reçois l’huile et gagne un point de foi.",
	"Fais résonner trois notes de suite pour apaiser le roi.",
	"Cinq pierres. Un seul coup au front suffit.",
	"Fin de la démonstration"
]
const DEPART := Vector2(289, 358)
const DUREE_VOL := 0.47

var phase := Phase.RECIT
var chapitre := 0
var duree := 0.0
var temps := 0.0
var vol := 0.0
var impact := Vector2.ZERO
var touche := false
var bloque := false
var pierres := 5
var notes := 0
var dernier_temps := -1
var message := ""
var flash := 0.0
var pause := false
var erreur_disque := false
var sauvegarde_protegee := false
var muet := false
var son := AudioStreamPlayer.new()
var timbres := {}

func _ready() -> void:
	installer_david()
	add_child(son)
	if SaveManager.has_save():
		sauvegarde_protegee = not SaveManager.load_game()
		erreur_disque = sauvegarde_protegee
	chapitre = GameState.checkpoint
	entree()

func entree() -> void:
	pas.play(mouvement)
	pas.seek(0, true)
	marbre.render_target_update_mode = SubViewport.UPDATE_ONCE
	phase = Phase.VICTOIRE if chapitre == 4 else Phase.RECIT
	duree = 0.0
	vol = 0.0
	flash = 0.0
	pierres = 5
	notes = 0
	dernier_temps = -1
	message = ""
	pause = false

func avancer() -> void:
	if chapitre == 1 and not GameState.has_met_samuel:
		GameState.has_met_samuel = true
		GameState.give_oil()
		GameState.add_faith()
	if chapitre == 2 and GameState.checkpoint <= 2:
		GameState.add_faith()
	if chapitre == 3:
		GameState.goliath_defeated = true
		GameState.set_act(maxi(GameState.current_act, 2))
	chapitre += 1
	# Rejouer ne supprime ni une victoire antérieure ni les récompenses.
	GameState.checkpoint = maxi(GameState.checkpoint, chapitre)
	erreur_disque = sauvegarde_protegee or not SaveManager.save_game()
	entree()
	note(659)

func limite() -> float:
	return 14.0 if chapitre == 0 else 17.0

func cible() -> Vector2:
	if chapitre == 0:
		return Vector2(987 - duree * 33.0, 463 + 7 * sin(duree * 7.0))
	return Vector2(974 - duree * 13.0, 270 + 4 * sin(duree * 4.0))

func marge() -> float:
	if chapitre == 0:
		return 43.0
	if chapitre == 2:
		return 42.0
	return 22.0 + mini(GameState.faith, 4) * 2.0

func ecart() -> float:
	if chapitre == 2:
		return 440 * (fmod(duree, 1.6) / 1.6 - 0.5)
	return (-82 if chapitre == 0 else -147) * cos(duree * (2.05 if chapitre == 0 else 2.75))

# Goliath recouvre son front, puis baisse le bouclier entre deux gardes.
func garde() -> float:
	if chapitre != 3:
		return 0.0
	var t := fmod(duree, 4.8)
	return 1.0 - smoothstep(1.45, 1.95, t) + smoothstep(4.3, 4.8, t)

func viser() -> Vector2:
	return cible() + Vector2(0, ecart())

func jouer() -> void:
	if pause:
		pause = false
		return
	match phase:
		Phase.RECIT:
			if chapitre == 1:
				avancer()
			else:
				phase = Phase.ACTION
				note(330)
		Phase.ACTION:
			if chapitre == 2:
				frapper_corde()
				return
			impact = viser()
			bloque = garde() > 0.48
			touche = not bloque and absf(ecart()) <= marge()
			pierres -= 1
			vol = 0
			phase = Phase.TRAJET
			note(196)
		Phase.ECHEC:
			entree()
		Phase.VICTOIRE:
			chapitre = 0
			entree()

func frapper_corde() -> void:
	var battement := floori(duree / 1.6)
	if battement == dernier_temps:
		return
	if absf(ecart()) <= marge():
		if battement != dernier_temps + 1:
			notes = 0
		notes += 1
		note([330, 415, 494][notes - 1])
		message = "Juste"
		if notes == 3:
			avancer()
	else:
		notes = 0
		message = "Reprends la mesure"
		note(147)
	dernier_temps = battement
	flash = 0.55

func _process(delta: float) -> void:
	if pause:
		return
	if phase == Phase.ACTION and pas.is_playing():
		pas.advance(delta)
		marbre.render_target_update_mode = SubViewport.UPDATE_ONCE
	temps += delta
	flash = maxf(0, flash - delta)
	if phase == Phase.ACTION:
		duree += delta
		if chapitre == 2:
			if duree > (dernier_temps + 1.5) * 1.6 + 0.16:
				notes = 0
		elif duree >= limite():
			phase = Phase.ECHEC
			message = "Le lion a atteint le troupeau." if chapitre == 0 else "Goliath a lancé sa lance."
			note(110)
	elif phase == Phase.TRAJET:
		vol += delta
		if vol >= DUREE_VOL:
			if touche:
				avancer()
			elif pierres == 0:
				message = "Ta sacoche est vide."
				phase = Phase.ECHEC
				note(110)
			else:
				phase = Phase.ACTION
				message = "Trop haut" if impact.y < cible().y else "Trop bas"
				if bloque:
					message = "Bouclier levé"
				flash = 0.65
				note(147)
	queue_redraw()

func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT]:
		if phase in [Phase.ACTION, Phase.TRAJET]:
			pause = true
			queue_redraw()

func basculer_son() -> void:
	muet = not muet
	if muet:
		son.stop()
	else:
		note(494)

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_SPACE, KEY_ENTER: jouer()
			KEY_P, KEY_ESCAPE: pause = not pause
			KEY_M: basculer_son()
	elif (event is InputEventScreenTouch and event.pressed and event.index == 0) or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		if event.position.y < 106 and event.position.x > 1150:
			pause = not pause
		elif event.position.y < 106 and event.position.x > 1030:
			basculer_son()
		else:
			jouer()
	queue_redraw()

func note(hz: int) -> void:
	if muet:
		return
	if not timbres.has(hz):
		var wav := AudioStreamWAV.new()
		wav.format = AudioStreamWAV.FORMAT_16_BITS
		wav.mix_rate = 22050
		var samples := PackedByteArray()
		samples.resize(33076)
		for i in 16538:
			var t := float(i) / wav.mix_rate
			var a := TAU * hz * t
			var v := sin(a) + 0.35 * sin(2 * a) + 0.22 * sin(3 * a)
			samples.encode_s16(i * 2, int(8600 * v * exp(-8 * t) * minf(1, t * 170)))
		wav.data = samples
		timbres[hz] = wav
	son.stream = timbres[hz]
	if DisplayServer.get_name() != "headless":
		son.play()

# Illustrations en aplats, dans les coordonnées du paysage 1280 × 720.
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

func decor() -> void:
	var ciel := Color("557884") if chapitre == 2 else Color("b76258")
	for i in 114:
		panneau(0,5*i,1280,5,ciel.lerp(Color("ffdb91"),minf(i/71.0,1.0)))
	for j in 5:
		disque(510,282,181 - 21*j,Color("ffea9215"))
	disque(510,282,82,BLANC)
	for i in 9:
		var x := fmod(997.0+239*i+temps*11,1600)-160
		panneau(x,183+16*(i%6),47 + (i*61)%156,3,Color("ffe5b752"))
	for i in 5:
		var x := fmod(415.0+25*i+temps*21.0,1650)-150
		var y := 217.0 - i*9 + 4*sin(temps+i)
		var dy := -6 * sin(temps*4 + i)
		ligne(x,y,x-9,y+dy,TERRE)
		ligne(x,y,x+10,y+dy,TERRE)
	forme([0,202,165,277,242,259,427,331,657,284,708,294,864,230,1089,267,1280,187,1280,550,0,550],Color("d68c61"))
	forme([0,305,157,279,364,324,432,367,670,332,823,276,943,300,1147,275,1280,321,1280,580,0,580],Color("ae6150"))
	# Village au loin.
	for i in 18:
		var x := 545+i*14
		var y := 335 - (i*73)%24 - int(42*sin(i*0.17))
		panneau(x,y,22,72,BRUME)
		panneau(x+15,y,7,72,OCRE)
		panneau(x+5,y+7,4,8,TERRE)
		if i % 4 == 2:
			panneau(x-2,y-8,26,10,OCRE)
			panneau(x,y-8,17,10,BRUME)
	forme([0,410,171,372,403,393,728,332,838,350,993,390,1280,245,1280,575,0,575],Color("805152"))
	forme([0,309,164,361,223,399,451,428,678,441,813,420,1083,362,1280,382,1280,568,0,568],Color("564651"))
	for i in 18:
		var x := 65+i*73
		var y := 438 - 80 * pow(absf(i-8.5)/8.5,2)
		var h := 21 + i*11%31
		forme([x-7,y+6,x-5,y-h+16,x,y-h,x+6,y-12,x+8,y+6],PETROLE)
	forme([0,369,187,406,379,446,751,440,1080,391,1280,412,1280,593,0,593],PETROLE)
	forme([0,471,160,452,295,475,482,461,597,472,989,434,1180,492,1280,452,1280,590,0,590],OLIVE)
	for s in [-1,1]:
		draw_set_transform(Vector2(1199 if s == -1 else 45,519),0,Vector2(s,1))
		forme([-32,28,-6,-82,-36,-153,-9,-204,2,-187,-13,-145,8,-118,52,-186,93,-188,45,-162,12,-97,22,27],ENCRE)
		for j in 12:
			var x := -69 + j*14.5
			var y := -173.0 - 41*sin(j * 0.32)- 10*sin(j*3.1)
			disque(x,y-5,33+12*sin(j*1.6),Color("70643e"))
			disque(x-2,y+2,33+12*sin(j*1.6),ENCRE)
		draw_set_transform(Vector2.ZERO)
	forme([0,502,130,482,285,520,440,521,580,534,829,514,1121,532,1280,480,1280,592,0,592],Color("b76e48"))
	for i in 79:
		var x := (i*163)%1280
		var y := 531+(i*67)%47
		ligne(x,y,x+4+i%19,y-1,TERRE if i%2 else BRUME,1+i%3)
	for i in 39:
		disque(fmod(14*temps+i*213,1280),371+(i*43)%157+sin(i+temps)*5,1.5,Color("ffe0a496"))

var marbre: SubViewport
var pas: AnimationPlayer
var mouvement: StringName

func installer_david() -> void:
	marbre = SubViewport.new()
	marbre.size = Vector2i(336, 544)
	marbre.transparent_bg = true
	marbre.own_world_3d = true
	marbre.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(marbre)
	var statue := preload("res://appuis.glb").instantiate() as Node3D
	marbre.add_child(statue)
	statue.rotation.y = 0.45
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 2.22
	camera.position = Vector3(-0.06, 1.025, 4)
	marbre.add_child(camera)
	var ciel := Environment.new()
	ciel.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ciel.ambient_light_color = Color("c2d0e7")
	ciel.ambient_light_energy = 0.52
	camera.environment = ciel
	for sens in [-1, 1]:
		var soleil := DirectionalLight3D.new()
		soleil.rotation_degrees = Vector3(-34, 48 * sens, 0)
		soleil.light_color = Color("ffe4bd") if sens == 1 else Color("a5bbd1")
		soleil.light_energy = 2.05 if sens == 1 else 0.54
		marbre.add_child(soleil)
	pas = statue.find_child("AnimationPlayer", true, false) as AnimationPlayer
	pas.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	for nom in pas.get_animation_list():
		if nom != "RESET":
			mouvement = nom
			break

func berger() -> void:
	draw_set_transform(Vector2(267,546),0,Vector2(1,0.17))
	disque(0,0,66,Color("45252277"))
	draw_set_transform(Vector2.ZERO)
	draw_texture_rect(marbre.get_texture(),Rect2(184,295,164,266),false)
	draw_set_transform(DEPART)
	if chapitre in [0,3] and phase != Phase.TRAJET:
		var alpha := temps*10 if phase == Phase.ACTION else -1.15
		var pierre := 53*Vector2.from_angle(alpha)
		draw_line(Vector2.ZERO,pierre,NUIT,3,true)
		draw_line(Vector2(-3,1),pierre+Vector2(-3,4),TERRE,2,true)
		draw_circle(pierre,7,ENCRE)
	draw_set_transform(Vector2.ZERO)

func troupeau() -> void:
	for i in 3:
		var x := 63 + i*65
		var y := 529 + (i%2)*18
		ligne(x-15,y-21,x-13,y,NUIT,7)
		ligne(x+17,y-21,x+18,y-1,NUIT,7)
		for j in 6:
			disque(x+cos(j)*16,y-30+sin(j)*8,15,BLANC)
		disque(x+26,y-28,13,ENCRE)
		disque(x+30,y-31,2,OR)
	var t := cible()
	draw_set_transform(t)
	var pas := sin(duree*8)*13
	ligne(95,4,146,-14,TERRE,7)
	ligne(145,-14,162,-41,TERRE,6)
	disque(164,-45,10,TERRE)
	for j in 4:
		var x := 14 + (j >> 1)*83
		var u := x + pas*(1 if j%2 else -1) + (j%2)*13
		ligne(x,20,u,545-t.y,TERRE if j%2 else OCRE,15)
		ligne(u+6,545-t.y,u-16,545-t.y,TERRE if j%2 else OCRE,9)
	forme([0,-26,81,-15,105,-20,125,-6,116,26,93,35,74,25,11,37],Color("e99b46"))
	disque(0,3,49,TERRE)
	for i in 10:
		disque(38*cos(i*0.63),38*sin(i*0.63),15,TERRE)
	forme([-31,-23,14,-28,12,10,-16,28,-50,20,-54,8,-40,4],Color("e99b46"))
	disque(-25,-5,4,NUIT)
	disque(-52,10,6,NUIT)
	draw_set_transform(Vector2.ZERO)

func geant() -> void:
	draw_set_transform(cible())
	ligne(-104,-39,-82,275,NUIT,8)
	forme([-106,-82,-92,-35,-114,-34],BLANC)
	ligne(-49,70,-102,91,TERRE,25)
	for i in [-1,1]:
		ligne(i*30,152,i*52,272,NUIT,36)
		ligne(i*50,212,i*52,270,Color("ad7945"),32)
		ligne(i*52,278,i*52-41,278,NUIT,16)
	forme([-56,30,39,26,64,59,48,131,72,177,-70,177,-46,117,-74,60],ENCRE)
	for i in 6:
		panneau(-50+i*2,53+14*i,95-i*3,11,Color("8b5e41"))
		ligne(-50+i*2,53+i*14,22,53+i*14,OR,2)
	ligne(-50,133,51,133,TERRE,13)
	disque(0,0,36,OCRE)
	forme([-33,-12,-40,32,-14,60,24,44,32,-13,15,13,-22,13],NUIT)
	disque(-20,0,4,BLANC)
	disque(1,0,4,BLANC)
	forme([-45,-10,-37,-36,-9,-48,20,-43,41,-21,38,12,20,-11],Color("a87042"))
	ligne(-43,-10,28,-11,OR,5)
	forme([-6,-44,7,-73,48,-64,77,-28,31,-43],TERRE)
	draw_set_transform(cible() - Vector2(57,106) * garde())
	disque(57,114,80,OR)
	disque(57,114,74,ENCRE)
	draw_arc(Vector2(57,114),59,0,TAU,56,Color("b87a49"),4,true)
	forme([57,69,87,114,57,159,27,114],OCRE)
	disque(57,114,15,OR)
	draw_set_transform(Vector2.ZERO)

func harpe() -> void:
	forme([711,454,926,454,925,531,727,531],ENCRE)
	for i in 9:
		var x := 734+i*21
		ligne(x,426-i*16,x,461,BLANC,2)
	ligne(686,473,736,384,OR,20)
	ligne(736,384,895,252,OR,18)
	ligne(895,252,916,486,OR,22)
	ligne(686,473,917,478,OR,26)
	disque(896,250,24,OR)
	disque(896,250,11,OCRE)

func samuel() -> void:
	forme([745,541,779,330,855,332,909,541],BLANC)
	forme([777,336,797,358,812,541,745,541],Color("c79160"))
	disque(806,305,39,TERRE)
	forme([769,298,779,262,831,252,858,299,848,351,813,311],BLANC)
	forme([772,314,806,327,825,298,821,347,789,386],BLANC)
	disque(782,300,4,OR)
	ligne(780,357,667,377,TERRE,19)
	ligne(667,377,638,340,TERRE,16)
	ligne(860,310,896,539,ENCRE,9)
	ligne(834,360,872,367,TERRE,14)
	disque(632,322,25,OR)
	forme([619,304,610,281,640,281,643,308],OR)
	ligne(610,281,642,281,OCRE,6)
	ligne(611,322,652,322,OCRE,8)
	for i in 3:
		draw_arc(Vector2(632,322),42+14*i+4*sin(temps*2),0,TAU,55,Color("ffe48a98"),2,true)

func hud() -> void:
	panneau(0,0,1280,96,ENCRE)
	forme([55,24,71,48,55,72,39,48],OR)
	forme([55,37,62,48,55,59,48,48],ENCRE)
	texte("DAVID",91,45,28,BLANC)
	texte("L’ É L U",92,70,17,OR)
	for i in 4:
		panneau(221+i*42,44,32,6,OR if i <= chapitre else PETROLE)
	texte(CHAPITRES[chapitre],420,62,38)
	texte("Foi   %d" % GameState.faith,890,59,25,OR,120)
	ligne(1030,24,1030,72,PETROLE)
	texte("Muet" if muet else "Son",1030,58,23,BLANC,120)
	ligne(1150,24,1150,72,PETROLE)
	texte("Suite" if pause else "Pause",1150,58,23,BLANC,130)
	panneau(0,580,1280,140,NUIT)
	panneau(0,580,1280,3,OR)
	if erreur_disque:
		panneau(0,96,1280,37,TERRE)
		texte("Sauvegarde inaccessible. Progression en mémoire uniquement.",0,123,22,BLANC,1280)
	if phase in [Phase.RECIT,Phase.VICTOIRE,Phase.ECHEC]:
		var depart := phase == Phase.RECIT
		var fin := phase == Phase.VICTOIRE
		var accroche: String = RECITS[chapitre] if depart or fin else message
		var suite: String = CONSIGNES[chapitre] if depart or fin else "Tes récompenses sont conservées."
		var bouton: String = ["Défendre","Accepter","Jouer","Affronter","Rejouer"][chapitre] if depart or fin else "Réessayer"
		texte(accroche,40,637,25,BLANC)
		texte(suite,40,682,23,OR)
		panneau(958,607,280,86,OR)
		texte(bouton,958,659,28,NUIT,280)
		if chapitre == 0 and depart:
			texte("Touche l’écran ou appuie sur Espace",0,169,24,NUIT,1280)
		return
	if chapitre == 2:
		texte("Joue quand la perle passe au centre",0,630,28,BLANC,1280)
		ligne(420,671,860,671,OLIVE,12)
		ligne(640-marge(),671,640+marge(),671,TURQUOISE,14)
		disque(640+ecart(),671,17,OR)
		for i in 3:
			disque(1010+i*48,672,12,OR if i < notes else PETROLE)
	else:
		texte("Fronde",40,665,28)
		for i in 5:
			disque(200+i*42,656,13,OR if i < pierres else PETROLE)
		var consigne := "Attends que le bouclier baisse" if garde() > 0.48 else "Tire quand le viseur devient vert"
		texte(consigne,404,661,28,BLANC,560)
		var restant := maxf(0,limite()-duree)
		texte("%d s" % ceili(restant),1005,666,31,OR,205)
		panneau(0,580,1280,6,PETROLE)
		panneau(0,580,1280*restant/limite(),6,OR if restant > 4 else Color("ff715b"))
		if phase == Phase.ACTION:
			var but := cible()
			var point := viser()
			var bon := absf(ecart()) <= marge() and garde() <= 0.48
			var anneau := TURQUOISE if garde() <= 0.48 else Color("ff7757")
			var teinte := TURQUOISE if bon else BLANC
			var amplitude := 82 if chapitre == 0 else 147
			ligne(but.x,but.y-amplitude,but.x,but.y+amplitude,Color("fff3d476"))
			draw_circle(but,marge(),Color("3bcfaf36"))
			draw_arc(but,marge(),0,TAU,68,NUIT,9,true)
			draw_arc(but,marge(),0,TAU,68,anneau,4,true)
			draw_arc(point,14,0,TAU,32,NUIT,8,true)
			draw_arc(point,14,0,TAU,32,teinte,4,true)
			ligne(point.x-36,point.y,point.x+36,point.y,NUIT,6)
			ligne(point.x-36,point.y,point.x+36,point.y,teinte,3)
			if bon:
				forme([point.x,point.y-10,point.x+10,point.y,point.x,point.y+10,point.x-10,point.y],TURQUOISE)
	if flash > 0:
		panneau(471,197,338,62,ENCRE)
		texte(message,471,237,26,BLANC,338)

func _draw() -> void:
	decor()
	berger()
	match chapitre:
		0: troupeau()
		1: samuel()
		2: harpe()
		3: geant()
		4:
			# Épée plantée au lieu du duel.
			forme([808,324,844,324,837,500,826,539,814,500],BLANC)
			ligne(826,258,826,330,ENCRE,18)
			ligne(782,329,870,329,OR,14)
			disque(826,258,15,OR)
	if phase == Phase.TRAJET:
		for i in range(10,-1,-1):
			var t := clampf(vol/DUREE_VOL-i*0.01,0,1)
			var p := DEPART.lerp(impact,t)
			p.y -= sin(t*PI)*99
			draw_circle(p,8-i*0.55,Color(1,0.93,0.68,1-i*0.085))
	hud()
	if pause:
		panneau(0,96,1280,624,Color("0d1925e6"))
		texte("En pause",0,364,54,OR,1280)
		texte("Touche l’écran ou appuie sur Espace pour reprendre.",0,420,26,BLANC,1280)
