extends Node2D

# Les scènes de liaison ne consomment pas le temps imparti au joueur.
enum Phase { RECIT, ACTION, TRAJET, ECHEC, ISSUE, FIN }
enum Genre { RECIT, FRONDE, MESURE, CHOIX, FIN }

const ACTES := ["Acte I", "Acte II", "Acte III", "Acte IV", "Épilogue"]
# Chaque chapitre décrit son récit, son épreuve et sa récompense.
# L’ordre des quatre premiers chapitres ne doit pas changer : les sauvegardes de la démonstration s’y réfèrent.
const CHAPITRES := [
	{"acte": 1, "titre": "Le troupeau", "scene": "lion", "genre": Genre.FRONDE,
		"voix": "Isaï    « David, les bêtes reviennent. Va voir le troupeau. »",
		"consigne": "Repousse le lion avant qu’il n’atteigne le troupeau.", "bouton": "Défendre",
		"limite": 14.0, "depart": Vector2(987, 463), "vitesse": 33.0, "onde": 7.0, "rythme": 7.0,
		"amplitude": 82.0, "cadence": 2.05, "marge": 43.0, "echec": "Le lion a atteint le troupeau."},
	{"acte": 1, "titre": "L’onction", "scene": "samuel", "genre": Genre.RECIT,
		"voix": "Samuel    « L’Éternel regarde au cœur. »",
		"consigne": "Reçois l’huile et gagne un point de foi.", "bouton": "Accepter", "foi": 1, "effet": "onction"},
	{"acte": 1, "titre": "À la cour de Saül", "scene": "harpe", "genre": Genre.MESURE, "ciel": Color("557884"),
		"voix": "Saül    « Berger, joue pour moi. »",
		"consigne": "Fais résonner trois notes de suite pour apaiser le roi.", "bouton": "Jouer", "foi": 1,
		"periode": 1.6, "notes": 3, "invite": "Joue quand la perle passe au centre"},
	{"acte": 1, "titre": "La vallée d’Éla", "scene": "geant", "genre": Genre.FRONDE,
		"voix": "Goliath    « Suis-je un chien pour que tu viennes avec un bâton ? »",
		"consigne": "Cinq pierres. Un seul coup au front suffit.", "bouton": "Affronter", "effet": "goliath",
		"limite": 17.0, "depart": Vector2(974, 270), "vitesse": 13.0, "onde": 4.0, "rythme": 4.0,
		"amplitude": 147.0, "cadence": 2.75, "marge": 22.0, "foi_marge": true, "garde": true,
		"echec": "Goliath a lancé sa lance."},
	{"acte": 1, "titre": "Le géant est tombé", "scene": "epee", "genre": Genre.RECIT,
		"voix": "« Saül a frappé ses mille, et David ses dix mille. »",
		"consigne": "Le chant des femmes éveille la jalousie du roi.", "bouton": "Acte II"},

	{"acte": 2, "titre": "La lance de Saül", "scene": "lance", "genre": Genre.MESURE, "ciel": Color("557884"),
		"voix": "Saül    « Je clouerai David à la paroi ! »",
		"consigne": "Esquive trois fois la lance du roi.", "bouton": "Esquiver",
		"periode": 1.35, "notes": 3, "invite": "Esquive quand la lance franchit la marque",
		"juste": "Esquivé", "faux": "La lance te frôle"},
	{"acte": 2, "titre": "La grotte d’En-Guédi", "scene": "grotte", "genre": Genre.CHOIX, "nuit": 0.6, "cle": "saul",
		"voix": "Tes hommes    « L’Éternel livre ton ennemi entre tes mains. »",
		"consigne": "Saül dort à portée de lame.", "bouton": "Choisir",
		"options": [
			{"texte": "Couper le pan du manteau", "foi": 1,
				"issue": "David    « Je ne porterai pas la main sur l’oint de l’Éternel. »"},
			{"texte": "Lever l’épée", "foi": 0,
				"issue": "Ta main tremble et retombe. Tu ne frapperas pas l’oint de l’Éternel."}]},
	{"acte": 2, "titre": "Abigaïl", "scene": "abigail", "genre": Genre.CHOIX, "cle": "nabal",
		"voix": "Abigaïl    « Que mon seigneur ne verse pas le sang sans cause. »",
		"consigne": "Nabal t’a insulté. Quatre cents hommes attendent ton ordre.", "bouton": "Choisir",
		"options": [
			{"texte": "Écouter Abigaïl", "foi": 1,
				"issue": "David    « Bénie sois-tu, toi qui m’as retenu aujourd’hui. »"},
			{"texte": "Marcher sur Nabal", "foi": 0,
				"issue": "Abigaïl barre la route avec ses présents. Ta colère retombe en chemin."}]},
	{"acte": 2, "titre": "Tsiklag", "scene": "pillard", "genre": Genre.FRONDE, "ciel": Color("8f4a4a"),
		"voix": "Tsiklag brûle. Les Amalécites ont emmené les familles.",
		"consigne": "Arrête le pillard : deux pierres au but.", "bouton": "Poursuivre",
		"limite": 20.0, "depart": Vector2(770, 396), "vitesse": -8.0, "onde": 6.0, "rythme": 6.0,
		"amplitude": 112.0, "cadence": 2.4, "marge": 30.0, "foi_marge": true, "touches": 2,
		"echec": "Les pillards ont disparu dans le désert."},

	{"acte": 3, "titre": "Hébron", "scene": "hebron", "genre": Genre.RECIT,
		"voix": "Les anciens    « Tu es notre os et notre chair. Règne sur Israël. »",
		"consigne": "Reçois l’onction royale et gagne un point de foi.", "bouton": "Régner", "foi": 1},
	{"acte": 3, "titre": "Jérusalem", "scene": "rempart", "genre": Genre.FRONDE,
		"voix": "Les Jébusiens    « Même des aveugles te repousseront ! »",
		"consigne": "Atteins la sentinelle quand elle se découvre.", "bouton": "Assaillir",
		"limite": 18.0, "depart": Vector2(939, 250), "amplitude": 130.0, "cadence": 2.6,
		"marge": 22.0, "foi_marge": true, "garde": true, "parade": "À couvert",
		"attente": "Attends que la sentinelle se découvre", "echec": "L’assaut est repoussé au pied du rempart."},
	{"acte": 3, "titre": "L’Arche", "scene": "arche", "genre": Genre.MESURE,
		"voix": "Mical    « Un roi qui danse comme un homme de rien ! »",
		"consigne": "Danse devant l’Arche : quatre pas en mesure.", "bouton": "Danser", "foi": 1,
		"periode": 1.25, "notes": 4, "invite": "Frappe du pied quand la perle passe au centre",
		"juste": "En mesure", "faux": "Reprends le pas"},
	{"acte": 3, "titre": "Le haut lieu", "scene": "poteau", "genre": Genre.CHOIX, "cle": "sanctuaire",
		"voix": "Un poteau d’Ashéra domine encore la colline.",
		"consigne": "Le peuple te regarde.", "bouton": "Choisir",
		"options": [
			{"texte": "Parler au peuple", "foi": 1,
				"issue": "Le peuple abat lui-même le poteau et revient à l’Éternel."},
			{"texte": "Abattre le poteau", "foi": 0,
				"issue": "Le poteau tombe sous ta hache. Le peuple se tait, sans comprendre."}]},

	{"acte": 4, "titre": "Le toit du palais", "scene": "toit", "genre": Genre.CHOIX, "nuit": 0.34, "cle": "bethsabee",
		"ciel": Color("6b4a6e"),
		"voix": "L’armée assiège Rabba. Tu es resté à Jérusalem.",
		"consigne": "Du toit, tu aperçois Bethsabée, la femme d’Urie.", "bouton": "Choisir",
		"options": [
			{"texte": "Détourner le regard", "foi": 1,
				"issue": "Tu rejoins tes hommes devant Rabba. Urie combat à tes côtés."},
			{"texte": "La faire venir", "foi": -2,
				"issue": "Urie meurt au front sur ton ordre. Le prophète Nathan demande audience."}]},
	{"acte": 4, "titre": "Nathan", "scene": "nathan", "genre": Genre.MESURE, "si": ["bethsabee", 1],
		"ciel": Color("557884"),
		"voix": "Nathan    « Tu es cet homme ! »",
		"consigne": "Chante le psaume du repentir : trois notes.", "bouton": "Se repentir", "foi": 1,
		"periode": 1.6, "notes": 3, "invite": "« Crée en moi un cœur pur. » Joue au centre"},
	{"acte": 4, "titre": "La révolte d’Absalom", "scene": "joab", "genre": Genre.CHOIX, "cle": "absalom",
		"ciel": Color("8f4a4a"),
		"voix": "Joab    « Ton fils a pris Jérusalem. Donne tes ordres. »",
		"consigne": "L’armée sort vers la forêt d’Éphraïm.", "bouton": "Choisir",
		"options": [
			{"texte": "« Épargnez le jeune homme »", "foi": 1,
				"issue": "Joab désobéit. Absalom meurt, suspendu aux branches d’un chêne."},
			{"texte": "« Brisez la révolte »", "foi": 0,
				"issue": "La révolte est brisée. Absalom meurt, suspendu aux branches d’un chêne."}]},
	{"acte": 4, "titre": "La porte de Mahanaïm", "scene": "porte", "genre": Genre.RECIT, "ciel": Color("7a7f8c"),
		"voix": "David    « Mon fils Absalom ! Que ne suis-je mort à ta place ! »",
		"consigne": "La victoire de ce jour se change en deuil.", "bouton": "Rentrer"},

	{"acte": 5, "titre": "Salomon", "scene": "salomon", "genre": Genre.RECIT,
		"voix": "David    « Sois fort, et garde les voies de l’Éternel. »",
		"consigne": "Remets à ton fils les plans du Temple.", "bouton": "Transmettre"},
	{"acte": 5, "titre": "Le chant du berger", "scene": "fin", "genre": Genre.FIN}
]
const FINS := [
	[8, "Un homme selon le cœur de Dieu.", "Ta maison et ton règne subsisteront à toujours."],
	[5, "Un roi tombé, puis relevé.", "L’Éternel a pardonné, mais l’épée n’a pas quitté ta maison."],
	[0, "Un roi parmi les rois.", "Tu as régné par la force. Le chant du berger s’est tu."]
]
const DEPART := Vector2(289, 358)
const DUREE_VOL := 0.47
const TONS := [330, 415, 494, 587, 659]

var phase := Phase.RECIT
var chapitre := 0
var duree := 0.0
var temps := 0.0
var vol := 0.0
var impact := Vector2.ZERO
var touche := false
var bloque := false
var pierres := 5
var touches := 1
var notes := 0
var gain := 0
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
	chapitre = clampi(GameState.checkpoint, 0, CHAPITRES.size() - 1)
	entree()

func ch() -> Dictionary:
	return CHAPITRES[chapitre]

func genre() -> int:
	return ch().genre

func entree() -> void:
	pas.play(mouvement)
	pas.seek(0, true)
	marbre.render_target_update_mode = SubViewport.UPDATE_ONCE
	phase = Phase.FIN if genre() == Genre.FIN else Phase.RECIT
	duree = 0.0
	vol = 0.0
	flash = 0.0
	pierres = 5
	touches = int(ch().get("touches", 1))
	notes = 0
	dernier_temps = -1
	message = ""
	pause = false

# Un chapitre conditionnel n’est joué que si le choix correspondant a été fait.
func ouvert(i: int) -> bool:
	var c: Dictionary = CHAPITRES[i]
	if not c.has("si"):
		return true
	return int(GameState.choix.get(c.si[0], -1)) == int(c.si[1])

func avancer() -> void:
	var c := ch()
	# Une récompense n’est accordée qu’au premier passage.
	if GameState.checkpoint <= chapitre:
		GameState.add_faith(int(c.get("foi", 0)))
		match String(c.get("effet", "")):
			"onction":
				GameState.has_met_samuel = true
				GameState.give_oil()
			"goliath":
				GameState.goliath_defeated = true
	chapitre += 1
	while not ouvert(chapitre):
		chapitre += 1
	GameState.set_act(maxi(GameState.current_act, int(ch().acte)))
	GameState.checkpoint = maxi(GameState.checkpoint, chapitre)
	enregistrer()
	entree()
	note(659)

func enregistrer() -> void:
	erreur_disque = sauvegarde_protegee or not SaveManager.save_game()

func nouvelle_partie() -> void:
	GameState.reinitialiser()
	chapitre = 0
	enregistrer()
	entree()
	note(330)

func fin() -> Array:
	for f in FINS:
		if GameState.faith >= int(f[0]):
			return f
	return FINS[-1]

func limite() -> float:
	return float(ch().get("limite", 0.0))

func periode() -> float:
	return float(ch().get("periode", 1.6))

func cible() -> Vector2:
	var c := ch()
	var d: Vector2 = c.get("depart", Vector2(640, 360))
	return Vector2(d.x - duree * float(c.get("vitesse", 0.0)), d.y + float(c.get("onde", 0.0)) * sin(duree * float(c.get("rythme", 1.0))))

func marge() -> float:
	var c := ch()
	var m := float(c.get("marge", 42.0))
	if c.get("foi_marge", false):
		m += mini(GameState.faith, 4) * 2.0
	return m

func ecart() -> float:
	if genre() == Genre.MESURE:
		return 440 * (fmod(duree, periode()) / periode() - 0.5)
	return -float(ch().get("amplitude", 100.0)) * cos(duree * float(ch().get("cadence", 2.0)))

# L’adversaire se couvre, puis se découvre entre deux gardes.
func garde() -> float:
	if not ch().get("garde", false):
		return 0.0
	var t := fmod(duree, 4.8)
	return 1.0 - smoothstep(1.45, 1.95, t) + smoothstep(4.3, 4.8, t)

func viser() -> Vector2:
	return cible() + Vector2(0, ecart())

func en_choix() -> bool:
	return phase == Phase.ACTION and genre() == Genre.CHOIX

func jouer() -> void:
	if pause:
		pause = false
		return
	match phase:
		Phase.RECIT:
			if genre() == Genre.RECIT:
				avancer()
			else:
				phase = Phase.ACTION
				note(330)
		Phase.ACTION:
			match genre():
				Genre.MESURE:
					frapper_corde()
				Genre.CHOIX:
					message = "Choisis une voie"
					flash = 0.9
				_:
					impact = viser()
					bloque = garde() > 0.48
					touche = not bloque and absf(ecart()) <= marge()
					pierres -= 1
					vol = 0
					phase = Phase.TRAJET
					note(196)
		Phase.ECHEC:
			entree()
		Phase.ISSUE:
			avancer()
		Phase.FIN:
			nouvelle_partie()

func choisir(i: int) -> void:
	if pause:
		pause = false
		return
	if not en_choix():
		jouer()
		return
	var option: Dictionary = ch().options[i]
	var avant := GameState.faith
	GameState.choix[ch().cle] = i
	GameState.add_faith(int(option.foi))
	gain = GameState.faith - avant
	message = option.issue
	flash = 0.0
	phase = Phase.ISSUE
	note(494 if gain > 0 else 196)

func frapper_corde() -> void:
	var battement := floori(duree / periode())
	if battement == dernier_temps:
		return
	if absf(ecart()) <= marge():
		if battement != dernier_temps + 1:
			notes = 0
		notes += 1
		note(TONS[notes - 1])
		message = ch().get("juste", "Juste")
		if notes == int(ch().notes):
			avancer()
	else:
		notes = 0
		message = ch().get("faux", "Reprends la mesure")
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
		if genre() == Genre.MESURE:
			duree += delta
			if duree > (dernier_temps + 1.6) * periode():
				notes = 0
		elif genre() == Genre.FRONDE:
			duree += delta
			if duree >= limite():
				phase = Phase.ECHEC
				message = ch().echec
				note(110)
	elif phase == Phase.TRAJET:
		vol += delta
		if vol >= DUREE_VOL:
			if touche:
				touches -= 1
				if touches <= 0:
					avancer()
				else:
					phase = Phase.ACTION
					message = "Touché"
					flash = 0.65
					note(494)
			elif pierres == 0:
				message = "Ta sacoche est vide."
				phase = Phase.ECHEC
				note(110)
			else:
				phase = Phase.ACTION
				message = "Trop haut" if impact.y < cible().y else "Trop bas"
				if bloque:
					message = ch().get("parade", "Bouclier levé")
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
			KEY_LEFT, KEY_1, KEY_KP_1: choisir(0)
			KEY_RIGHT, KEY_2, KEY_KP_2: choisir(1)
			KEY_P, KEY_ESCAPE: pause = not pause
			KEY_M: basculer_son()
	elif (event is InputEventScreenTouch and event.pressed and event.index == 0) or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		if event.position.y < 106 and event.position.x > 1150:
			pause = not pause
		elif event.position.y < 106 and event.position.x > 1030:
			basculer_son()
		elif en_choix():
			choisir(0 if event.position.x < 640 else 1)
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
	var ciel: Color = ch().get("ciel", Color("b76258"))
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
	if genre() == Genre.FRONDE and phase != Phase.TRAJET:
		var alpha := temps*10 if phase == Phase.ACTION else -1.15
		var pierre := 53*Vector2.from_angle(alpha)
		draw_line(Vector2.ZERO,pierre,NUIT,3,true)
		draw_line(Vector2(-3,1),pierre+Vector2(-3,4),TERRE,2,true)
		draw_circle(pierre,7,ENCRE)
	draw_set_transform(Vector2.ZERO)

func troupeau() -> void:
	for i in 3:
		mouton(63 + i*65, 529 + (i%2)*18)
	var t := cible()
	draw_set_transform(t)
	var foulee := sin(duree*8)*13
	ligne(95,4,146,-14,TERRE,7)
	ligne(145,-14,162,-41,TERRE,6)
	disque(164,-45,10,TERRE)
	for j in 4:
		var x := 14 + (j >> 1)*83
		var u := x + foulee*(1 if j%2 else -1) + (j%2)*13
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
	repere()
	bouclier(cible() + Vector2(57,114) - Vector2(57,106) * garde())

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

# Silhouette debout tournée vers David. Le repère reste posé aux pieds jusqu’à l’appel de repere().
func personnage(x: float, robe: Color, peau: Color, coiffe: Color, main := Vector2(-52, -96), e := 1.0, sol := 541.0) -> void:
	draw_set_transform(Vector2(x, sol), 0, Vector2(e, e))
	forme([-44,0,-18,-196,34,-196,62,0], robe)
	forme([-18,-196,0,-172,12,0,-44,0], robe.darkened(0.22))
	ligne(-8,-176,main.x,main.y,peau,15)
	disque(8,-228,34,peau)
	forme([-22,-236,-12,-268,30,-274,50,-236,44,-200,24,-244], coiffe)
	disque(-10,-230,3.5,NUIT)

func repere() -> void:
	draw_set_transform(Vector2.ZERO)

func couronne(x: float, y: float, l := 54.0) -> void:
	var h := l * 0.6
	forme([x,y,x,y-h,x+l*0.22,y-h*0.45,x+l*0.5,y-h*1.1,x+l*0.78,y-h*0.45,x+l,y-h,x+l,y], OR)
	ligne(x,y-3,x+l,y-3,OCRE,4)

func bouclier(centre: Vector2, e := 1.0) -> void:
	draw_set_transform(centre, 0, Vector2(e, e))
	disque(0,0,80,OR)
	disque(0,0,74,ENCRE)
	draw_arc(Vector2.ZERO,59,0,TAU,56,Color("b87a49"),4,true)
	forme([0,-45,30,0,0,45,-30,0],OCRE)
	disque(0,0,15,OR)
	repere()

func mouton(x: float, y: float) -> void:
	ligne(x-15,y-21,x-13,y,NUIT,7)
	ligne(x+17,y-21,x+18,y-1,NUIT,7)
	for j in 6:
		disque(x+cos(j)*16,y-30+sin(j)*8,15,BLANC)
	disque(x+26,y-28,13,ENCRE)
	disque(x+30,y-31,2,OR)

func lance_de_saul() -> void:
	panneau(772,292,150,249,ENCRE)
	panneau(760,272,174,26,OR)
	panneau(760,500,174,41,TERRE)
	var arme := phase == Phase.ACTION
	personnage(842, Color("5b2d4e"), TERRE, NUIT, Vector2(-66,-150) if arme else Vector2(-58,-120))
	couronne(-20,-262)
	if not arme:
		ligne(-58,-300,-58,0,NUIT,6)
		forme([-58,-330,-48,-298,-68,-298],BLANC)
	repere()
	if arme:
		var x := lerpf(760, 170, fmod(duree, periode()) / periode())
		ligne(465,340,465,420,Color("fff3d476"),2)
		forme([465,370,475,380,465,390,455,380],TURQUOISE)
		ligne(x,380,x+128,380,NUIT,6)
		forme([x-26,380,x+4,371,x+4,389],BLANC)

func grotte() -> void:
	for i in 15:
		var x := i*92 - 20
		var h := 58 + (i*37)%96
		forme([x,96,x+78,96,x+39,96+h],NUIT)
	forme([640,541,700,470,1040,455,1180,541],Color("0d192599"))
	ligne(736,512,902,512,Color("5b2d4e"),46)
	forme([690,541,704,494,772,486,792,541],Color("7a4470"))
	ligne(694,535,790,535,OR,4)
	disque(922,504,26,TERRE)
	forme([902,486,918,470,948,478,950,500,930,490],NUIT)
	couronne(962,538,40)
	ligne(1010,316,1010,541,BRUME,6)
	forme([1010,290,1020,320,1000,320],BLANC)
	disque(1052,520,20,OCRE)
	panneau(1044,494,16,12,OCRE)

func abigail() -> void:
	# L’âne chargé de présents.
	var gris := Color("6b5a55")
	for x in [890,912,968,990]:
		ligne(x,486,x,541,gris.darkened(0.25) if x in [912,990] else gris,13)
	ligne(884,470,996,470,gris,50)
	ligne(884,458,852,416,gris,24)
	disque(846,410,17,gris)
	forme([846,396,838,362,856,392],gris)
	forme([858,398,862,364,870,396],gris)
	disque(838,406,3,NUIT)
	disque(930,446,26,OCRE)
	disque(968,448,22,Color("8b5e41"))
	ligne(906,440,990,440,TERRE,6)
	personnage(760, Color("9c4a5a"), Color("c98d5e"), BLANC, Vector2(-70,-128))
	forme([40,-244,52,-150,30,-196],BLANC)
	disque(-78,-128,24,OCRE)
	for i in 3:
		disque(-90+i*12,-148,9,BRUME)
	repere()

func pillard() -> void:
	for i in 7:
		var x := 566 + i*34
		var h := 46 + 12*sin(temps*7 + i*2.1)
		forme([x-15,338,x,338-h,x+15,338],Color("ff8a3c"))
		forme([x-7,338,x,338-h*0.55,x+7,338],OR)
		disque(x+12*sin(temps+i),270-i%3*22-fmod(temps*17+i*31,60),17+i%3*5,Color("14243255"))
	var t := cible()
	var sol := 541 - t.y
	var poil := Color("b98a55")
	draw_set_transform(t)
	var foulee := sin(duree*9)*15
	for j in 4:
		var x := -44 + (j >> 1)*74 + (j%2)*12
		var u := x + foulee*(1 if j%2 else -1)
		ligne(x,96,u,sol,poil.darkened(0.3) if j%2 else poil,12)
	disque(-36,84,36,poil)
	disque(36,84,36,poil)
	disque(0,62,40,poil)
	ligne(62,78,98,10,poil,20)
	disque(106,4,16,poil)
	forme([112,-2,132,6,112,14],poil)
	disque(108,0,3,NUIT)
	ligne(-70,84,-92,120,poil,6)
	disque(-52,52,20,OR)
	forme([-18,-16,18,-16,26,40,-26,40],Color("7a2e2e"))
	disque(0,-30,15,TERRE)
	forme([-17,-34,-8,-52,14,-50,18,-32,0,-40],BLANC)
	ligne(14,0,46,-34,NUIT,5)
	forme([46,-34,62,-58,52,-28],BLANC)
	repere()

func hebron() -> void:
	personnage(968, OLIVE, TERRE, BLANC, Vector2(-40,-100), 0.92)
	personnage(872, PETROLE, Color("c98d5e"), BLANC, Vector2(-44,-100), 0.96)
	personnage(770, Color("8b5e41"), TERRE, BLANC, Vector2(-84,-250))
	repere()
	couronne(650,300,72)
	for i in 3:
		draw_arc(Vector2(686,278),58+15*i+4*sin(temps*2),0,TAU,55,Color("ffe48a98"),2,true)

func rempart() -> void:
	var pierre := Color("c9a27a")
	var t := cible()
	draw_set_transform(t)
	panneau(-19,8,38,60,ENCRE)
	ligne(-19,22,-44,2,TERRE,9)
	draw_arc(Vector2(-46,10),30,-1.2,1.2,18,NUIT,3,true)
	disque(0,-6,16,TERRE)
	forme([-17,-8,-12,-26,12,-28,19,-8],OR)
	disque(-6,-4,3,NUIT)
	repere()
	bouclier(t + Vector2(0, 8 + 86*(1.0-garde())), 0.52)
	panneau(820,292,460,249,pierre)
	for i in 8:
		panneau(820+i*66,262,40,32,pierre)
		panneau(820+i*66,262,7,32,OCRE)
	panneau(820,292,16,249,OCRE)
	for i in 30:
		var x := 846 + (i*97)%400
		var y := 312 + (i*53)%210
		ligne(x,y,x+26+i%3*9,y,OCRE,2)
	panneau(1120,180,160,112,pierre)
	panneau(1120,180,14,112,OCRE)
	for i in 3:
		panneau(1120+i*60,156,36,26,pierre)
	forme([1010,541,1010,430,1040,398,1070,430,1070,541],NUIT)

func arche() -> void:
	ligne(676,468,968,468,TERRE,9)
	personnage(700, BLANC, TERRE, BRUME, Vector2(-20,-74), 0.84)
	personnage(950, BLANC, Color("c98d5e"), BRUME, Vector2(-30,-74), 0.84)
	repere()
	panneau(742,392,160,84,OR)
	panneau(742,392,160,84,Color("ba613c33"))
	panneau(750,402,144,64,OR)
	panneau(732,378,180,16,OCRE)
	for s in [-1,1]:
		draw_set_transform(Vector2(822,378),0,Vector2(s,1))
		forme([8,0,12,-34,30,-70,64,-58,44,-32,70,-30,48,-8,40,0],OR)
		disque(14,-38,9,OR)
	repere()
	for i in 4:
		draw_arc(Vector2(822,360),96+20*i+5*sin(temps*2+i),PI,TAU,48,Color("ffe48a70"),2,true)

func poteau() -> void:
	forme([630,541,742,452,950,444,1070,541],Color("46584a"))
	var bois := Color("5a3a26")
	ligne(858,250,858,452,bois,24)
	disque(858,236,27,bois)
	draw_arc(Vector2(858,208),30,0.25,PI-0.25,20,OR,5,true)
	for i in 4:
		ligne(846,290+i*38,870,290+i*38,OR,3)
	ligne(858,270,822+6*sin(temps*2),322,Color("9c4a5a"),4)
	ligne(858,270,896+6*sin(temps*2+1),330,BLANC,4)
	panneau(752,424,70,30,BRUME)
	panneau(760,410,54,16,OCRE)
	for i in 4:
		disque(787+9*sin(temps+i),396-i*24-fmod(temps*14,24),10+i*3,Color("fff3d440"))
	personnage(700, Color("8b5e41"), TERRE, NUIT, Vector2(-40,-96), 0.7)
	personnage(1010, OLIVE, Color("c98d5e"), BLANC, Vector2(-44,-110), 0.72)
	personnage(1080, PETROLE, TERRE, NUIT, Vector2(-40,-96), 0.66)
	repere()

func toit() -> void:
	disque(1090,186,34,BLANC)
	disque(1104,178,32,Color("6b4a6e"))
	var mur := Color("caa07c")
	panneau(730,404,360,137,mur)
	panneau(730,404,18,137,OCRE)
	panneau(718,390,384,16,BRUME)
	for i in 4:
		panneau(778+i*82,446,24,40,OR if i%2 else NUIT)
	panneau(960,250,150,142,mur.darkened(0.12))
	panneau(948,238,174,14,BRUME)
	panneau(1010,300,26,44,OR)
	draw_set_transform(Vector2(980,386),0,Vector2(1,0.3))
	disque(0,0,44,Color("80ebcbcc"))
	repere()
	personnage(860, Color("d9c7a8"), Color("c98d5e"), BLANC, Vector2(-30,-60), 0.5, 390)
	forme([36,-244,56,-60,26,-190],BLANC)
	repere()
	# Parapet du palais, au premier plan.
	panneau(0,540,470,20,BRUME)
	for i in 6:
		panneau(8+i*80,520,46,22,BRUME)

func nathan() -> void:
	mouton(690,538)
	personnage(820, Color("6b5a45"), TERRE, BLANC, Vector2(-96,-206))
	forme([-22,-212,2,-196,-6,-150,-20,-176],BLANC)
	ligne(56,-250,70,0,NUIT,8)
	repere()

func joab() -> void:
	# Le chêne de la forêt d’Éphraïm.
	forme([1040,541,1058,330,1010,250,1040,240,1076,300,1090,214,1118,222,1108,318,1160,262,1180,280,1122,360,1136,541],ENCRE)
	for j in 14:
		var x := 960 + j*19.0
		var y := 232.0 - 46*sin(j*0.24) - 12*sin(j*2.7)
		disque(x,y,40+12*sin(j*1.9),Color("3b5140"))
		disque(x-3,y+9,38+12*sin(j*1.9),ENCRE)
	for i in 7:
		var x := 930 + i*44
		ligne(x,330-(i*37)%40,x,470,NUIT,4)
		forme([x,306-(i*37)%40,x+7,332-(i*37)%40,x-7,332-(i*37)%40],BLANC)
	personnage(800, Color("5a2f2a"), TERRE, OR, Vector2(-62,-150))
	panneau(-20,-150,56,12,OR)
	ligne(-62,-300,-62,0,NUIT,6)
	forme([-62,-330,-52,-298,-72,-298],BLANC)
	repere()

func porte() -> void:
	var mur := Color("9a7a66")
	panneau(700,236,112,305,mur)
	panneau(948,236,112,305,mur)
	panneau(700,216,360,66,mur)
	panneau(700,236,16,305,OCRE)
	for i in 6:
		panneau(700+i*64,196,40,22,mur)
	forme([812,541,812,372,846,318,914,318,948,372,948,541],NUIT)
	forme([836,541,850,420,910,420,924,541],Color("e6ad7640"))
	# Le messager, un genou à terre.
	forme([584,541,600,470,640,462,660,541],Color("8b5e41"))
	disque(622,442,21,TERRE)
	forme([604,440,612,420,640,424,642,446,626,432],NUIT)
	ligne(606,480,560,500,TERRE,11)
	for i in 4:
		var x := fmod(880.0+170*i+temps*26,1500)-110
		var y := 150.0 + i*17 + 5*sin(temps+i)
		var aile := -7 * sin(temps*5 + i)
		ligne(x,y,x-11,y+aile,NUIT,3)
		ligne(x,y,x+12,y+aile,NUIT,3)

func salomon() -> void:
	var marbre_clair := Color("f1dcb6")
	panneau(880,496,330,45,BRUME)
	panneau(900,470,290,28,marbre_clair)
	panneau(930,300,230,172,marbre_clair)
	panneau(930,300,18,172,BRUME)
	forme([914,300,1045,236,1176,300],BRUME)
	panneau(1010,366,70,106,NUIT)
	for x in [956,1134]:
		ligne(x,318,x,472,OR,18)
		disque(x,312,15,OR)
	personnage(790, Color("3f6f8f"), Color("c98d5e"), NUIT, Vector2(-76,-140), 0.92)
	couronne(-16,-262,46)
	panneau(-116,-158,56,34,BLANC)
	ligne(-116,-158,-116,-124,OCRE,6)
	ligne(-60,-158,-60,-124,OCRE,6)
	for i in 3:
		ligne(-106,-150+i*9,-70,-150+i*9,BRUME,2)
	repere()

func final() -> void:
	harpe()
	couronne(772,246,70)
	for i in 4:
		draw_arc(Vector2(807,226),70+22*i+5*sin(temps*2+i),0,TAU,60,Color("ffe48a80"),2,true)
	var f := fin()
	panneau(0,104,1280,70,Color("0d1925cc"))
	texte(f[1],0,152,40,OR,1280)

func scene() -> void:
	match String(ch().scene):
		"lion": troupeau()
		"samuel": samuel()
		"harpe": harpe()
		"geant": geant()
		"epee":
			# Épée plantée au lieu du duel.
			forme([808,324,844,324,837,500,826,539,814,500],BLANC)
			ligne(826,258,826,330,ENCRE,18)
			ligne(782,329,870,329,OR,14)
			disque(826,258,15,OR)
		"lance": lance_de_saul()
		"grotte": grotte()
		"abigail": abigail()
		"pillard": pillard()
		"hebron": hebron()
		"rempart": rempart()
		"arche": arche()
		"poteau": poteau()
		"toit": toit()
		"nathan": nathan()
		"joab": joab()
		"porte": porte()
		"salomon": salomon()
		"fin": final()

# Réduit le corps du texte quand la phrase dépasse la largeur disponible.
func texte_ajuste(s: String, x: int, y: int, taille: int, couleur: Color, largeur: float, centre := false) -> void:
	var police := ThemeDB.fallback_font
	while taille > 14 and police.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,taille).x > largeur:
		taille -= 1
	draw_string(police,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_CENTER if centre else HORIZONTAL_ALIGNMENT_LEFT,largeur if centre else -1.0,taille,couleur)

func hud() -> void:
	var c := ch()
	var acte := int(c.acte)
	panneau(0,0,1280,96,ENCRE)
	forme([55,24,71,48,55,72,39,48],OR)
	forme([55,37,62,48,55,59,48,48],ENCRE)
	texte("DAVID",91,45,28,BLANC)
	texte("L’ É L U",92,70,17,OR)
	# Une pastille par chapitre de l’acte en cours.
	var rang := 0
	var total := 0
	for i in CHAPITRES.size():
		if int(CHAPITRES[i].acte) == acte and ouvert(i) and CHAPITRES[i].genre != Genre.FIN:
			if i <= chapitre:
				rang += 1
			total += 1
	texte(ACTES[acte-1].to_upper(),221,40,16,OR)
	var pas_pastille := 168.0 / maxi(total,1)
	for i in total:
		panneau(221+i*pas_pastille,52,pas_pastille-8,6,OR if i < rang else PETROLE)
	texte_ajuste(c.titre,420,62,38,BLANC,460)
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
	if phase in [Phase.RECIT,Phase.ECHEC,Phase.ISSUE,Phase.FIN]:
		var accroche := message
		var suite := "Tes récompenses sont conservées."
		var bouton := "Réessayer"
		match phase:
			Phase.RECIT:
				accroche = c.voix
				suite = c.consigne
				bouton = c.bouton
			Phase.ISSUE:
				suite = "Ta foi grandit." if gain > 0 else ("Ta foi vacille." if gain < 0 else "Ta foi demeure.")
				bouton = "Continuer"
			Phase.FIN:
				accroche = fin()[2]
				suite = "Foi %d  ·  %d partie%s achevée%s" % [GameState.faith, GameState.parties + 1, "s" if GameState.parties else "", "s" if GameState.parties else ""]
				bouton = "Nouvelle partie"
		texte_ajuste(accroche,40,637,25,BLANC,880)
		texte_ajuste(suite,40,682,23,OR,880)
		panneau(958,607,280,86,OR)
		texte_ajuste(bouton,958,659,28,NUIT,280,true)
		if chapitre == 0 and phase == Phase.RECIT:
			texte("Touche l’écran ou appuie sur Espace",0,169,24,NUIT,1280)
		return
	if genre() == Genre.CHOIX:
		for i in 2:
			var x := 40 + i*620
			panneau(x,604,580,92,OR)
			panneau(x+6,610,568,80,NUIT)
			texte_ajuste(("←   " if i == 0 else "") + String(c.options[i].texte) + ("   →" if i == 1 else ""),x+20,660,28,BLANC,540,true)
	elif genre() == Genre.MESURE:
		var requis := int(c.notes)
		texte_ajuste(c.invite,160,630,28,BLANC,960,true)
		ligne(420,671,860,671,OLIVE,12)
		ligne(640-marge(),671,640+marge(),671,TURQUOISE,14)
		disque(640+ecart(),671,17,OR)
		for i in requis:
			disque(1010+i*44,672,12,OR if i < notes else PETROLE)
	else:
		texte("Fronde",40,665,28)
		for i in 5:
			disque(200+i*42,656,13,OR if i < pierres else PETROLE)
		var consigne: String = c.get("attente","Attends que le bouclier baisse") if garde() > 0.48 else "Tire quand le viseur devient vert"
		if touches > 1 and garde() <= 0.48:
			consigne = "Encore %d pierres au but" % touches
		texte_ajuste(consigne,404,661,28,BLANC,560,true)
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
			var amplitude := float(c.amplitude)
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
		texte_ajuste(message,471,237,26,BLANC,338,true)

func _draw() -> void:
	decor()
	var nuit := float(ch().get("nuit", 0.0))
	if nuit > 0:
		panneau(0,96,1280,484,Color(NUIT, nuit))
	if ch().scene == "toit":
		toit()
	berger()
	if ch().scene != "toit":
		scene()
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
