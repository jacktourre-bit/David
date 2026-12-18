extends RefCounted

# Repères en mètres dans la main sculptée, de l'auriculaire au pouce.
const DOIGTS := ["Little","Ring","Middle","Index","Thumb"]
const PROFONDEUR := [-0.027,-0.009,0.010,0.031,0.042]
const BASE := [0.076,0.085,0.088,0.083,0.060]
const LONGUEUR := [0.052,0.067,0.078,0.073,0.049]
const COURBE := [0.035,0.033,0.027,0.019,0.020]

static func repere(sens: int) -> Transform3D:
	return Transform3D(Basis(Vector3.UP,0.19).scaled(Vector3(sens,1,1)),
		Vector3(-0.101+sens*0.309,0.883+sens*0.006,0.142))

# Réaligner les pivots de la sculpture sans modifier la peau de l'atelier.
static func ajuster(david: MeshInstance3D, squelette: Skeleton3D) -> void:
	david.skin = david.skin.duplicate()
	var liens := {}
	for i in david.skin.get_bind_count():
		liens[david.skin.get_bind_name(i)] = i
	for sens in [-1,1]:
		var cote := ".L" if sens == 1 else ".R"
		var main := repere(sens)
		for d in 5:
			for k in 3:
				var nom: String = DOIGTS[d]+str(k+1)+cote
				var i := squelette.find_bone(nom)
				var x: float = -COURBE[d]*[0.0,0.16,0.54][k]
				var y: float = -BASE[d]-LONGUEUR[d]*[0.0,0.48,0.78][k]
				var z: float = PROFONDEUR[d]
				if d == 4:
					x = [-0.019,-0.031,-0.038][k]
					z += 0.010 if k else 0.0
				var pivot := Transform3D(Basis.IDENTITY,main*Vector3(x,y,z))
				var parent := squelette.get_bone_global_rest(squelette.get_bone_parent(i))
				squelette.set_bone_rest(i,parent.affine_inverse()*pivot)
				squelette.reset_bone_pose(i)
				david.skin.set_bind_pose(liens[nom],pivot.affine_inverse())

static func ponderer(a: Array, p: Vector3, sens: int, paume: int, liens: Dictionary) -> void:
	var d := 4 if p.z > 0.034 and p.x < -0.013 and p.y > -0.12 else clampi(roundi((p.z+0.029)/0.020),0,3)
	var cote := ".L" if sens == 1 else ".R"
	var t: float = (-p.y-BASE[d])/LONGUEUR[d]
	var precedent := paume
	var suivant := paume
	var poids := 0.0
	for k in 3:
		var seuil: float = [0.0,0.48,0.78][k]
		if t < seuil-0.18:
			break
		precedent = suivant
		suivant = liens[DOIGTS[d]+str(k+1)+cote]
		poids = smoothstep(seuil-0.18,seuil+0.18,t)
	a[Mesh.ARRAY_BONES].append_array(PackedInt32Array([precedent,suivant,0,0]))
	a[Mesh.ARRAY_WEIGHTS].append_array(PackedFloat32Array([1.0-poids,poids,0,0]))
