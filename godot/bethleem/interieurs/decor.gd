extends RefCounted

# Les motifs, pierres et vases d'une pièce forment un seul maillage.
# Le battant utilise son propre maillage pour pouvoir pivoter.
var repere := Transform3D.IDENTITY
var surface := SurfaceTool.new()


func _init() -> void:
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)


func poser(parent: Node3D) -> void:
	var instance := MeshInstance3D.new()
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = true
	mat.roughness = 1.0
	surface.index()
	instance.mesh = surface.commit()
	instance.material_override = mat
	parent.add_child(instance)


func face(a: Vector3, b: Vector3, c: Vector3, d: Vector3, teinte: Color) -> void:
	surface.set_normal(repere.basis * (c - a).cross(b - a).normalized())
	surface.set_color(teinte)
	for p: Vector3 in [a, b, c, a, c, d]:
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
	var argile := couleur.darkened(.13)
	tourner(p, h, [.22*h, .32*h, .37*h, .38*h, .34*h, .19*h, .16*h, .2*h],
			[argile, couleur, Color("f1c793"), couleur, couleur, argile, couleur, Color("542f25")])
