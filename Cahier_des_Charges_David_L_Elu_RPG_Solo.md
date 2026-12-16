# Cahier des Charges – David : L’Élu
## RPG Solo Narratif Mobile (iOS & Android)

**Version 1.1 – Décembre 2026**  
**Basé sur le dépôt GitHub : jacktourre-bit/David**  
**Type de jeu : Action-aventure / RPG léger en solo**  
**Objectif : Distribution sur Apple App Store et Google Play**

---

## 1. Introduction et Vision

Ce cahier des charges définit le projet **David : L’Élu**, un RPG d’action-aventure narratif en solo, optimisé pour mobile.

Il s’appuie directement sur le design complet du dépôt GitHub (script, compétences, quêtes, régions, ennemis, art direction, etc.).

**Point important (correction)** : Il ne s’agit **pas** d’un MMO. C’est un jeu **solo** avec une campagne narrative complète et rejouable grâce aux choix et à l’exploration.

**Vision** : Offrir une expérience immersive, fidèle au récit biblique de David, dans un univers antique réaliste du Levant (XIe-Xe siècle av. J.-C.), avec une opposition narrative issue de la mythologie cananéenne (Baal, Asherah). Durée cible : 5h30 à 7h (histoire principale + secondaires + exploration).

---

## 2. Objectifs et Cibles

### Objectifs principaux
- Livrer une campagne narrative solo de haute qualité (5h30–7h).
- Rester fidèle au design existant du dépôt.
- Être parfaitement jouable en solo, sans aucun élément multi-joueurs obligatoire ou central.
- Optimiser pour mobile (performance, batterie, contrôles tactiles, offline).
- Respecter les guidelines Apple App Store et Google Play.
- Proposer un modèle économique clair et viable (premium ou freemium léger).

### Public cible
Joueurs 12+/16+ amateurs de RPG narratifs, d’histoire biblique ou d’aventures historiques mobiles. Public solo principalement.

---

## 3. Univers et Synopsis Narratif

Le jeu suit la vie de David selon le récit biblique :

- **Acte 1 – Le Berger** : Bethléem, protection du troupeau, onction par Samuel, cour de Saül, combat contre Goliath.
- **Acte 2 – Le Fugitif** : Fuite, En-Guédi (épargner Saül), Abigaïl, Tsiklag.
- **Acte 3 – Le Roi** : Hébron, prise de Jérusalem, retour de l’Arche, conquêtes, purification des hauts lieux.
- **Acte 4 – L’Épreuve** : Affaire de Bethsabée, révolte d’Absalom, épilogue avec Salomon.

**Opposition** : Mythologie cananéenne (cultes de Baal et Asherah, sanctuaires à purifier).

Tout le contenu reste fidèle aux descriptions du dépôt (régions, villes, végétation, armements, dialogues, etc.).

---

## 4. Gameplay et Mécaniques (Solo)

### Type de jeu
Action-aventure / RPG léger en vue à la 3e personne (ou isométrique optionnelle), combat en temps réel. **100 % solo**.

### Système de progression
- **Attributs** : Force, Dextérité, Foi, Charisme, Sagesse.
- **Arbre de compétences** (basé sur le design existant) :
  - Force (bâton, épées, charge, endurance)
  - Dextérité (fronde, visée, furtivité, pièges)
  - Foi (harpe, psaumes, repentance, rejet des idoles)
  - Charisme (recrutement, commandement)
  - Sagesse (survie, plans du Temple, discernement)
- Points de compétence limités → choix de style de jeu.
- Équipement évolutif : Fronde → Épée de Goliath → Armure royale.
- Système de craft et matériaux (selon le design du dépôt).
- Collectibles : Psaumes, tablettes de lore, sanctuaires.

### Combat
- Temps réel avec compétences, esquive, blocage.
- Boss principaux : Goliath (fronde obligatoire), Grand Prêtre de Baal, Absalom, etc.
- Ennemis : Philistins, Amalécites, soldats de Saül, adeptes de Baal/Asherah, animaux (lions, ours, loups).

### Contenu et durée
- Histoire principale : ~3h30–4h.
- Secondaires, exploration, collectibles, purifications : ~2h–3h.
- Choix moraux qui influencent légèrement certaines sections et la rejouabilité.
- ~18-25 quêtes secondaires.
- 8-10 sanctuaires cananéens à purifier.
- Exploration des régions : Collines de Juda, Vallée d’Éla, Désert de Juda, Hébron, Jérusalem, frontières philistines.

---

## 5. Architecture Technique (Solo / Mobile)

### Client
- **Moteur recommandé** : Unity (excellente cross-platform iOS + Android, ou Godot pour un projet plus léger).
- Optimisations mobile fortes :
  - LOD, occlusion culling, textures compressées.
  - Modes performance / économie de batterie.
  - Contrôles tactiles adaptés (joystick virtuel, boutons contextuels, auto-target optionnel).
- **Jeu principalement offline** : la campagne entière se joue sans connexion.
- Sauvegardes locales + option de sauvegarde cloud (iCloud / Google Play Games / Game Center) pour la synchronisation multi-appareils.

### Backend (minimal)
- Pas de serveur de jeu en temps réel nécessaire (puisque solo).
- Backend léger uniquement pour :
  - Authentification (Apple Sign In, Google Sign In, Guest).
  - Sauvegardes cloud.
  - Analytics (optionnel).
  - Gestion des achats in-app si freemium.
- Hébergement simple (Firebase, AWS Amplify, ou équivalent).

### Performance et contraintes
- Cible : 30–60 FPS stables sur appareils mid-range (iPhone 12 / équivalent Android).
- Taille de téléchargement initiale idéalement < 2 Go (avec streaming d’assets si nécessaire).
- Support offline complet pour la campagne.

---

## 6. Distribution – Apple App Store et Google Play

### Exigences communes
- Classification d’âge : 12+ ou 16+ (violence stylisée, thèmes religieux).
- Politique de confidentialité + consentement RGPD/CCPA.
- Gestion minimale des données personnelles.
- Respect des règles IAP si monétisation freemium.

### Apple App Store
- Respect des App Store Review Guidelines.
- Sign in with Apple obligatoire si login social.
- Présentation respectueuse de l’histoire biblique (éviter tout prosélytisme agressif).
- IAP via StoreKit 2.

### Google Play
- Respect des Google Play Policies.
- Formulaire Data Safety à jour.
- Support Android API 24+ recommandé.

---

## 7. Modèle Économique (recommandations)

Deux options viables pour un RPG solo :

### Option A – Premium (recommandée pour la fidélité narrative)
- Achat unique du jeu complet.
- Pas de microtransactions obligatoires.
- Possibilité de DLC ou packs cosmétiques optionnels plus tard.
- Avantages : meilleure image, pas de friction paywall, plus simple à reviewer sur les stores.

### Option B – Freemium léger
- Jeu gratuit avec déblocage progressif ou achat unique pour débloquer la campagne complète.
- Cosmétiques uniquement (skins d’armure, effets de harpe/psaumes, etc.).
- Aucun pay-to-win.
- Battle Pass cosmétique saisonnier optionnel.
- Attention : les stores scrutent de plus près les jeux freemium avec contenu religieux.

**Recommandation** : Commencer en **premium** pour la qualité narrative et la simplicité, avec possibilité d’ajouter des cosmétiques plus tard.

---

## 8. Art Direction et Ambiance

Basée sur les descriptions détaillées du dépôt :

- Style réaliste antique (pierre dorée/beige, lumière du Levant).
- Végétation : oliviers, figuiers, amandiers, térébinthes, désert, oasis d’En-Guédi.
- Architectures : maisons en pierre calcaire, murailles, palais de David, sanctuaires cananéens.
- Ambiance sonore : harpe, clochettes de moutons, vent du désert, chants, orages sur les hauts lieux.

---

## 9. Interface et Expérience Mobile

- UI claire et lisible sur petits écrans.
- Support paysage (recommandé pour le combat) + portrait possible pour l’exploration.
- Tutoriels progressifs et non bloquants.
- Accessibilité : taille de texte, contraste, réduction des effets.
- Sauvegarde automatique fréquente.

---

## 10. Roadmap Indicative

1. **Prototype** – Acte 1 complet (berger + Goliath) + système de combat et progression.
2. **Alpha** – Campagne complète solo + tous les systèmes (craft, quêtes, collectibles).
3. **Beta** – Polish, optimisations mobile, tests stores (TestFlight / Play Console).
4. **Lancement** – Soft launch puis global sur App Store et Google Play.

---

## 11. Risques et Points d’Attention

- **Sensibilité du contenu religieux** : Rester fidèle et respectueux pour passer les reviews des stores. Éviter tout prosélytisme agressif.
- Performance mobile (surtout en combat et dans les zones denses).
- Équilibre de la durée (ne pas dépasser trop les 7h sans contenu additionnel).
- Taille du build et temps de téléchargement.

---

## 12. Conclusion

Ce cahier des charges constitue la base pour le développement de **David : L’Élu** en **RPG solo** mobile, fidèle au design du dépôt GitHub et prêt pour une distribution sur Apple App Store et Google Play.

**Version corrigée** : Solo uniquement, sans éléments MMO.

---

*Document généré à partir du dépôt jacktourre-bit/David – Décembre 2026.*