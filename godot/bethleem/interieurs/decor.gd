extends RefCounted

# Les motifs, pierres et vases d'une pièce forment un seul maillage.
# Le battant utilise son propre maillage pour pouvoir pivoter.
var repere := Transform3D.IDENTITY
var toile := false
var surface := SurfaceTool.new()


func _init() -> void:
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)


func poser(parent: Node3D, mat: Material) -> void:
	var instance := MeshInstance3D.new()
	surface.index()
	instance.mesh = surface.commit()
	instance.material_override = mat
	parent.add_child(instance)


func face(a: Vector3, b: Vector3, c: Vector3, d: Vector3, teinte: Color) -> void:
	var normale := (c - a).cross(b - a).normalized()
	surface.set_normal(repere.basis * normale)
	var cote := normale.abs().max_axis_index()
	var bois := teinte == Color("805033")
	var echelle := Vector2(3.2,0.45) if bois else Vector2.ONE * (1.0 if toile else 0.62)
	surface.set_color(teinte)
	for p: Vector3 in [a, b, c, a, c, d]:
		var uv := Vector2(p.x,p.y)
		if cote == Vector3.AXIS_X:
			uv = Vector2(p.z,p.y)
		elif cote == Vector3.AXIS_Y:
			uv = Vector2(p.x,p.z)
		var ombre := smoothstep(0,0.58,5.0-maxf(absf(p.x),absf(p.z))) if p.y < 0.05 else smoothstep(0,0.64,p.y)
		surface.set_uv(uv * echelle)
		surface.set_uv2(Vector2(float(toile), 0.54+0.46*ombre))
		surface.add_vertex(repere * p)


func bloc(p: Vector3, taille: Vector3, teinte: Color, angle := 0.0) -> void:
	var x := Vector3.RIGHT.rotated(Vector3.UP, angle) * taille.x / 2.0
	var y := Vector3.UP * taille.y / 2.0
	var z := Vector3.BACK.rotated(Vector3.UP, angle) * taille.z / 2.0
	for s: float in [-1.0, 1.0]:
		var a := p + x * s
		face(a-y-z*s, a-y+z*s, a+y+z*s, a+y-z*s, teinte)
		a = p + y * s
		face(a-x*s-z, a+x*s-z, a+x*s+z, a-x*s+z, teinte)
		a = p + z * s
		face(a-x*s-y, a-x*s+y, a+x*s+y, a+x*s-y, teinte)


# Les rayons sont donnés en partant de la base du récipient.
func tourner(p: Vector3, hauteur: float, rayons: Array, teintes: Array, pans := 12) -> void:
	for i in pans:
		var a := Vector3(cos(TAU*i/pans), 0, sin(TAU*i/pans))
		var b := Vector3(cos(TAU*(i+1)/pans), 0, sin(TAU*(i+1)/pans))
		var pas := Vector3.UP * hauteur / (rayons.size()-1)
		for j in rayons.size()-1:
			var q := p + pas * j
			face(q+a*rayons[j], q+b*rayons[j], q+pas+b*rayons[j+1],
					q+pas+a*rayons[j+1], teintes[j % teintes.size()])
		var sommet := p + Vector3.UP * hauteur
		face(sommet, sommet+b*rayons.back(), sommet+a*rayons.back(), sommet, teintes.back())


func jarre(p: Vector3, h: float, couleur: Color) -> void:
	var argile := couleur.darkened(.17)
	var bandes := [argile, couleur, couleur, argile, Color("f1c793"), couleur, couleur,
			argile, Color("f1c793"), argile, couleur, argile, couleur, Color("542f25")]
	var profil := [.21,.27,.325,.35,.37,.38,.38,.37,.33,.26,.18,.15,.145,.18]
	for i in profil.size():
		profil[i] *= h
	tourner(p, h, profil, bandes, 16)
	# Lèvre retournée et anses en terre sur les épaules.
	tourner(p+Vector3.UP*h,h*.035,[.18*h,.19*h,.17*h],[couleur,argile,Color("3d271f")],16)
	for sens: float in [-1,1]:
		for i in 8:
			var a := PI*i/8
			var b := PI*(i+1)/8
			var centre_a := p+h*Vector3(sens*(.265+.15*sin(a)-.11*cos(a)),.702+.18*cos(a),0)
			var centre_b := p+h*Vector3(sens*(.265+.15*sin(b)-.11*cos(b)),.702+.18*cos(b),0)
			var ta := h*Vector3(sens*sin(a), cos(a),0)*.036
			var tb := h*Vector3(sens*sin(b), cos(b),0)*.036
			var z := Vector3.BACK*h*.04
			for s: float in [-1,1]:
				face(centre_a+s*ta-z*s,centre_b+s*tb-z*s,centre_b+s*tb+z*s,centre_a+s*ta+z*s, argile)
				face(centre_a-ta*s+z*s,centre_a+ta*s+z*s,centre_b+tb*s+z*s,centre_b-tb*s+z*s, couleur)
