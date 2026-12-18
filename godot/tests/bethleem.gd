extends Node

const Scene := preload("res://bethleem/bethleem.tscn")
const Sauvegarde := preload("res://bethleem/sauvegarde.gd")
var erreurs := 0

func verifier(ok: bool, detail: String) -> void:
	if not ok:
		erreurs += 1
		push_error(detail)

func _ready() -> void:
	if not OS.get_user_data_dir().contains("/.local/test-"):
		get_tree().quit(1)
		return
	var ancien := FileAccess.open(Sauvegarde.FICHIER, FileAccess.WRITE)
	ancien.store_string('{"checkpoint":5}')
	ancien.close()
	var jeu := Scene.instantiate()
	add_child(jeu)
	await get_tree().process_frame
	verifier(jeu.zone == "isai" and jeu.actions.has("porte/isai"), "Départ chez Isaï")
	jeu.agir("guide")
	await get_tree().process_frame
	verifier(jeu.page == "guide" and jeu.joueur.bloque and jeu.tableau.boutons.has("orienter"), "Guide accessible au départ")
	jeu.agir("orienter")
	verifier(cos(jeu.joueur.angle) < -0.99, "Direction de la sortie")
	jeu.agir("porte/isai")
	await get_tree().create_timer(0.6).timeout
	verifier(jeu.zone == "", "Sortie dans le village")
	erreurs += await preload("res://tests/deplacements.gd").verifier(jeu)
	for porte in ["atelier", "voisine"]:
		jeu.joueur.placer(jeu.Plan.PORTES[porte]+jeu.Plan.NORMALES[porte]*1.6, 0, false)
		await get_tree().process_frame
		await get_tree().process_frame
		verifier(jeu.actions.has("porte/"+porte), "Seuil de "+porte)
		jeu.agir("porte/"+porte)
		await get_tree().create_timer(0.6).timeout
		verifier(jeu.zone == porte and jeu.actions.has("porte/"+porte), "Entrée dans "+porte)
		jeu.agir("porte/"+porte)
		await get_tree().create_timer(0.6).timeout
		verifier(jeu.zone.is_empty(), "Sortie de "+porte)
	for id in ["voisine", "eliab"]:
		jeu.joueur.placer(jeu.population.personnes[id].position + Vector3.BACK, 0, false)
		await get_tree().process_frame
		await get_tree().process_frame
		verifier(jeu.actions.has("parler/"+id), "Dialogue avec "+id)
		jeu.agir("parler/"+id)
		jeu.agir("reponse/0")
		jeu.agir("fermer")
		verifier(jeu.quetes.etapes.pain == (1 if id == "voisine" else 3), "Galette chez "+id)
	jeu.joueur.placer(Vector3(0,0,-15), 0, false)
	await get_tree().process_frame
	verifier(jeu.actions.has("troupeau"), "Arrivée au pâturage")
	jeu.agir("troupeau")
	await get_tree().create_timer(0.2).timeout
	var orientation: Transform3D = jeu.joueur.camera.transform
	var corps_david = jeu.joueur.apparence
	var doigt_index: int = corps_david.os["Index2.R"]
	var repos_index: Quaternion = corps_david.squelette.get_bone_pose_rotation(doigt_index)
	var clavier := InputEventKey.new()
	clavier.pressed = true
	clavier.keycode = KEY_E
	jeu._input(clavier)
	verifier(jeu.visee.active and jeu.joueur.bloque, "Armement au clavier")
	verifier(corps_david.squelette.get_bone_pose_rotation(doigt_index).angle_to(repos_index) > 0.5, "L’index se replie sur les brins de la fronde")
	clavier.keycode = KEY_ESCAPE
	jeu._input(clavier)
	verifier(not jeu.visee.active and not jeu.joueur.bloque and jeu.joueur.camera.transform.is_equal_approx(orientation), "Annulation et retour de la caméra")
	var pression := InputEventScreenTouch.new()
	pression.index = 45
	pression.pressed = true
	pression.position = Vector2(1090,615)
	var fin := pression.duplicate() as InputEventScreenTouch
	fin.pressed = false
	var glissement := InputEventScreenDrag.new()
	glissement.index = pression.index
	glissement.position = pression.position + Vector2.UP * 102
	jeu._input(pression)
	verifier(jeu.visee.active, "Début de la visée")
	fin.index = 96
	jeu._input(fin)
	verifier(jeu.visee.active, "Seul le doigt initial peut tirer")
	fin.index = pression.index
	jeu._input(fin)
	verifier(jeu.paturage.pierre.visible, "La pierre part même quand la visée est mauvaise")
	await get_tree().create_timer(0.9).timeout
	verifier(jeu.paturage.touches == 0 and not jeu.paturage.pierre.visible, "Le tir trop bas manque le lion")
	for tir in 2:
		verifier(jeu.actions.has("fronde"), "Fronde disponible")
		jeu._input(pression)
		jeu._input(glissement)
		fin.position = glissement.position
		jeu._input(fin)
		await get_tree().create_timer(0.9).timeout
	verifier(jeu.quetes.etapes.troupeau == 3, "Lion repoussé")
	jeu.agir("attendre/18")
	var lieu: Vector3 = jeu.joueur.position
	var donnees: Dictionary = jeu.quetes.donnees()
	verifier(jeu.enregistrer(), "Écriture de la partie")
	jeu.free()
	jeu = Scene.instantiate()
	add_child(jeu)
	verifier(jeu.zone == "" and lieu.is_equal_approx(jeu.joueur.position) and is_equal_approx(jeu.horloge.heure,18.0), "Reprise du lieu et de l’heure")
	verifier(jeu.quetes.donnees() == donnees and donnees.conversations.has("eliab"), "Reprise des quêtes et dialogues")
	erreurs += preload("res://tests/talents.gd").verifier()
	var ancienne: Dictionary = jeu.quetes.donnees()
	ancienne.etapes.erase("onction")
	jeu.quetes.restaurer(ancienne)
	verifier(jeu.quetes.etapes.onction == 1, "Migration après le lion")
	jeu.agir("talents")
	jeu.agir("apprendre/pas")
	jeu.agir("apprendre/guide")
	jeu.agir("fermer")
	jeu.agir("son")
	jeu.agir("parler/isai")
	jeu.agir("reponse/0")
	jeu.agir("fermer")
	verifier(jeu.quetes.etapes.onction == 2 and jeu.samuel.visible, "Convocation de Samuel")
	jeu.zone = "isai"
	jeu._placer(Vector3(100,0,0), 0)
	verifier(jeu.actions.has("parler/samuel"), "Samuel dans la maison")
	jeu.agir("parler/samuel")
	jeu.agir("reponse/0")
	verifier(jeu.page == "onction", "Mise en scène")
	await get_tree().create_timer(3.2).timeout
	verifier(jeu.page == "dialogue", "Fin de l’onction")
	jeu.agir("fermer")
	jeu.free()
	jeu = Scene.instantiate()
	add_child(jeu)
	verifier(jeu.quetes.etapes.onction == 3 and jeu.quetes.conversations.has("samuel"), "Onction conservée")
	verifier(jeu.joueur.pas_rapide and jeu.talents.acquis("guide") and jeu.son.muet, "Talents et son conservés")
	jeu.agir("guide")
	jeu.agir("voir/3")
	await get_tree().process_frame
	verifier(jeu.tableau.boutons.has("journal"), "Fin du récit indiquée")
	jeu.agir("attendre/22")
	jeu.agir("guide")
	jeu.agir("voir/2")
	jeu.agir("orienter")
	verifier(jeu.page == "guide" and jeu.horloge.heure == 8.0, "Attente du réveil du potier")
	jeu.agir("orienter")
	verifier(jeu.suivi == 2 and jeu.page.is_empty(), "Suivi de la cruche")
	erreurs += await preload("res://tests/journee.gd").verifier(jeu.population, jeu.village.obstacles + jeu.interieurs.obstacles)
	print("Bethléem — erreurs = ", erreurs)
	get_tree().quit(erreurs)
