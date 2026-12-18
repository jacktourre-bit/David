extends RefCounted

const Plan = preload("res://bethleem/plan.gd")
const NOMS := {"troupeau":"Les brebis", "puits":"Le puits", "lion":"Le lion"}
const CONSEILS := {
	"troupeau":"Contourne le puits, puis rejoins les brebis. Touche « Compter les brebis » près de l’enclos.",
	"lion":"À moins de 14 m, maintiens la fronde, glisse le viseur sur le lion puis relâche. Touche-le deux fois en un assaut.",
	"isai":"Approche-toi de ton père et parle-lui pour savoir où poursuivre ton chemin.",
	"samuel":"Cherche Samuel au fond de la pièce et parle-lui. Les deux réponses font avancer le récit.",
	"voisine":"Parle à Noémi et accepte de porter sa galette en choisissant la première réponse.",
	"eliab":"Parle à Éliab et choisis la première réponse pour lui donner la galette.",
	"puits":"Approche-toi du bord du puits et touche « Remplir la cruche ». Retourne ensuite voir Ner."
}

static func destination(jeu: Node, cible: String) -> Dictionary:
	var lieu := ""
	var but := Plan.PUITS
	var nom: String = NOMS.get(cible, "")
	var aide: String = CONSEILS.get(cible, "")
	var dort := false
	if cible in jeu.personnes:
		var p: Node3D = jeu.personnes[cible]
		nom = p.prenom
		lieu = p.logis if p.dedans else ""
		but = p.position
		dort = p.activite == "Sommeil"
		if cible == "potier":
			aide = "Parle à Ner et choisis la première réponse pour " + ("lui remettre la cruche." if jeu.quetes.etapes.eau == 2 else "accepter sa demande.")
	elif cible == "troupeau":
		but = Plan.TROUPEAU
	elif cible == "lion":
		but = jeu.paturage.lion.position
	var etape := nom
	if lieu != jeu.zone:
		if jeu.zone != "":
			but = Plan.CENTRES[jeu.zone] + Vector3.BACK*5
			etape = "Sortie"
			aide = "Rejoins la porte et touche « Sortir ». " + aide
		else:
			but = Plan.PORTES[lieu]
			etape = jeu.LIEUX[lieu]
			aide = "Touche « Entrer » à la porte. " + aide
	if dort:
		aide = nom + " dort. Attends 8 h puis rouvre le guide pour retrouver sa position du matin."
	var v: Vector3 = but - jeu.joueur.position
	var cap := atan2(v.x,-v.z)
	var sens: String = ["nord","nord-est","est","sud-est","sud","sud-ouest","ouest","nord-ouest"][posmod(roundi(cap*4/PI),8)]
	var distance := roundi(v.length())
	var direction := "À proximité" if distance < 3 else "%d m vers le %s" % [distance,sens]
	return {"nom":nom,"etape":etape,"direction":direction,"aide":aide,"angle":-cap,"dort":dort,"but":but}

static func dessiner(ui: Control, jeu: Node) -> void:
	var liste: Array = jeu.quetes.journal()
	var principal := 3 if liste.size() == 4 else 0
	ui.draw_rect(Rect2(0,0,1280,720),Color("071720aa"))
	ui.panneau(Rect2(66,30,1148,660),Color("10252bfa"),ui.OR)
	ui.texte("Où aller ?",112,108,44,ui.OR)
	ui.texte(jeu.horloge.cadran(),822,99,26,ui.PALE)
	ui.bouton("fermer",Rect2(984,56,182,72),"Fermer")
	for i in 3:
		var index: int = [principal,1,2][i]
		var titre: String = liste[index].titre
		ui.bouton("voir/"+str(index), Rect2(110+i*358,151,341,78),titre,index==jeu.consulte,25)
	var q: Dictionary = liste[jeu.consulte]
	if q.cible == "":
		ui.texte("Étape terminée",115,321,36,ui.VERT)
		var fin := "Tu as atteint la fin du récit jouable à Bethléem. La suite est en construction. Tu peux encore explorer le village et terminer les quêtes de Noémi et de Ner."
		if liste[1].cible == "" and liste[2].cible == "":
			fin = "Tu as terminé toutes les quêtes de cette version. Ta progression est conservée. Le récit en dix-huit chapitres reste accessible depuis l’accueil."
		ui.draw_multiline_string(ui.police,Vector2(115,390),fin if jeu.consulte == principal else q.texte + " Consulte les autres onglets pour poursuivre.",HORIZONTAL_ALIGNMENT_LEFT,990,28,5,ui.IVOIRE)
		ui.bouton("journal",Rect2(116,560,400,82),"Ouvrir le journal",true)
		return
	var d := destination(jeu,q.cible)
	ui.texte(q.texte,115,293,28,ui.IVOIRE)
	ui.panneau(Rect2(112,322,1050,85),Color("254349"))
	ui.losange(Vector2(148,364),12,ui.OR)
	ui.texte(d.etape,179,374,27,ui.OR)
	ui.texte(d.direction,695,374,26,ui.VERT,435)
	ui.draw_multiline_string(ui.police,Vector2(116,456),d.aide,HORIZONTAL_ALIGNMENT_LEFT,1024,24,3,ui.IVOIRE)
	ui.bouton("orienter",Rect2(112,563,536,84),"Attendre 8 h" if d.dort else "Me tourner vers l’objectif",true)
	ui.texte("Distance à vol d’oiseau",704,598,22,ui.PALE)
	ui.texte("Contourne les obstacles.",704,629,22,ui.PALE)
