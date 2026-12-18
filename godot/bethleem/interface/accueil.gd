extends "res://bethleem/interface/graphisme.gd"

const Sauvegarde = preload("res://bethleem/sauvegarde.gd")
var reprise := Sauvegarde.lire()
var selection := 0
var ouverture := false

func _input(e: InputEvent) -> void:
	if ouverture:
		return
	var choix := toucher(e)
	if e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_DOWN, KEY_UP, KEY_TAB:
				selection = 1 - selection
				queue_redraw()
			KEY_1: choix = "village"
			KEY_2: choix = "recit"
			KEY_ENTER, KEY_SPACE: choix = ["village", "recit"][selection]
	if choix != "":
		ouverture = true
		var chemin := "res://bethleem/bethleem.tscn" if choix == "village" else "res://vallee.tscn"
		get_tree().change_scene_to_file(chemin)

func _draw() -> void:
	_paysage()
	for i in 200:
		draw_rect(Rect2(i*4, 0, 4, 720), Color(0.028, 0.094, 0.127, 0.98 * smoothstep(805, 280, i*4)))
	draw_texture(preload("res://bethleem/interface/david.svg"), Vector2(90, 119))
	draw_line(Vector2(96, 279), Vector2(198, 279), OR, 2)
	draw_line(Vector2(431, 279), Vector2(540, 279), OR, 2)
	texte("L’ÉLU", 195, 296, 48, OR, 240)
	bouton("village", Rect2(85, 383, 472, 85), "Bethléem (monde ouvert)", selection == 0, 28)
	bouton("recit", Rect2(85, 490, 472, 85), "Récit en dix-huit chapitres", selection == 1, 28)
	if not reprise.is_empty():
		texte("Reprendre à Bethléem  ·  %02d h %02d" % [int(reprise.heure), int(reprise.heure * 60) % 60], 85, 623, 21, PALE, 472)

# Décor en aplats dessiné une seule fois, sans texture supplémentaire.
func _paysage() -> void:
	var hasard := RandomNumberGenerator.new()
	hasard.seed = 21
	for i in 100:
		var ciel := Color("236178").lerp(Color("ffb473"), smoothstep(0, 47, i))
		draw_rect(Rect2(0, i*8, 1280, 8), ciel)
	var soleil := Vector2(916, 210)
	for r in [250, 185, 130]:
		draw_circle(soleil, r, Color("ffdb7530"))
	draw_circle(soleil, 92, Color("ffeda4"))
	for i in 9:
		var p := Vector2(hasard.randf_range(600, 1170), hasard.randf_range(76, 182))
		var t := hasard.randf_range(5, 12)
		draw_polyline([p + Vector2(-t, -3), p, p + Vector2(t, -6)], ENCRE, 2, true)
	for i in 4:
		var points := PackedVector2Array([Vector2(0, 720)])
		for x in 17:
			points.append(Vector2(80*x, 265+i*66+sin(2.2*x+i)*21+hasard.randf_range(-42, 42)))
		points.append(Vector2(1280, 720))
		draw_colored_polygon(points, [Color("c28268"), Color("995f50"), Color("6b5750"), Color("414543")][i])
	for i in 3:
		for j in 9:
			var x := 660.0 + 74*j + hasard.randf_range(-28, 22)
			var y := 321.0 + absf(x - 1060) * 0.22 + 39*i + hasard.randf_range(-27, 24)
			var h := hasard.randf_range(50, 90)
			var teinte := Color("ffcf81").darkened(i * 0.13)
			draw_rect(Rect2(x, y, 65, h), teinte)
			draw_rect(Rect2(x + 65, y, 32, h), teinte.darkened(0.53))
			draw_rect(Rect2(x - 4, y - 4, 105, 6), IVOIRE.darkened(i * 0.12))
			draw_rect(Rect2(x + 12, y + 15, 12, 14), ENCRE)
			draw_rect(Rect2(x + 33, y + h - 36, 20, 36), ENCRE)
	draw_colored_polygon([Vector2(0, 384), Vector2(695, 435), Vector2(872, 497), Vector2(1280, 425), Vector2(1280, 720), Vector2(0, 720)], Color("927745"))
	draw_colored_polygon([Vector2(884, 490), Vector2(1002, 547), Vector2(665, 720), Vector2(1011, 720), Vector2(1072, 544), Vector2(913, 488)], Color("dfa65d"))
	for p in [Vector2(668, 538), Vector2(723, 526), Vector2(1210, 533), Vector2(1165, 554), Vector2(1270, 570)]:
		var h := hasard.randf_range(145, 300)
		draw_rect(Rect2(p.x-5, p.y - h/2, 10, h/2), ENCRE)
		draw_colored_polygon([p + Vector2(0,-h), p + Vector2(24,-h*0.47), p + Vector2(17,-32), p + Vector2(-16,-32), p + Vector2(-23,-h*0.55)], ENCRE)
	for i in 2:
		var points := PackedVector2Array([Vector2(0, 720)])
		for x in 41:
			points.append(Vector2(x*32, 492 + 89*i + 100*sin(x/5.0 + i) + hasard.randf_range(-12, 12)))
		points.append(Vector2(1280, 720))
		draw_colored_polygon(points, [Color("254340"), ENCRE][i])
