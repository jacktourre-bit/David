extends Node2D

# Le disque peut aussi apparaître sous le pouce, à gauche de l’écran.
const REPOS := Vector2(154, 558)
const COURSE := 72.0
const ZONE_MORTE := 8.0
const OR := Color("ffd481")
const IVOIRE := Color("fff3db")
const ENCRE := Color("10252b")

var direction := Vector2.ZERO
var _centre := REPOS
var _decalage := Vector2.ZERO

func prendre(point: Vector2) -> void:
	_centre = REPOS if point.distance_to(REPOS) <= 100.0 else point
	glisser(point)

func glisser(point: Vector2) -> void:
	_decalage = (point - _centre).limit_length(COURSE)
	var force := inverse_lerp(ZONE_MORTE, COURSE, _decalage.length())
	direction = _decalage.normalized() * maxf(0.0, force)
	queue_redraw()

func lacher() -> void:
	_centre = REPOS
	glisser(REPOS)

func _draw() -> void:
	draw_circle(_centre, 94.0, Color(ENCRE, 0.38), true, -1.0, true)
	draw_circle(_centre, 93.0, Color(OR, 0.82), false, 2.0, true)
	draw_circle(_centre, 85.0, Color(IVOIRE, 0.23), false, 1.0, true)
	for i in 4:
		var axe := Vector2.UP.rotated(i * PI / 2)
		var pointe := _centre + axe * 77
		var base := pointe - axe * 7
		var cote := axe.orthogonal() * 10
		var couleur := OR if direction.dot(axe) > 0.45 else Color(IVOIRE, 0.72)
		draw_polyline(PackedVector2Array([base - cote, pointe, base + cote]), couleur, 3.0, true)
	var bouton := _centre + _decalage
	draw_circle(bouton + Vector2(0, 3), 34.0, Color(ENCRE, 0.28), true, -1.0, true)
	draw_circle(bouton, 32.0, Color(IVOIRE, 0.83), true, -1.0, true)
	draw_circle(bouton, 31.0, OR, false, 2.5, true)
	var x := Vector2(7, 0)
	var y := Vector2(0, 11)
	draw_colored_polygon(PackedVector2Array([bouton - y, bouton + x, bouton + y, bouton - x]), Color("ba853e"))
