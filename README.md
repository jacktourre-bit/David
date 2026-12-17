# David – L’Élu

## Démonstration jouable de l’acte I

La scène [La vallée d’Éla](godot/vallee.tscn) enchaîne quatre moments du [premier acte](23-acte-1-detaille.md) en 2D. Le jeu fonctionne hors ligne. Ses illustrations et ses sons sont générés dans Godot.

**Pour jouer**, importer [godot/project.godot](godot/project.godot) dans Godot 4.7.2 et appuyer sur **F5**. Depuis la racine du dépôt, on peut aussi lancer `godot --path godot`.

| Étape | Action |
| --- | --- |
| Le troupeau | Repousser le lion avant son arrivée. Tirer quand le viseur rejoint le cercle et qu’un losange apparaît. |
| L’onction | Accepter l’huile de Samuel pour gagner un point de foi. |
| La cour de Saül | Jouer trois notes consécutives quand la perle traverse le centre de la barre. La réussite rapporte un second point de foi. |
| La vallée d’Éla | Attendre que le bouclier baisse. Avec cinq pierres, atteindre le front de Goliath avant son attaque. La foi élargit la zone de réussite. |

Toucher l’écran en mode paysage, cliquer ou appuyer sur **Espace** ou **Entrée** pour continuer, tirer ou jouer une note. Le coin supérieur droit permet de mettre en pause (**P**, **Échap**) et de couper le son (**M**).

Après chaque étape réussie, la partie reprend au dernier point atteint dans `user://savegame.dat`. Une défaite permet de réessayer l’épreuve. Rejouer après la victoire conserve le meilleur point atteint et les récompenses déjà obtenues. La clé de sauvegarde intégrée reste accessible dans les sources.

## Point d’avancement

Le dépôt dispose d’une scène jouable, de commandes clavier et tactiles, d’un système de progression et d’une sauvegarde locale. La victoire inscrit le passage à l’acte II dans la sauvegarde et marque la fin de la démonstration. La suite de la campagne, les déplacements libres, les combats 3D, l’intégration du personnage habillé et les builds pour iOS et Android restent à réaliser. Les durées ci-dessous sont des objectifs de conception.

Sous Linux avec Godot 4.7.2, lancer `sh godot/tests/test.sh` pour contrôler le parcours complet en mode sans écran. Ce test utilise une sauvegarde isolée. Il couvre la pause, les échecs par délai et par manque de pierres, la reprise, la harpe, le bouclier, la victoire et le rejeu. Les contrôles tactiles y sont simulés. Le rendu, le son et la prise en main sur téléphone restent à valider sur appareil.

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

Le [fichier Blender 5.3.1](art/david/David-Appuis.blend) et la [galerie hors ligne](art/david/index.html) accompagnent le prototype. Cette étude anatomique d’après Michel-Ange est indépendante du jeu 2D. La sculpture possède un squelette de 67 os, racine comprise, et une action de 64 images. Les poses de Vitruve sont des maillages statiques distincts dans deux collections masquées. Les [crédits et consignes](art/david/Credits.txt) précisent les sources sous CC BY 4.0 et les limites de l’animation.

[Planche de Vitruve](art/david/Vitruve.png) · [Trois vues](art/david/Vues.png) · [Déroulé du pas](art/david/Pas.mp4) · [Mesures des contacts](art/david/Controles.csv)

## Version web et déploiement Vercel

Le dépôt inclut l’export web du jeu et la page d’accueil. Sur Vercel, importer ce dépôt en gardant la racine du projet. Le fichier `vercel.json` lance `node build.mjs` et publie le répertoire `dist`. La démo fonctionne sur `/jeu/` et les planches et le fichier Blender se trouvent sous `/atelier/`.

Pour tester en local, lancer `node build.mjs` puis `python3 -m http.server 4176 --directory dist`. Ouvrir http://localhost:4176/ dans un navigateur compatible WebGL 2. Sur téléphone, privilégier le mode paysage.

Après une modification du jeu, installer les modèles d’export officiels de Godot 4.7.2, puis exécuter `godot --headless --path godot --export-release Web` et reconstruire le site. Le préréglage Web utilise un seul fil d’exécution. Le moteur est distribué sous [licence MIT](https://godotengine.org/license/). Voir aussi les [licences des bibliothèques tierces](https://github.com/godotengine/godot/blob/4.7.2-stable/COPYRIGHT.txt).

## Statue interactive

La [statue en 3D](web/statue/) est intégrée à la page d’accueil et à l’atelier sous `/statue/`. Le bouton « Lire le pas » anime le [GLB articulé](web/statue/appuis.glb) à 67 os. La version sur socle et son fichier Blender reprennent le scan de [3DWP](https://www.thingiverse.com/thing:502967) sous licence CC BY-SA, allégé et préparé dans Blender. La visionneuse utilise model-viewer et le décodeur Draco hébergés localement. Le personnage articulé et ses propres crédits restent dans `art/david/`.
