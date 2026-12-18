extends RefCounted

# Chaque échange porte une clé stable pour retenir la réponse choisie.
# Chaque quête décide si l’une ou les deux réponses font avancer son histoire.
static func _echange(cle: String, texte: String, choix_a: String, suite_a: String,
		choix_b: String, suite_b: String, action: String = "") -> Dictionary:
	return {
		"cle": cle, "texte": texte, "choix": [choix_a, choix_b],
		"suites": [suite_a, suite_b], "action": action,
	}


static func salut(id: String, heure: float, etapes: Dictionary, foi: int) -> String:
	if heure >= 21 or heure < 5:
		return "Paix à ta maison, David."
	if etapes.troupeau == 2:
		return "Au pâturage, vite !"
	if id == "eliab" and etapes.pain == 1:
		return "Je sens du pain chaud !"
	if id == "potier" and etapes.eau == 2:
		return "Voilà mon eau !"
	if id == "isai" and etapes.onction == 1:
		return "Par ici, mon fils !"
	if etapes.onction == 2:
		if id == "samuel":
			return "Approche, David."
		if id in ["isai", "eliab", "abinadab"]:
			return "Samuel t’attend !"
	if heure >= 18:
		return "Bonsoir, David !"
	if foi >= 3:
		return "Que Dieu te garde !"
	return "Bonjour, David !" if heure < 12 else "Paix à toi !"


static func _moment(heure: float, activite: String) -> String:
	match activite:
		"Sommeil": return "Chut… "
		"Lever": return "Déjà debout ? "
		"Repas": return "Assieds-toi. "
	if heure < 5 or heure >= 21:
		return "À voix basse… "
	if heure < 12:
		return "Bonjour, David. "
	return "Paix à toi. " if heure < 18 else "Bonsoir, David. "


static func ouvrir(id: String, heure: float, activite: String, etapes: Dictionary,
		souvenirs: Dictionary, foi: int, voeu: int) -> Dictionary:
	var echange := _rencontre(id, etapes, souvenirs, foi, voeu)
	if not echange.is_empty():
		echange.texte = _moment(heure, activite) + echange.texte
	return echange


static func _rencontre(id: String, etapes: Dictionary, souvenirs: Dictionary, foi: int, voeu: int) -> Dictionary:
	var sauves: bool = etapes.troupeau == 3
	match id:
		"samuel":
			if etapes.onction == 2:
				return _echange("onction", "L’Éternel regarde au cœur. Il m’a dit ceci en te voyant. « Lève-toi, donne-lui l’onction. C’est lui ! »",
					"Me voici. J’apprendrai à servir.", "Je verse cette huile sur ta tête devant tes frères. Que l’Esprit de l’Éternel soit avec toi.  ·  Foi +1",
					"Pourquoi moi, le plus jeune ?", "Le Seigneur t’a choisi, David. Je verse cette huile sur ta tête devant tes frères.", "onction")
			if etapes.onction == 3:
				return _echange("conseil", "Garde en mémoire ce jour, David.",
					"Que dois-je faire maintenant ?", "Commence par prendre soin de ceux que le Seigneur t’a confiés.",
					"Je n’oublierai pas.", "Va en paix, fils d’Isaï.")
			return {}
		"isai":
			if etapes.onction == 1:
				if souvenirs.has("retour"):
					return _echange("appel", "Samuel a vu tes sept frères. Il a demandé s’il me restait encore un fils.",
						"Tu lui as parlé de moi ?", "Oui. Il t’attend à la maison. Hâte-toi !",
						"Et le troupeau ?", "Je m’en charge. Va retrouver Samuel à la maison.", "convocation")
				return _echange("retour", "Tu les as toutes ramenées. À qui dois-tu ta force, mon fils ?",
					"Le Seigneur m’a délivré.", "Rends-lui grâce. Samuel a vu tes sept frères et t’attend à la maison.  ·  Foi +1",
					"J’ai la main sûre.", "Et qui t’a donné cette adresse ? Samuel a vu tes sept frères. Il t’attend à la maison.", "convocation")
			if etapes.onction == 2:
				return _echange("attente", "Nous ne nous mettrons pas à table avant ta venue, David.",
					"Où est Samuel ?", "À la maison. Il a demandé à voir mon dernier fils.",
					"J’y vais, père.", "Va, mon fils.")
			if etapes.onction == 3:
				var pere := "Tu voulais savoir pourquoi le Seigneur t’avait choisi. Moi aussi, je m’interroge."
				if voeu == 0:
					pere = "Tu as promis de servir. N’oublie jamais ces mots, mon fils."
				return _echange("louange", pere,
					"Je retournerai garder nos bêtes.", "Tu retrouveras le petit agneau près de sa mère.",
					"Chantons pour l’Éternel, père.", "Va chercher ta harpe. Je connais encore les paroles.")
			var appel := "Tes frères ont vu des traces près du pâturage. Va compter nos bêtes, au nord du puits."
			if etapes.troupeau == 2:
				appel = "J’entends les brebis qui s’affolent. Prends ta fronde et cours !"
			elif souvenirs.has("veille"):
				appel = "Il manque encore le berger au pâturage. Prends bien ta fronde."
			return _echange("veille", appel,
				"Je veillerai sur chacune d’elles.", "Une seule brebis perdue, et tout le troupeau la cherche. Va en paix.",
				"Où est la bergerie ?", "Traverse la place et suis le chemin du nord. Les bêtes paissent près de l’enclos.")
		"voisine":
			if etapes.pain == 0:
				var offre := "Éliab est parti le ventre vide. Peux-tu lui porter cette galette d’orge ?"
				if souvenirs.has("galette"):
					offre = "Je t’ai gardé la galette. As-tu le temps de la porter à Éliab maintenant ?"
				return _echange("galette", offre,
					"Je la lui apporte.", "Tiens, je l’ai enveloppée de lin. Cherche ton frère à la bergerie ou dans les champs.",
					"J’ai d’abord les bêtes à garder.", "Alors je la tiens au chaud. Reviens quand tu pourras.", "prendre_pain")
			if etapes.pain == 1:
				return _echange("livraison", "La galette est encore dans ta besace, David.",
					"Où trouver Éliab ?", "Le matin, près de la bergerie. Pour le repas, il rentre chez ton père.",
					"Je file.", "Prends garde de ne pas la laisser tomber !")
			return _echange("four", "Merci d’avoir nourri ton frère. J’ai gardé un peu de farine pour demain.",
				"Tu pétris déjà la prochaine fournée ?", "D’abord le levain, puis l’eau, une pincée de sel… et de la patience.",
				"Que ton pain ne manque jamais.", "Ni le tien, mon garçon.")
		"eliab":
			if etapes.pain == 1:
				return _echange("partage", "Mon estomac gronde plus fort qu’un lion. Que portes-tu là ?",
					"Du pain de la part de Noémi.", "Merci, petit frère ! Rompons-le ensemble.  ·  Foi +1",
					"Je reviendrai dans un instant.", "Ne tarde pas trop, j’ai grand-faim.", "donner_pain")
			if etapes.onction == 3:
				var frere := "En me voyant, Samuel croyait avoir trouvé l’élu. C’est sur toi qu’il a versé l’huile."
				if voeu == 0:
					frere = "Tu parlais de servir. J’aimerais te voir tenir parole, petit frère."
				return _echange("aine", frere,
					"Je garderai les brebis avec toi.", "Alors prends le côté du ravin. Je surveillerai le sentier.",
					"Tu es toujours mon aîné, Éliab.", "Et toi mon petit frère. Rien n’a changé entre nous.")
			var mot := "As-tu vu le petit agneau qui s’écarte toujours du troupeau ?"
			if etapes.pain == 3:
				mot = "La galette de Noémi m’a rendu mes forces !"
			elif sauves:
				mot = "Même le plus petit des agneaux est sauf. Tu as tenu bon, frère."
			return _echange("frere", mot,
				"Comment reconnaître le petit agneau ?", "Notre petit agneau a la laine claire. Il suit sa mère à la trace.",
				"Je dois repartir.", "Garde l’œil ouvert, David.")
		"potier":
			if etapes.eau == 0:
				var soif := "L’argile sèche entre mes doigts. Tu remplirais ma cruche au puits de la place ?"
				if souvenirs.has("cruche"):
					soif = "Ma cruche est toujours vide. Veux-tu me rapporter de l’eau du puits ?"
				return _echange("cruche", soif,
					"Confie-moi ta cruche.", "Tiens-la par les anses. Puise de l’eau sur la place, puis rapporte-moi la cruche.",
					"Pas maintenant, Ner.", "Je couvrirai la terre d’un linge humide en attendant.", "prendre_eau")
			if etapes.eau == 1:
				return _echange("attente", "Il ne reste qu’une goutte dans la cruche.",
					"Où puiser l’eau ?", "Au milieu de la place. Descends le seau du puits avec la corde.",
					"Je vais la remplir.", "Veille à ne pas la cogner contre la margelle.")
			if etapes.eau == 2:
				return _echange("argile", "La cruche semble lourde, David !",
					"Voici l’eau du puits.", "Vois, l’argile plie à nouveau sous le pouce. Merci, David !  ·  Foi +1",
					"Un instant, je reviens.", "Ne la renverse pas en chemin.", "donner_eau")
			return _echange("vase", "Avec ton eau, j’ai façonné un vase à huile.",
				"Comment le rends-tu solide ?", "Je le laisse sécher à l’ombre, puis le feu du four le durcit.",
				"Bonne cuisson !", "Que la paix t’accompagne, berger.")
		"abinadab":
			if etapes.onction == 3:
				return _echange("temoin", "Je revois la corne d’huile dans la main de Samuel. Tu tremblais un peu.",
					"Toi aussi, tu avais peur ?", "Je retenais mon souffle. Même Éliab se taisait.",
					"J’entends encore sa voix.", "Il parlait du cœur. Je m’en souviendrai quand je regarderai les hommes.")
			var conseil := "Des empreintes larges comme ma paume, sans trace de griffes. Un lion rôde au nord."
			if sauves:
				conseil = "La poussière retombe. On n’entend plus que les clochettes."
			return _echange("fronde", conseil,
				"Quelles pierres choisir ?", "Les galets lisses du torrent, bien ronds. La fronde les porte droit au but.",
				"Veille sur les petits, mon frère.", "Va sans crainte, je les garde près de moi.")
		"enfant":
			var curiosite := "Tu n’as jamais peur, tout seul avec les brebis ?"
			if sauves:
				curiosite = "C’est vrai que tu as fait fuir un lion, tout seul ?"
			var suite := "Même sur moi, quand je garde l’agneau ?"
			if foi >= 2:
				suite = "Ma mère dit qu’on peut aussi prendre soin des autres avec une cruche ou un pain."
			return _echange("berger", curiosite,
				"Le Seigneur veille sur nous tous.", suite,
				"Et toi, tu aimes les brebis ?", "Surtout l’agneau. Il me chatouille la main quand il mange !")
	return {}
