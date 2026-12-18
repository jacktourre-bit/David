# David – L’Élu

## Voir la statue dans Bethléem

Dans le village, David porte une tunique à manches courtes. David regarde devant lui, les doigts légèrement repliés. Les bras retombent le long du corps et se balancent à la marche. Le bras droit se lève pour viser et les phalanges se replient autour des deux brins de la fronde. La statue de l’atelier conserve sa pose originale.

Choisis **Menu → Voir David**. Glisse pour le tourner et touche **En pied** ou **Visage** pour changer de cadrage. Fermer rétablit la caméra du jeu.

[Portrait](docs/bethleem/portrait.jpg) · [Main gauche](docs/bethleem/main-gauche.jpg) · [Main droite](docs/bethleem/main-droite.jpg) · [En pied](docs/bethleem/statue.jpg) · [La place](docs/bethleem/matin.jpg)

## Où aller à Bethléem ?

Touche **Guide** en haut de l’écran ou appuie sur **G**. Choisis l’histoire ou une des deux quêtes de village. **Me tourner vers l’objectif** sélectionne cette quête et oriente David vers la prochaine porte ou la cible. Avance avec le joystick et contourne les obstacles. La distance est mesurée en ligne droite. Après une porte ou si un habitant a bougé, rouvre le guide.

Si la personne dort, **Attendre 8 h** fait avancer l’heure. Le guide affiche alors sa nouvelle position. La première case indique quand tu as atteint la fin du récit disponible. Ce guide est gratuit dès le départ. Le talent d’orientation ajoute une flèche permanente en jeu.

[Départ chez Isaï](docs/bethleem/depart-guide.jpg) · [Retrouver Noémi](docs/bethleem/orientation.jpg)

### Après le lion

Retourne auprès d’Isaï, puis rejoins Samuel dans la maison familiale. Les réponses changent la foi et les souvenirs des proches. L’onction de David suit 1 Samuel 16. Une partie antérieure où le lion a déjà fui débloque cette suite automatiquement.

Chaque quête terminée rapporte un point. Ouvre **Journal → Talents** pour choisir entre un déplacement extérieur accéléré de 15 %, un ralenti renforcé pendant la visée et une indication de direction et de distance vers l’objectif. Le menu permet de couper les sons du village. Le choix du son et les talents sont enregistrés avec la partie.

[Journal](docs/bethleem/suite.jpg) · [Talents](docs/bethleem/talents.jpg) · [Samuel](docs/bethleem/samuel.jpg) · [Onction](docs/bethleem/onction.jpg)

## Bethléem (monde ouvert)

Dans [le village](godot/bethleem/bethleem.tscn), David commence chez Isaï. Choisis **Sortir**, puis va vers le puits. Parle à Noémi à l’est et à Ner à l’ouest. Leurs maisons se visitent par la porte. Au nord de la place, Éliab garde les bêtes près de la bergerie. Compte les brebis puis frappe le lion avec deux pierres pendant le même assaut. En cas d’échec, le lion revient.

**Viser au pâturage.** À moins de 14 m du lion, maintiens le bouton de la fronde. La caméra passe au-dessus de l’épaule et le combat ralentit. Glisse pour placer le réticule sur la trajectoire du lion, légèrement en avant de lui, puis relâche. Le cadrage initial aide à repérer le lion. Le réticule reste indépendant de ses déplacements. Une pierre trop basse tombe au sol. Le compteur indique les impacts pendant l’assaut.

Au clavier, maintiens **E** quand la fronde est la première action, oriente le réticule avec les flèches ou ZQSD et relâche **E** pour tirer. **Échap** annule la visée. À la souris, maintiens le bouton de visée et fais glisser.

[Voir la visée à la fronde](docs/bethleem/visee.jpg) · [Étude des doigts au repos et en visée](docs/bethleem/prise.jpg)

![Place de Bethléem le matin](docs/bethleem/matin.jpg)

[Soir](docs/bethleem/soir.jpg) · [Nuit](docs/bethleem/nuit.jpg) · [Maison d’Isaï](docs/bethleem/isai.jpg) · [Atelier](docs/bethleem/atelier.jpg) · [Chez Noémi](docs/bethleem/voisine.jpg) · [Dialogue](docs/bethleem/dialogue.jpg) · [Journal](docs/bethleem/journal.jpg) · [Lion](docs/bethleem/lion.jpg)

| Action | Au doigt, en paysage | Au clavier |
| --- | --- | --- |
| Marcher | Glisser sur le disque à gauche | ZQSD ou flèches |
| Orienter la caméra | Glisser à droite | J ou L |
| Viser le nord dehors | Toucher la carte | N |
| Agir ou choisir une réponse | Toucher le bouton correspondant | E pour l’action principale, 1 ou 2 pour les réponses |
| Consulter les quêtes | Journal | Tab |
| Pause | Menu | P ou Échap |

Le losange doré indique la cible suivie. Les points verts représentent les habitants dehors. Une journée dure quinze minutes de jeu actif. Le menu permet aussi d’attendre 8 h, 18 h ou 22 h. Les habitants rentrent dormir la nuit. Les choix changent les répliques et certains rapportent des points de foi.

**Sauvegarder et quitter** ramène à l’accueil. Relancer Bethléem reprend la position, la caméra, l’heure, les quêtes et les conversations dans le même navigateur si le stockage local est disponible. La sauvegarde automatique utilise `user://bethleem.json`. Sur le web, le jeu lit en priorité la copie locale synchrone `david.bethleem.1` pour retrouver la dernière action même après un rechargement rapide. Le récit conserve son fichier séparé. Pour l’instant, seul Bethléem est explorable librement. La progression entre les deux modes est indépendante.

## Récit en dix-huit chapitres

La scène [La vallée d’Éla](godot/vallee.tscn) raconte la vie de David en quatre actes et un épilogue, soit dix-huit chapitres en 3D. Une partie dure une quinzaine de minutes. Le jeu fonctionne hors ligne. Ses décors et ses sons sont générés dans Godot.

Le monde 3D est décrit dans [godot/monde.gd](godot/monde.gd) : vallée, lumière, caméra et David articulé. Chaque acte construit ses décors en volumes simples dans [godot/decors](godot/decors) à partir des briques de [godot/formes.gd](godot/formes.gd). L’interface reste en 2D au-dessus du monde, dans [godot/hud.gd](godot/hud.gd). La règle du jeu est dans [godot/vallee.gd](godot/vallee.gd).

**Pour jouer**, importer [godot/project.godot](godot/project.godot) dans Godot 4.7.2 et appuyer sur **F5**. Depuis la racine du dépôt, on peut aussi lancer `godot --path godot`.

| Acte | Chapitres | Épreuves |
| --- | --- | --- |
| I. Le berger | Le troupeau, l’onction, la cour de Saül, la vallée d’Éla | Fronde contre le lion, harpe, duel contre Goliath et son bouclier |
| II. Le fugitif | La lance de Saül, En-Guédi, Abigaïl, Tsiklag | Esquive en mesure, deux choix, poursuite du pillard en deux pierres |
| III. Le roi | Hébron, Jérusalem, l’Arche, le haut lieu | Sentinelle à couvert, danse en quatre pas, un choix |
| IV. La chute | Le toit du palais, Nathan, Absalom, Mahanaïm | Deux choix, psaume du repentir si David a fauté |
| Épilogue | Salomon, le chant du berger | Fin selon la foi |

Il existe trois types d’épreuves. À la **fronde**, tirer quand le viseur rejoint le cercle et qu’un losange apparaît ; la foi élargit la zone de réussite. En **mesure**, jouer quand la perle traverse le centre de la barre, plusieurs fois de suite. Lors d’un **choix**, toucher l’un des deux boutons ou appuyer sur **←** ou **→**.

Cinq choix moraux font monter ou baisser la foi : épargner Saül, écouter Abigaïl, parler au peuple du haut lieu, résister devant Bethsabée, épargner Absalom. Ils ne changent pas les grands événements du récit. Résister devant Bethsabée supprime le chapitre de Nathan. La foi finale décide de l’une des trois fins : huit points ou plus, cinq à sept, moins de cinq.

Toucher l’écran en mode paysage, cliquer ou appuyer sur **Espace** ou **Entrée** pour continuer, tirer ou jouer une note. Le coin supérieur droit permet de mettre en pause (**P**, **Échap**) et de couper le son (**M**).

Après chaque chapitre, la partie est enregistrée dans `user://savegame.dat` avec les choix déjà faits. Une défaite permet de réessayer l’épreuve. Une sauvegarde de l’ancienne démonstration reprend au début de l’acte II. À la fin, « Nouvelle partie » remet la foi et les choix à zéro et compte la partie achevée. La clé de sauvegarde intégrée reste accessible dans les sources.

## Point d’avancement

La campagne se joue du premier chapitre à l’épilogue, au clavier, à la souris et au toucher. Elle reste une version courte du projet décrit ci-dessous, jouée sur un plateau 3D à caméra fixe : les déplacements libres, les combats au corps à corps, l’artisanat, les quêtes secondaires, l’intégration du personnage habillé et les builds pour iOS et Android restent à réaliser. Les durées du projet de campagne sont des objectifs de conception, pas celles de cette version.

Sous Linux avec Godot 4.7.2, lancer `sh godot/tests/test.sh` pour contrôler deux parties complètes en mode sans écran : la voie fidèle, puis la voie de la chute. Ce test utilise une sauvegarde isolée. Il couvre la pause, les échecs par délai et par manque de pierres, la reprise après fermeture, les gardes, les choix, le chapitre conditionnel, les fins et la nouvelle partie. Les contrôles tactiles y sont simulés. La commande `xvfb-run godot --path godot res://tests/planches.tscn` enregistre une capture de chaque chapitre dans `user://planches`. Le son et la prise en main sur téléphone restent à valider sur appareil.

## Projet de campagne

Jeu d’action-aventure narratif / RPG léger basé sur la vie de David.
Durée cible : **5h30 à 7h** (histoire principale ~3h30-4h + secondaire et exploration ~2h-3h).

## Structure de durée estimée
- Acte 1 (Berger + Goliath) : 50-70 min
- Acte 2 (Fugitif) : 80-100 min
- Acte 3 (Roi + Jérusalem) : 70-90 min
- Acte 4 (Bethsabée + Absalom) : 60-80 min
- Secondaires, exploration, collectibles, purifications : 90-120 min

Tout reste fidèle au récit biblique. La mythologie cananéenne sert d’opposition.

## Étude 3D du personnage

Le [fichier Blender 5.3.1](art/david/David-Appuis.blend) et la [galerie hors ligne](art/david/index.html) accompagnent le prototype. Le jeu place le David articulé sans socle dans la vallée 3D. Il entre en scène en marchant et marque le pas pendant les épreuves. La sculpture possède un squelette de 67 os, racine comprise, et une action de 64 images. Les poses de Vitruve sont des maillages statiques distincts dans deux collections masquées. Les [crédits et consignes](art/david/Credits.txt) précisent les sources sous CC BY 4.0 et les limites de l’animation.

[Planche de Vitruve](art/david/Vitruve.png) · [Trois vues](art/david/Vues.png) · [Déroulé du pas](art/david/Pas.mp4) · [Mesures des contacts](art/david/Controles.csv)

## Version web et déploiement Vercel

Le dépôt inclut l’export web du jeu et la page d’accueil. Sur Vercel, importer ce dépôt en gardant la racine du projet. Le fichier `vercel.json` lance `node build.mjs` et publie le répertoire `dist`. Le jeu fonctionne sur `/jeu/` et les planches et le fichier Blender se trouvent sous `/atelier/`.

Pour tester en local, lancer `node build.mjs` puis `python3 -m http.server 4176 --directory dist`. Ouvrir http://localhost:4176/ dans un navigateur compatible WebGL 2. Sur téléphone, privilégier le mode paysage.

Après une modification du jeu, installer les modèles d’export officiels de Godot 4.7.2, puis exécuter `godot --headless --path godot --export-release Web` et reconstruire le site. Le préréglage Web utilise un seul fil d’exécution. Le moteur est distribué sous [licence MIT](https://godotengine.org/license/). Voir aussi les [licences des bibliothèques tierces](https://github.com/godotengine/godot/blob/4.7.2-stable/COPYRIGHT.txt).

## Statue interactive

La [statue en 3D](web/statue/) est intégrée à la page d’accueil et à l’atelier sous `/statue/`. Le bouton « Lire le pas » anime le [GLB articulé](godot/appuis.glb) à 67 os. Ce fichier sert au récit et à la visionneuse. Bethléem anime cette même sculpture habillée en berger. Les habitants utilisent le modèle partagé villageois.glb. Les crédits sont dans [art/david/Credits.txt](art/david/Credits.txt). La statue sur socle reste dans les [archives](archives/socle/) hors du jeu et du site.

## Vérifier Bethléem

- `sh godot/tests/test.sh` couvre les deux scènes. Pour le village, le script simule les entrées, la collision contre le puits, les portes, la remise du pain, les tirs, la reprise et une journée complète des six habitants.
- `xvfb-run -a sh godot/tests/vues.sh` crée les captures dans un dossier de données temporaire et affiche son chemin.
- Après `node build.mjs`, servir `dist` sur le port 4176. Lancer `node tests/parcours-web.cjs` avec Playwright disponible dans Node et Chromium installé. La variable `CHROMIUM` permet de préciser son chemin. Ce parcours ouvre un navigateur isolé en paysage et pilote le jeu uniquement par des gestes tactiles simulés. Le paramètre `?parcours=1` active la lecture de l’état du jeu dans la console locale pour les assertions.
