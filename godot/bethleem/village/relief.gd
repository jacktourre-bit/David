extends RefCounted
# Les petites pièces d’un même décor partagent un maillage et un matériau.
# Les coordonnées sont relatives au seuil de la maison ou à la parcelle.
var repere := Transform3D.IDENTITY
var surface := SurfaceTool.new()
var enduit: ShaderMaterial
var matiere := StandardMaterial3D.new()

func _init() -> void:
	matiere.vertex_color_use_as_albedo = true
	matiere.vertex_color_is_srgb = true
	matiere.roughness = 1.0
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(enduit if enduit else matiere)

func placer(p: Vector3, angle := 0.0) -> void:
	repere = Transform3D(Basis(Vector3.UP, angle), p)

func livrer(parent: Node3D, nom: String, ombre := true) -> void:
	var volume := MeshInstance3D.new()
	volume.name = nom
	volume.mesh = surface.commit()
	if not ombre:
		volume.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(volume)
	surface = SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(enduit if enduit else matiere)

func face(a: Vector3, b: Vector3, c: Vector3, d: Vector3, couleur: Color) -> void:
	surface.set_normal(repere.basis * (c-a).cross(b-a).normalized())
	surface.set_color(couleur)
	for p: Vector3 in [a,b,c,a,c,d]:
		surface.add_vertex(repere * p)

func parcelle(p: Vector3, tons: Array[Color]) -> void:
	# Les teintes aux angles sont communes aux parcelles voisines.
	const COINS := [Vector3.ZERO, Vector3.RIGHT, Vector3(1,0,1), Vector3.BACK]
	surface.set_normal(Vector3.UP)
	for i in [0,1,2,0,2,3]:
		surface.set_color(tons[i])
		surface.add_vertex(p + COINS[i])

func bloc(p: Vector3, taille: Vector3, couleur: Color, rotation := Basis.IDENTITY) -> void:
	var x := rotation.x * taille.x * 0.5
	var y := rotation.y * taille.y * 0.5
	var z := rotation.z * taille.z * 0.5
	for signe: float in [-1,1]:
		var u := x*signe
		var v := z*signe
		face(p+u-y-v,p+u-y+v,p+u+y+v,p+u+y-v,couleur)
		face(p-u-y+v,p-u+y+v,p+u+y+v,p+u-y+v,couleur)
	face(p-x+y-z,p+x+y-z,p+x+y+z,p-x+y+z,couleur)
	face(p-x-y-z,p-x-y+z,p+x-y+z,p+x-y-z,couleur)

func barre(a: Vector3, b: Vector3, largeur: float, couleur: Color) -> void:
	var axe := (b-a).normalized()
	var verticale := Vector3.RIGHT if absf(axe.y)>0.99 else Vector3.UP
	bloc((a+b)*0.5, Vector3(largeur,largeur,a.distance_to(b)), couleur, Basis.looking_at(axe,verticale))

# Révolution d'un profil en (rayon, hauteur). Sert aux jarres et à la végétation.
func tour(p: Vector3, profil: Array, teintes: Array, pans := 8, echelle := Vector3.ONE) -> void:
	for i in pans:
		var a := Vector3(sin(TAU*i/pans),0,cos(TAU*i/pans))
		var b := Vector3(sin(TAU*(i+1)/pans),0,cos(TAU*(i+1)/pans))
		for j in range(1,profil.size()):
			var r: Vector2 = profil[j-1]
			var s: Vector2 = profil[j]
			face(p+(a*r.x+Vector3.UP*r.y)*echelle,p+(a*s.x+Vector3.UP*s.y)*echelle,
				p+(b*s.x+Vector3.UP*s.y)*echelle,p+(b*r.x+Vector3.UP*r.y)*echelle,teintes[(j-1)%teintes.size()])
