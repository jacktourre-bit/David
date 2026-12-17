extends Node3D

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
		"limite": 14.0, "depart": Vector2(1010, 441), "vitesse": 33.0, "onde": 7.0, "rythme": 7.0,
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
		"limite": 17.0, "depart": Vector2(990, 181), "vitesse": 13.0, "onde": 4.0, "rythme": 4.0,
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

	{"acte": 4, "titre": "Le toit du palais", "scene": "toit", "genre": Genre.CHOIX, "nuit": 0.55, "cle": "bethsabee",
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
var monde: Node3D
var hud: Control
var timbres := {}

func _ready() -> void:
	monde = preload("res://monde.gd").new()
	monde.jeu = self
	add_child(monde)
	var calque := CanvasLayer.new()
	add_child(calque)
	hud = preload("res://hud.gd").new()
	hud.jeu = self
	calque.add_child(hud)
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
	monde.preparer()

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
	monde.actualiser(delta)
	hud.queue_redraw()

func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT]:
		if phase in [Phase.ACTION, Phase.TRAJET]:
			pause = true
			hud.queue_redraw()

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
	hud.queue_redraw()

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
