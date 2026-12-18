# Consignes pour les agents de code (Codex)

Ce fichier dit où en est le jeu, pourquoi il n'est pas bon, et quoi faire, dans l'ordre.

## Objectif

L'auteur veut **un vrai RPG**, pas une suite de mini-jeux. La cible est celle du [cahier des charges](Cahier_des_Charges_David_L_Elu_RPG_Solo.md) : un RPG d'action solo à la troisième personne où l'on dirige David dans des lieux à explorer, où l'on combat, où l'on parle aux personnages, où l'on progresse (foi, compétences, équipement) et où l'on suit des quêtes principales et secondaires.

Ce que l'auteur demande, dans ses mots : « du vrai 3D où on se déplace partout, dans les maisons, les PNJ ont des vies, on a des quêtes ». Concrètement :

- **Monde ouvert par zones.** On marche librement dans chaque lieu, à commencer par Bethléem. Pas de plateau fixe, pas de couloir.
- **Maisons habitables.** On entre dans les bâtiments par leur porte, sans écran de chargement si possible. Chaque intérieur est meublé et sert à quelque chose (foyer d'Isaï, atelier du potier, bergerie, puits, synagogue de village).
- **PNJ qui vivent.** Chaque personnage a un nom, un métier, un logis et un emploi du temps réglé sur un cycle jour-nuit : il se lève, travaille, mange, parle aux autres, rentre dormir. Il réagit à David (salut, remarque selon la foi et les quêtes en cours).
- **Quêtes.** Une quête principale qui suit le récit biblique et des quêtes secondaires données par les PNJ, suivies dans un journal, avec objectifs, étapes et récompenses.

Un lot est réussi s'il rapproche le jeu de cette cible. Les quatre piliers à faire exister, dans cet ordre : **se déplacer et explorer**, **combattre**, **progresser**, **suivre des quêtes et dialoguer**.

## État actuel
### Bethléem
David réutilise appuis.glb via personnages/statue.gd et habit.gd. Les PNJ conservent leur armature distincte. Vérifier la marche et la rotation tactile avec PORTRAIT=1 node tests/parcours-web.cjs après export.
personnages/bras.gd adapte une seule fois le maillage de Bethléem aux dimensions du scan. Après un changement de GLB, contrôler les raccords du cou et des poignets. Pour les oliviers et les cyprès, conserver uniquement les rameaux texturés sans volumes opaques dans les couronnes.
Le maillage commun des deux mains est généré hors jeu avec python art/david/main.py (NumPy et VTK). Conserver le fichier main.obj et son fichier .import pour les exports.
Après un changement de géométrie, de squelette ou d’ordre des sommets, lancer python art/david/relief.py depuis la racine avec NumPy, SciPy et Godot dans le PATH. Versionner patine.res avec le maillage. Contrôler le visage, les mains et la prise de la fronde sur les captures.
Le bouton Guide utilise interface/guide.gd. Pour toute nouvelle quête, prévoir un conseil, un repère et la mise à jour de la fin jouable. Vérifier avec GUIDE=1 node tests/parcours-web.cjs sur dist.
Après le lion, le suivi onction mène à Isaï puis Samuel. Conserver les identifiants de talents et la migration dans quetes/suivi.gd. Tester le nouveau trajet avec ONCTION=1 node tests/parcours-web.cjs dans le même environnement que le parcours web standard. Les gestes, sons, talents et le prophète se trouvent dans personnages, son, progression et samuel sous godot/bethleem.

L’accueil `godot/bethleem/accueil.tscn` ouvre soit `bethleem.tscn`, soit la scène historique `res://vallee.tscn`. Le constat sur le plateau fixe ci-dessous reste propre au récit.

- Dans `godot/bethleem/`, `bethleem.gd` coordonne les portes, la proximité, la pause et la reprise. `plan.gd` fixe les repères en mètres dans le plan XZ. Le nord correspond à −Z.
- `village/` et `interieurs/` construisent les décors et leurs collisions. Après tout déplacement de meuble ou de bâtiment, vérifier aussi les emprises transmises à `habitants/navigation.gd`.
- `joueur/` gère les entrées, la physique et la caméra. `personnages/` partage l’armature. `habitants/` contient les horaires et les trajets. `horloge.gd` règle la lumière et le cycle de 900 secondes.
- `quetes/` regroupe le suivi, les dialogues et le pâturage. `interface/` dessine l’accueil et les commandes. `sauvegarde.gd` isole la partie dans `user://bethleem.json`, version 1. Sur le web, maintenir aussi la copie synchrone dans localStorage sous la clé `david.bethleem.1`. Conserver les identifiants des conversations et des étapes.
- `sh godot/tests/test.sh` lance les deux modes avec des données temporaires. `xvfb-run -a sh godot/tests/vues.sh` enregistre les vues du village et indique le dossier de sortie. Les captures de référence sont dans `docs/bethleem/`. Sur le site local, `/jeu/?parcours=1` affiche dans la console du navigateur les positions, actions et étapes pour contrôler un trajet sans modifier le jeu.

### Récit historique


*David, l'Élu* est un jeu Godot 4.7.2 exporté pour le web : https://david-l-elu.vercel.app/jeu/

La campagne se joue du début à la fin (quatre actes, un épilogue, dix-huit chapitres, une quinzaine de minutes). Elle fonctionne et elle est testée, mais le résultat est jugé mauvais par son auteur. Les causes :

1. **On ne joue presque pas.** Chaque chapitre se résume à appuyer au bon moment (fronde ou mesure) ou à choisir entre deux boutons. David ne se déplace pas, la caméra est fixe, il n'y a ni exploration ni combat.
2. **Le visuel est pauvre.** Tous les personnages et décors sont des cônes, sphères et boîtes ([godot/formes.gd](godot/formes.gd)). Le seul vrai modèle est David ([godot/appuis.glb](godot/appuis.glb)) : une statue de marbre nue, sans vêtement de berger, avec une seule animation de pas.
3. **Aucune mise en scène.** Les chapitres s'enchaînent par un changement brutal de décor, sans transition, sans mouvement de caméra, sans animation des personnages secondaires.
4. **Le son est minimal.** Une seule note synthétique par action, pas de musique, pas d'ambiance.
5. **Le contenu est très loin du projet.** Les documents `01-…` à `30-…` et le [cahier des charges](Cahier_des_Charges_David_L_Elu_RPG_Solo.md) décrivent un RPG d'action de six heures. Rien de l'arbre de compétences, de l'artisanat, des quêtes secondaires ni des collectibles n'existe dans le jeu.

## Organisation du code

| Fichier | Rôle |
| --- | --- |
| [godot/vallee.gd](godot/vallee.gd) | Règle du jeu : table `CHAPITRES`, phases, fronde, mesure, choix, fins, entrées clavier et tactiles |
| [godot/monde.gd](godot/monde.gd) | Monde 3D : vallée, lumière, caméra, David, pierre de fronde |
| [godot/decors/](godot/decors) | Décors par acte : `construire(scene, plateau)` et `animer(scene, plateau, etat)` |
| [godot/formes.gd](godot/formes.gd) | Briques de volumes simples et palette |
| [godot/hud.gd](godot/hud.gd) | Interface 2D dessinée au-dessus du monde, dans un repère 1280 × 720 |
| [godot/game_state.gd](godot/game_state.gd), [godot/save_manager.gd](godot/save_manager.gd) | Autoloads : progression et sauvegarde chiffrée |
| [godot/tests/](godot/tests) | Test du parcours complet et script de captures |
| [web/](web), [build.mjs](build.mjs), [vercel.json](vercel.json) | Site, export web commité, construction pour Vercel |

La logique raisonne dans un plan 2D de 1280 × 720 que `monde.gd` convertit en mètres (`plan()`). C'est un reste de la version 2D ; il faudra s'en défaire en passant aux déplacements libres.

## Commandes

Installer Godot 4.7.2 et ses modèles d'export (Linux) :

```sh
curl -sSLO https://github.com/godotengine/godot/releases/download/4.7.2-stable/Godot_v4.7.2-stable_linux.x86_64.zip
curl -sSLO https://github.com/godotengine/godot/releases/download/4.7.2-stable/Godot_v4.7.2-stable_export_templates.tpz
# Le binaire doit s'appeler « godot » dans le PATH.
# Les fichiers web_nothreads_*.zip et version.txt du .tpz vont dans
# ~/.local/share/godot/export_templates/4.7.2.stable/
```

| But | Commande |
| --- | --- |
| Tester | `sh godot/tests/test.sh` (doit finir par `erreurs = 0`) |
| Voir chaque chapitre | `xvfb-run godot --path godot --rendering-driver opengl3 res://tests/planches.tscn` écrit des PNG dans `user://planches` ; `PLANCHES="05,06"` limite aux chapitres cités |
| Exporter le web | `godot --headless --path godot --export-release Web` |
| Construire le site | `node build.mjs`, puis `python3 -m http.server 4176 --directory dist` |

## Règles

- **Regarder avant de dire que c'est fini.** Les tests ne voient pas l'image. Après tout changement visuel, produire les captures et les regarder. Après tout changement d'entrée ou de lancement, ouvrir l'export web dans un navigateur.
- **Lancer la vraie scène.** Les tests instancient le script directement ; un défaut de [godot/vallee.tscn](godot/vallee.tscn) leur a déjà échappé. Garder le test qui charge la scène réelle.
- **Tactile iPhone.** Ne jamais filtrer sur `event.index == 0` : iOS numérote les doigts avec des identifiants arbitraires. Tout doit se jouer au doigt, en paysage, sans clavier.
- **Web d'abord.** Rendu « Compatibility », un seul fil d'exécution, pas d'extension native. Le fichier `web/jeu/index.wasm` pèse déjà 39 Mo : surveiller le poids de `index.pck`.
- **Ré-exporter.** `web/jeu/` est commité et c'est lui que Vercel publie. Tout changement dans `godot/` doit être suivi d'un export.
- **Sauvegardes.** Ne pas changer l'ordre des chapitres existants ni le sens de `GameState.checkpoint` sans migration : des joueurs ont des parties en cours.
- **Récit.** Rester fidèle au récit biblique (voir le [script](01-script-principal.md) et les [choix](11-choix-et-rejouabilite.md)). Les choix changent la foi et les dialogues, pas les grands événements. La scène de Bethsabée reste pudique.
- **Langue.** Code, commentaires, textes du jeu et messages de commit en français.
- **Licences.** N'ajouter que des ressources libres (CC0, CC BY) et les créditer dans [art/david/Credits.txt](art/david/Credits.txt).

## Travail à faire, par priorité

Livrer un lot à la fois, jouable et testé, plutôt qu'une grande réécriture.

### 0. Tranche verticale de Bethléem — périmètre intégré, à conserver dans les tests

La première zone jouable est intégrée. Le saut d’heure replace les habitants directement à destination. C'est ce lot qui prouve que le jeu peut devenir un RPG ; les lots suivants l'étendent.

- **Le village** : une dizaine de maisons, la place, le puits, la bergerie d'Isaï, les pâturages autour. Limites naturelles (collines, murets), pas de mur invisible au milieu d'un chemin.
- **Trois intérieurs au moins** : la maison d'Isaï, un atelier, une maison de voisin. Portes qui s'ouvrent, meubles, lumière différente dedans et dehors.
- **Six PNJ au moins** avec emploi du temps sur un cycle jour-nuit accéléré (une journée en une quinzaine de minutes) : Isaï, deux frères de David, un potier, une voisine, un enfant. Déplacements par navigation (`NavigationRegion3D`, `NavigationAgent3D`).
- **Dialogues** avec choix de réponses, affichés près du personnage.
- **Journal de quêtes** avec une quête principale (« Le troupeau » : rejoindre les bêtes et repousser le lion) et deux quêtes secondaires données par des PNJ (par exemple retrouver une brebis égarée, porter du pain aux frères).
- **Sauvegarde** de la position, de l'heure, des quêtes et des dialogues déjà tenus.
- **Ressources** : puiser dans des packs libres (CC0 ou CC BY) pour les bâtiments, meubles et personnages plutôt que d'empiler des cônes ; les créditer. Tout doit rester léger pour le web.

L'ancien enchaînement de dix-huit chapitres reste accessible depuis le menu tant que le monde ouvert ne couvre pas tout le récit.

Critère : en partant de la maison d'Isaï, on sort, on traverse le village, on parle à trois personnes qui ne sont pas au même endroit le matin et le soir, on entre dans deux autres maisons, on termine une quête secondaire et la quête du lion, on quitte le jeu et on reprend au même endroit.

### 1. Un David qu'on dirige

Compris dans la tranche verticale pour le déplacement ; reste ici ce qui la dépasse.

- Déplacement libre à la troisième personne : joystick virtuel au doigt, ZQSD/flèches au clavier, caméra qui suit.
- Collisions avec le sol et les obstacles.
- Animations : repos, marche, course, tir à la fronde. L'action unique du GLB ne suffit pas ; en produire d'autres à partir de [art/david/David-Appuis.blend](art/david/David-Appuis.blend).
- Habiller David en berger (tunique, sacoche, fronde), puis en roi à l'acte III.

Critère : dans le premier chapitre, on marche jusqu'au troupeau avant que le lion n'arrive.

### 2. Une fronde qu'on vise

Dans Bethléem, la visée manuelle est intégrée pour le lion. `joueur/visee.gd` fixe le plan de visée à l’armement et conserve le doigt actif. Le cadrage est initialisé vers le lion, puis reste fixe. `quetes/paturage.gd` applique la gravité et teste chaque segment du vol contre le décor et le lion. Les tests de la scène couvrent le tir raté, les deux impacts, l’annulation et les doigts concurrents. Le récit historique conserve son fonctionnement et le duel de Goliath reste à adapter.

- Remplacer le « bon moment » par une visée : maintenir pour faire tourner la fronde, orienter, relâcher.
- Trajectoire physique de la pierre, cible mobile, impact visible.
- Goliath reste le sommet de l'acte I : bouclier, point faible au front, cinq pierres.

Critère : rater ou toucher dépend de la visée du joueur, pas d'un chronomètre.

### 3. De vrais niveaux

- Remplacer le plateau unique par un lieu par chapitre : pâturage de Bethléem, cour de Saül, vallée d'Éla, grotte d'En-Guédi, Tsiklag, Hébron, Jérusalem, palais, forêt d'Éphraïm.
- S'appuyer sur [12-villes-architectures-vegetation.md](12-villes-architectures-vegetation.md) et [19-carte-regions-et-exploration.md](19-carte-regions-et-exploration.md).
- Remplacer les personnages en cônes par des modèles articulés, même simples, avec une animation de repos et une de parole.

Critère : chaque chapitre a son lieu, reconnaissable sur une capture sans lire le titre.

### 4. Mise en scène et son

- Fondus entre chapitres, plans de caméra sur les dialogues, texte qui s'affiche progressivement.
- Musique par acte, ambiances (vent, troupeau, foule), bruitages d'impact.
- La harpe doit se jouer : des cordes à toucher, pas une barre de rythme.

### 5. Les systèmes du RPG

C'est ce lot qui fait du jeu un RPG. À prendre dans les documents de conception, dans cet ordre :

0. Dialogues avec les personnages du lieu (choix de réponses, variables de `GameState`) et journal de quêtes ([29-mecaniques-de-quetes.md](29-mecaniques-de-quetes.md), [17-dialogues-cles.md](17-dialogues-cles.md)).

1. Foi comme ressource visible et utile ([26-mecaniques-approfondies.md](26-mecaniques-approfondies.md)).
2. Combat rapproché contre plusieurs ennemis ([09-ennemis-et-boss.md](09-ennemis-et-boss.md), [16-fiches-ennemis-detailles.md](16-fiches-ennemis-detailles.md)).
3. Arbre de compétences réduit à une branche ([27-arbres-competences-detailles.md](27-arbres-competences-detailles.md)).
4. Une quête secondaire par acte ([08-quetes-secondaires-completes.md](08-quetes-secondaires-completes.md)).
5. Inventaire, équipement et artisanat ([13-armement-habillement-detaille.md](13-armement-habillement-detaille.md), [18-systeme-craft-et-materiaux.md](18-systeme-craft-et-materiaux.md)).
6. Expérience, niveaux et équilibrage ([20-progression-et-equilibrage-6h.md](20-progression-et-equilibrage-6h.md)).

Critère : dans l'acte I, on peut parler à un personnage, accepter une quête secondaire, combattre, gagner un point de compétence et le dépenser.

### 6. Finitions

- Menu d'accueil, réglages (volume, sensibilité), reprise ou nouvelle partie.
- Mesure des performances sur téléphone ; viser 30 images par seconde sur un iPhone de quelques années.
- Mettre à jour [README.md](README.md) à chaque lot.

## Ce qu'il ne faut pas faire

- Changer de moteur. Unreal n'exporte plus vers le web et Unity imposerait de tout réécrire.
- Ajouter du contenu (chapitres, quêtes) avant que les lots 1 et 2 ne rendent le jeu agréable à manier.
- Annoncer dans le README des fonctions qui n'existent pas dans le jeu.
