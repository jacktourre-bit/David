extends Control

const ENCRE := Color("10252b")
const IVOIRE := Color("fff3db")
const OR := Color("ffd481")
const PALE := Color("c2d4d0")
const FOND := Color("10252be8")
const TITRE = preload("res://bethleem/interface/Cinzel.ttf")
var police := ThemeDB.fallback_font
var boutons: Dictionary = {}

func panneau(rect: Rect2, fond: Color = FOND, bord: Color = Color.TRANSPARENT, rayon := 12) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = fond
	style.border_color = bord
	style.set_border_width_all(2)
	style.set_corner_radius_all(rayon)
	draw_style_box(style, rect)

func texte(valeur: String, x: float, y: float, taille := 24, couleur := IVOIRE, largeur := -1.0, fonte := police) -> void:
	var alignement := HORIZONTAL_ALIGNMENT_CENTER if largeur > 0 else HORIZONTAL_ALIGNMENT_LEFT
	draw_string(fonte, Vector2(x, y), valeur, alignement, largeur, taille, couleur)

func bouton(cle: String, rect: Rect2, valeur: String, plein := false, taille := 24) -> void:
	boutons[cle] = rect
	panneau(rect, OR if plein else FOND, OR if plein else Color("94ada98c"))
	texte(valeur, rect.position.x, rect.get_center().y + taille * 0.34, taille, ENCRE if plein else IVOIRE, rect.size.x)

func toucher(e: InputEvent) -> String:
	if (e is InputEventScreenTouch or (e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT)) and e.pressed:
		for cle in boutons:
			if boutons[cle].has_point(e.position):
				return cle
	return ""

func losange(p: Vector2, r: float, couleur: Color) -> void:
	draw_colored_polygon([p + Vector2.UP*r, p + Vector2.RIGHT*r, p + Vector2.DOWN*r, p + Vector2.LEFT*r], couleur)
