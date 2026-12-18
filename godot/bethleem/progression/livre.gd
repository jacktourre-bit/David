extends RefCounted

const Talents := preload("res://bethleem/progression/talents.gd")
const NOMS := {
	"pas": "Pas du berger",
	"attention": "Œil du frondeur",
	"guide": "Sens de l’orientation",
}
const EFFETS := {
	"pas": "Dehors, tu te déplaces 15 % plus vite.",
	"attention": "Le lion ralentit davantage quand tu vises.",
	"guide": "Un repère indique ton objectif dans le monde.",
}
const TEINTES := {
	"pas": Color("ffab86"),
	"attention": Color("83ddae"),
	"guide": Color("d2b6ff"),
}

static func dessiner(ui: Control, jeu: Node) -> void:
	var solde: int = jeu.talents.points(jeu.quetes.etapes)
	var libelle := "%d point%s" % [solde, "s" if solde > 1 else ""]
	ui.draw_rect(Rect2(0, 0, 1280, 720), Color("081622ab"))
	ui.panneau(Rect2(112, 31, 1056, 658), ui.FOND, Color("d7b77b"))
	ui.texte("Talents du berger", 152, 108, 44, ui.OR)
	ui.losange(Vector2(747, 92), 11, ui.OR)
	ui.texte(libelle, 775, 101, 27, ui.OR)
	ui.bouton("fermer", Rect2(951, 54, 174, 76), "Fermer")
	for i in Talents.IDS.size():
		var id: String = Talents.IDS[i]
		var y := 218 + i * 150
		ui.panneau(Rect2(154, y - 67, 970, 134), Color("264044"))
		_embleme(ui, id, Vector2(225, y))
		ui.texte(NOMS[id], 296, y - 7, 29, TEINTES[id])
		ui.texte(EFFETS[id], 296, y + 34, 23)
		if jeu.talents.acquis(id):
			ui.losange(Vector2(930, y), 10, TEINTES[id])
			ui.texte("Acquis", 948, y + 9, 25, TEINTES[id])
		elif solde > 0:
			ui.bouton("apprendre/" + id, Rect2(875, y - 42, 236, 84), "Apprendre", true, 26)
		else:
			ui.texte("1 point requis", 875, y + 8, 23, ui.PALE, 236)
	var aide := "Chaque quête terminée rapporte un point. Chaque talent coûte un point."
	if jeu.talents.donnees().size() == Talents.IDS.size():
		aide = "Tu maîtrises tous les talents du berger."
	ui.texte(aide, 154, 649, 22, ui.PALE)

static func _embleme(ui: Control, id: String, centre: Vector2) -> void:
	var teinte: Color = TEINTES[id]
	ui.draw_set_transform(centre)
	ui.draw_circle(Vector2.ZERO, 44, ui.ENCRE)
	ui.draw_arc(Vector2.ZERO, 43, 0, TAU, 56, teinte, 2, true)
	match id:
		"pas":
			# Deux empreintes de sandales, talons séparés des semelles.
			for sens in [-1, 1]:
				ui.draw_set_transform(centre + Vector2(12, -9) * sens, 0.18 * sens)
				ui.draw_line(Vector2(0, -13), Vector2(0, -2), teinte, 12, true)
				ui.draw_circle(Vector2(0, -13), 7, teinte)
				ui.draw_circle(Vector2(0, 10), 5, teinte)
		"attention":
			for sens in [-1, 1]:
				ui.draw_arc(Vector2(0, 18 * sens), 33, -2.54 * sens, -0.60 * sens, 32, teinte, 3, true)
			ui.draw_circle(Vector2.ZERO, 8, teinte)
			ui.draw_circle(Vector2(2, -2), 3, ui.ENCRE)
		"guide":
			ui.draw_arc(Vector2.ZERO, 23, 0, TAU, 48, teinte, 2, true)
			ui.draw_set_transform(centre, 0.58, Vector2(1, 2.7))
			ui.losange(Vector2.ZERO, 11, teinte)
			ui.losange(Vector2.ZERO, 4, ui.ENCRE)
	ui.draw_set_transform(Vector2.ZERO)
