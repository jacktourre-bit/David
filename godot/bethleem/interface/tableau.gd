extends "res://bethleem/interface/graphisme.gd"

const Plan = preload("res://bethleem/plan.gd")
const CARTE := Vector2(114, 118)
const VERT := Color("78e1be")
var jeu: Node
var etiquettes: Array[Rect2] = []

func _draw() -> void:
	boutons.clear()
	etiquettes.clear()
	if not jeu:
		return
	match jeu.page:
		"journal": _journal()
		"guide": jeu.Guide.dessiner(self, jeu)
		"talents": preload("res://bethleem/progression/livre.gd").dessiner(self, jeu)
		"onction":
			panneau(Rect2(290,596,700,82))
			texte("Samuel donne l’onction à David   ·   1 Samuel 16",290,647,25,OR,700)
		"pause": _pause()
		"portrait":
			bouton("fermer", Rect2(1055,30,192,78), "Fermer")
			bouton("cadre", Rect2(32,30,229,78), "En pied" if jeu.portrait.proche else "Visage", true)
			panneau(Rect2(381,630,518,62))
			texte("Glisse pour tourner David",381,670,24,IVOIRE,518)
		"dialogue": _dialogue()
		_: _aventure()
	if jeu.attente > 0.0:
		draw_rect(Rect2(0, 0, 1280, 720), Color(0.06, 0.08, 0.08, sin(jeu.attente * PI / 0.45)))

func _aventure() -> void:
	if jeu.visee.active:
		_visee()
		return
	var dehors: bool = jeu.zone == ""
	var lieu := "Bethléem"
	var position_david: Vector3 = jeu.joueur.position
	if not dehors:
		lieu = jeu.LIEUX[jeu.zone]
	elif position_david.z < -11:
		lieu = "Les pâturages"
	elif position_david.distance_to(Plan.PUITS) < 6:
		lieu = "Place du puits"
	var quete: Dictionary = jeu.quetes.journal()[jeu.suivi]
	var x := 222 if dehors else 28
	panneau(Rect2(x, 22, 584, 84))
	texte(lieu, x+18, 56, 27, OR)
	texte(jeu.horloge.cadran(), x+474, 56, 26, IVOIRE)
	texte(quete.texte, x+18, 89, 22, IVOIRE)
	bouton("guide", Rect2(816, 22, 128, 76), "Guide")
	bouton("journal", Rect2(954, 22, 151, 76), "Journal")
	bouton("pause", Rect2(1115, 22, 136, 76), "Menu")
	if dehors:
		_carte(quete.cible)
		for id in Plan.PORTES:
			if position_david.distance_to(Plan.PORTES[id]) < 8:
				_etiquette(Plan.PORTES[id] + Vector3.UP*2.7, jeu.LIEUX[id], PALE)
	for id in jeu.personnes:
		var p: Node3D = jeu.personnes[id]
		if p.position.distance_to(position_david) < 9:
			_etiquette(p.position + Vector3.UP * (1.55 if id == "enfant" else 2.03), p.prenom, OR if quete.cible == id else IVOIRE)
	if jeu.talents.acquis("guide"):
		_guider(quete.cible)
	var y := 569
	for cle in jeu.actions:
		bouton(cle, Rect2(944, y, 292, 92), jeu.actions[cle], y == 569, 25)
		y -= 103
	if jeu.delai > 0.0:
		var largeur := minf(660, police.get_string_size(jeu.message, HORIZONTAL_ALIGNMENT_LEFT, -1, 23).x+46)
		panneau(Rect2(603-largeur/2, 592, largeur, 70))
		texte(jeu.message, 603-largeur/2, 635, 23, OR, largeur)
	elif not dehors:
		bouton("nord", Rect2(418, 602, 444, 68), "Regarder vers la pièce", false, 23)

func _etiquette(point: Vector3, nom: String, couleur: Color) -> void:
	var camera: Camera3D = jeu.joueur.camera
	if camera.is_position_behind(point):
		return
	var p := camera.unproject_position(point)
	var l := police.get_string_size(nom, HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x + 28
	var rect := Rect2(p - Vector2(l/2, 38), Vector2(l, 38))
	for autre in etiquettes:
		if rect.intersects(autre):
			rect.position.y = autre.position.y - 42
	if not Rect2(8, 110, 1264, 420).encloses(rect) or rect.intersects(Rect2(0, 0, 220, 220)):
		return
	etiquettes.append(rect)
	panneau(rect, Color("0d252bc9"))
	texte(nom, rect.position.x, rect.position.y + 26, 21, couleur, l)

func _point(p: Vector3) -> Vector2:
	return CARTE + Vector2(p.x, p.z).limit_length(31) * 2.64

func _carte(cible: String) -> void:
	boutons["nord"] = Rect2(18, 18, 190, 190)
	draw_circle(CARTE, 93, FOND)
	draw_arc(CARTE, 92, 0, TAU, 96, Color("f6ce85a6"), 2, true)
	for obstacle: Rect2 in jeu.village.obstacles:
		if obstacle.size.length() < 12 and obstacle.get_center().length() < 27:
			draw_rect(Rect2(CARTE + obstacle.position*2.64, obstacle.size*2.64), Color("9b8767"))
	draw_circle(CARTE, 5, Color("87dff9"))
	for porte: Vector3 in Plan.PORTES.values():
		draw_rect(Rect2(_point(porte)-Vector2(3,3), Vector2(6,6)), IVOIRE)
	var objectif := Vector3.INF
	match cible:
		"troupeau": objectif = Plan.TROUPEAU
		"lion": objectif = jeu.paturage.lion.position
		"puits": objectif = Plan.PUITS
	for id in jeu.personnes:
		var personne: Node3D = jeu.personnes[id]
		var point: Vector3 = Plan.PORTES[personne.logis] if personne.dedans else personne.position
		if cible == id:
			objectif = point
		if not personne.dedans:
			draw_circle(_point(point), 3.5, VERT)
	if objectif.is_finite():
		losange(_point(objectif), 9, OR)
		losange(_point(objectif), 3, ENCRE)
	var ici := _point(jeu.joueur.position)
	var cap := Vector2.UP.rotated(-jeu.joueur.angle)
	draw_colored_polygon([ici+cap*13, ici+cap.rotated(2.4)*10, ici, ici+cap.rotated(-2.4)*10], IVOIRE)
	texte("N", CARTE.x-8, 40, 18, OR)

func _dialogue() -> void:
	var personne: Node3D = jeu.personnes[jeu.interlocuteur]
	var reponses: Array = jeu.entretien.choix
	panneau(Rect2(120, 346, 1040, 350), Color("10252bfa"), Color("d8bb7e"))
	texte(personne.prenom + "   ·   " + personne.metier, 155, 394, 30, OR)
	texte(jeu.horloge.cadran(), 1015, 394, 24, PALE)
	draw_multiline_string(police, Vector2(155, 441), jeu.entretien.texte, HORIZONTAL_ALIGNMENT_LEFT, 962, 26, 3, IVOIRE)
	if reponses.is_empty():
		bouton("fermer", Rect2(155, 578, 968, 83), "Continuer", true, 26)
	else:
		for i in reponses.size():
			bouton("reponse/" + str(i), Rect2(155, 514 + i*82, 968, 73), reponses[i], i == 0, 25)

func _journal() -> void:
	draw_rect(Rect2(0,0,1280,720), Color("081622ab"))
	panneau(Rect2(112, 31, 1056, 658), FOND, Color("d7b77b"))
	texte("Journal", 151, 105, 46, OR)
	bouton("talents", Rect2(420,58,265,68), "Talents   ·   %d" % jeu.talents.points(jeu.quetes.etapes), jeu.talents.points(jeu.quetes.etapes)>0)
	texte("Foi   " + str(jeu.quetes.foi), 770, 98, 25, OR)
	bouton("fermer", Rect2(951, 58, 174, 66), "Fermer")
	var liste: Array = jeu.quetes.journal()
	for i in liste.size():
		var y := 143 + 114*i
		var finie: bool = liste[i].cible == ""
		panneau(Rect2(154, y, 970, 105), Color("264044"))
		texte(liste[i].titre, 180, y+39, 27, VERT if finie else OR)
		texte(liste[i].texte, 180, y+78, 22)
		if finie:
			texte("Terminée", 905, y+70, 23, VERT, 192)
		else:
			var actif: bool = jeu.suivi == i
			bouton("suivre/" + str(i), Rect2(905, y+15, 192, 76), "En cours" if actif else "Suivre", actif)
	losange(Vector2(169, 633), 10, OR)
	texte("Objectif sur la carte", 194, 641, 22)
	draw_circle(Vector2(490,633), 6, VERT)
	texte("Habitant", 512, 641, 22)
	texte("1 point par quête terminée", 740, 641, 22, OR)

func _pause() -> void:
	draw_rect(Rect2(0,0,1280,720), Color("081622ab"))
	panneau(Rect2(175, 45, 930, 630), FOND, Color("d7b77b"))
	texte("Bethléem", 224, 123, 44, OR)
	bouton("son", Rect2(520,73,270,78), "Son coupé" if jeu.son.muet else "Son activé")
	bouton("fermer", Rect2(825, 73, 232, 78), "Reprendre", true)
	texte("Glisse à gauche pour marcher et à droite pour regarder.", 224, 212, 25)
	texte("Touche la carte pour te tourner vers le nord.", 224, 253, 25)
	texte("ZQSD ou flèches   ·   J / L   tourner   ·   E   agir   ·   Tab   journal", 224, 301, 22, PALE)
	texte("Attendre à Bethléem", 224, 392, 29, OR)
	bouton("attendre/8", Rect2(224, 416, 265, 80), "Matin   08 h")
	bouton("attendre/18", Rect2(507, 416, 265, 80), "Soir   18 h")
	bouton("attendre/22", Rect2(790, 416, 267, 80), "Nuit   22 h")
	bouton("portrait", Rect2(224,547,265,81), "Voir David", true)
	bouton("accueil", Rect2(507, 547, 550, 81), "Sauvegarder et quitter")

func _visee() -> void:
	var p: Vector2 = jeu.visee.curseur
	for couleur in [ENCRE, IVOIRE]:
		var epaisseur := 6.0 if couleur == ENCRE else 2.5
		draw_arc(p, 20, 0, TAU, 48, couleur, epaisseur, true)
		for i in 4:
			var axe := Vector2.UP.rotated(i * PI/2)
			draw_line(p + axe*13, p + axe*31, couleur, epaisseur, true)
	draw_circle(p, 4, OR)
	panneau(Rect2(318, 24, 644, 62))
	texte("Glisse pour viser  ·  Relâche pour tirer" if jeu.visee.doigt != jeu.visee.CLAVIER else "Oriente avec les flèches  ·  Relâche pour tirer", 318, 64, 24, IVOIRE, 644)
	panneau(Rect2(482, 630, 316, 60))
	texte("Lion    %d / 2 impacts" % jeu.paturage.touches, 482, 670, 24, OR, 316)

func _guider(cible: String) -> void:
	if cible.is_empty():
		return
	var but: Vector3 = Plan.PUITS
	var lieu := ""
	if cible in jeu.personnes:
		var p: Node3D = jeu.personnes[cible]
		but = p.position
		lieu = p.logis if p.dedans else ""
	elif cible == "troupeau":
		but = Plan.TROUPEAU
	elif cible == "lion":
		but = jeu.paturage.lion.position
	if lieu != jeu.zone:
		but = Plan.PORTES[lieu] if jeu.zone == "" else Plan.CENTRES[jeu.zone] + Vector3.BACK*5
	var distance: float = jeu.joueur.position.distance_to(but)
	if distance < 2.7:
		return
	var direction: Vector3 = (but - jeu.joueur.position).rotated(Vector3.UP,-jeu.joueur.angle)
	var angle := atan2(direction.x,-direction.z)
	var x := 640 + clampf(angle * 300,-360,360)
	panneau(Rect2(x-68,120,136,54))
	texte("%d m" % roundi(distance),x-30,156,22,OR,90)
	var centre := Vector2(x-40,147)
	var axe := Vector2.UP.rotated(angle)
	draw_colored_polygon([centre+axe*15,centre+axe.rotated(2.4)*12,centre+axe.rotated(-2.4)*12],OR)
