# Cahier des Charges – David : L’Élu
## RPG Solo Narratif Mobile (iOS & Android)

**Version 2.0 – Décembre 2026 (version enrichie complète)**  
**Basé sur le dépôt GitHub : jacktourre-bit/David**  
**Type de jeu : Action-aventure / RPG léger en solo**  
**Objectif : Distribution sur Apple App Store et Google Play**

---

## 1. Introduction et Vision

Ce cahier des charges définit le projet **David : L’Élu**, un RPG d’action-aventure narratif en solo, optimisé pour mobile.

Il s’appuie directement sur le design complet du dépôt GitHub (script, compétences, quêtes, régions, ennemis, art direction, dialogues, craft, etc.).

**Point important** : Il s’agit d’un jeu **100 % solo**. Aucun élément multi-joueurs n’est requis ni central. La rejouabilité vient des choix moraux, des styles de jeu, de l’exploration et des collectibles.

**Vision** : Offrir une expérience immersive, fidèle au récit biblique de David, dans un univers antique réaliste du Levant (XIe-Xe siècle av. J.-C.), avec une opposition narrative issue de la mythologie cananéenne (Baal, Asherah). Durée cible : 5h30 à 7h (histoire principale + secondaires + exploration), extensible par rejouabilité.

**Objectifs de qualité** :
- Fidélité narrative et historique au design existant.
- Expérience solo satisfaisante et complète.
- Performance mobile excellente.
- Respect total des guidelines des stores.

---

## 2. Objectifs et Cibles

### Objectifs principaux
- Livrer une campagne narrative solo de haute qualité (5h30–7h de contenu principal).
- Rester strictement fidèle au design existant du dépôt.
- Être parfaitement jouable en solo, sans aucun élément multi-joueurs.
- Optimiser pour mobile (performance, batterie, contrôles tactiles, offline complet).
- Respecter les guidelines Apple App Store et Google Play.
- Proposer un modèle économique clair, viable et respectueux (premium recommandé).

### Public cible
- Joueurs 12+ / 16+ amateurs de RPG narratifs, d’histoire biblique ou d’aventures historiques.
- Public principalement solo (pas de communauté multi nécessaire).
- Appareils mid-range et high-end (iPhone 12+ / équivalent Android).

### Critères de succès
- Durée de session moyenne compatible mobile (sessions de 15-45 min).
- Taux de complétion de la campagne principal > 40 %.
- Note stores > 4.5/5.
- Temps de chargement et FPS stables.

---

## 3. Univers et Synopsis Narratif (détaillé)

Le jeu suit la vie de David selon le récit biblique, structuré en 4 actes + épilogue :

### Acte 1 – Le Berger (55-70 min)
- Prologue : Protection des moutons contre un lion/ours (tutoriel).
- Onction par Samuel.
- Arrivée à la cour de Saül (harpe).
- Combat contre Goliath (boss avec fronde obligatoire).
- Quêtes secondaires de berger.

### Acte 2 – Le Fugitif (85-110 min)
- Fuite du palais.
- Caverne d’Adullam + recrutement.
- Keïla.
- En-Guédi : épargner Saül (choix fort).
- Ziph + deuxième épargne.
- Abigaïl / Nabal.
- Tsiklag + sauvetage contre les Amalécites.
- Quêtes de survie et purification.

### Acte 3 – Le Roi (75-95 min)
- Hébron + transition politique.
- Prise de Jérusalem (infiltration + combat, tunnels de Guihon).
- Retour de l’Arche (procession + mini-jeu).
- Campagnes militaires.
- Construction / matériaux du Temple.
- Purification des hauts lieux (Baal/Asherah).

### Acte 4 – L’Épreuve (65-85 min)
- Affaire de Bethsabée + Nathan.
- Crise familiale (Amnon/Tamar/Absalom).
- Révolte d’Absalom + fuite de Jérusalem.
- Bataille finale + mort d’Absalom.
- Épilogue : Transmission à Salomon.

**Opposition narrative** : Mythologie cananéenne (cultes de Baal et Asherah, sanctuaires à purifier, prêtres, idoles).

Tout le contenu reste fidèle aux descriptions du dépôt (régions, villes, végétation, armements, dialogues clés, etc.).

---

## 4. Gameplay et Mécaniques (Solo) – Version détaillée

### Type de jeu
Action-aventure / RPG léger en vue à la 3e personne (caméra libre ou semi-fixe), combat en temps réel. **100 % solo**. Option isométrique possible en phase de prototypage.

### Système de progression
**Attributs principaux** :
- Force
- Dextérité
- Foi
- Charisme
- Sagesse

**Arbre de compétences** (points limités → choix de style) :
- **Force** : Bâton de berger, Épée courte, Épée de Goliath (unique), Charge héroïque, Endurance de berger.
- **Dextérité** : Fronde de berger, Visée au front, Furtivité du désert, Pièges improvisés.
- **Foi** : Harpe apaisante, Psaumes (protection, victoire), Repentance, Rejet des idoles, Alliance davidique (unique).
- **Charisme** : Recrutement, Commandement d’armée, Inspiration du roi.
- **Sagesse** : Survie, Plans du Temple, Discernement, Transmission.

**Équipement** :
- Progression : Fronde → Épée de Goliath → Armure royale.
- Système de craft et matériaux (selon design du dépôt).
- Améliorations via matériaux collectés.

**Collectibles** :
- Psaumes / tablettes de lore (40+).
- Sanctuaires cananéens à purifier (8-10).
- Objets spéciaux (huile d’onction, plans du Temple, etc.).

### Combat
- Temps réel avec compétences, esquive, blocage, timing.
- Système de stamina / foi selon le style.
- Boss principaux :
  1. Goliath (Acte 1) – fronde obligatoire, phase intense.
  2. Grand Prêtre de Baal (Acte 3) – deux phases (orage + combat).
  3. Absalom / Joab (Acte 4) – bataille + moment émotionnel.
- Ennemis communs : Philistins (lanciers, archers, champions), Amalécites, soldats de Saül, adeptes de Baal/Asherah, animaux (lions, ours, loups).
- Mini-boss : Champion d’Anat, Prêtre de Baal renforcé, Capitaine philistin, Gardien de sanctuaire.
- Les boss liés aux cultes sont affaiblis par la compétence « Rejet des idoles ».

### Contenu, exploration et rejouabilité
- Histoire principale : ~3h30–4h.
- Secondaires + exploration + collectibles + purifications : ~2h–3h.
- ~18-25 quêtes secondaires.
- Choix moraux qui influencent légèrement certaines sections, dialogues et fins alternatives légères.
- Régions explorables : Collines de Juda / Bethléem, Vallée d’Éla, Désert de Juda (En-Guédi, Ziph, Adullam), Hébron, Jérusalem, frontières philistines / Tsiklag.
- Points d’intérêt secrets : grottes, tunnels de Guihon, camps de fugitifs, ruines.

---

## 5. Architecture Technique (Solo / Mobile) – Version détaillée

### Client
- **Moteur recommandé** : Unity (meilleure maturité cross-platform, Asset Store, outils mobile). Alternative : Godot 4 pour un projet plus léger et open-source.
- Optimisations mobile obligatoires :
  - LOD + occlusion culling.
  - Textures compressées (ASTC / ETC2).
  - Modes performance / économie de batterie.
  - Contrôles tactiles adaptés (joystick virtuel, boutons contextuels, auto-target optionnel, support manette).
- **Jeu principalement offline** : la campagne entière se joue sans connexion internet.
- Sauvegardes locales (JSON ou binaire) + option de sauvegarde cloud (iCloud / Google Play Games / Game Center) pour la synchronisation multi-appareils.
- Support des interruptions (app en arrière-plan, appels, etc.).

### Backend (minimal)
- Pas de serveur de jeu en temps réel nécessaire.
- Backend léger uniquement pour :
  - Authentification (Apple Sign In, Google Sign In, Guest avec migration).
  - Sauvegardes cloud.
  - Analytics (optionnel, respect de la privacy).
  - Gestion des achats in-app si freemium.
- Hébergement recommandé : Firebase, AWS Amplify, ou Supabase.
- Pas de base de données complexe requise au lancement.

### Performance et contraintes
- Cible : 30–60 FPS stables sur appareils mid-range (iPhone 12 / équivalent Android 2020+).
- Taille de téléchargement initiale idéalement < 1,5–2 Go (assets streaming possible).
- Support offline complet pour la campagne.
- Consommation batterie raisonnable (mode performance configurable).
- Tests sur un panel d’appareils réels (iOS + Android low/mid/high).

---

## 6. Distribution – Apple App Store et Google Play (détaillé)

### Exigences communes
- Classification d’âge : 12+ ou 16+ (violence stylisée, thèmes religieux).
- Politique de confidentialité claire + consentement RGPD / CCPA.
- Gestion minimale des données personnelles.
- Respect des règles IAP si monétisation freemium.
- Accessibilité de base.

### Apple App Store
- Respect strict des App Store Review Guidelines (sections 1.1, 2.3, 3.1, 4.2, 5).
- Sign in with Apple obligatoire si login social.
- Présentation respectueuse de l’histoire biblique (éviter tout prosélytisme agressif).
- IAP via StoreKit 2.
- TestFlight pour les betas.

### Google Play
- Respect des Google Play Policies (contenu, monétisation, data safety).
- Formulaire Data Safety à jour.
- Support Android API 24+ (recommandé API 28+).
- Play Console pour les tests internes/fermés.

**Point d’attention stores** : Le contenu religieux doit être présenté de manière narrative et historique, sans prosélytisme agressif, pour maximiser les chances de validation.

---

## 7. Modèle Économique (recommandations détaillées)

### Option A – Premium (fortement recommandée)
- Achat unique du jeu complet (prix suggéré : 9,99 € – 14,99 € selon le marché).
- Pas de microtransactions obligatoires.
- Possibilité de DLC ou packs cosmétiques optionnels plus tard (non prioritaires au lancement).
- Avantages :
  - Meilleure image de marque.
  - Pas de friction paywall.
  - Plus simple à reviewer sur les stores (surtout avec contenu religieux).
  - Meilleure expérience pour le joueur solo narratif.

### Option B – Freemium léger
- Jeu gratuit avec déblocage progressif ou achat unique pour débloquer la campagne complète.
- Cosmétiques uniquement (skins d’armure, effets de harpe/psaumes, montures stylisées, etc.).
- Aucun pay-to-win.
- Battle Pass cosmétique saisonnier optionnel (non prioritaire).
- Risque : les stores scrutent de plus près les jeux freemium avec contenu religieux.

**Recommandation finale** : Commencer en **premium**. C’est le modèle le plus adapté à un RPG narratif solo fidèle et respectueux. Les cosmétiques peuvent être ajoutés plus tard si le jeu rencontre du succès.

---

## 8. Art Direction et Ambiance (détaillée)

Basée sur les descriptions détaillées du dépôt :

- **Style** : Réaliste antique, lumière du Levant, pierre dorée/beige, ciel bleu intense.
- **Végétation** : Oliviers, figuiers, amandiers, térébinthes, chênes verts, palmiers (oasis), cèdres (rares et précieux). Buissons d’épines, genêts. Cultures : blé, orge, vigne, lentilles.
- **Architectures** :
  - Bethléem : maisons en pierre calcaire, toits plats, enclos à moutons.
  - Désert / En-Guédi : grottes, oasis avec cascades et palmiers.
  - Jérusalem : murailles, citadelle, tunnels de Guihon, palais en pierre et cèdre.
  - Sanctuaires cananéens : plateformes en pierre, poteaux d’Asherah, autels, ambiance lourde.
- **Ambiance sonore** : Harpe, clochettes de moutons, vent du désert, échos dans les grottes, chants, orages localisés sur les hauts lieux.
- **Palette** : Dominante pierre dorée/beige, végétation vert olive et ocre, désert contrasté, Jérusalem plus lumineuse en fin de jeu.

---

## 9. Interface et Expérience Mobile (détaillée)

- UI claire, lisible et non intrusive sur petits écrans.
- Support **paysage** (recommandé pour le combat) + portrait possible pour l’exploration et les menus.
- Tutoriels progressifs et non bloquants (intégrés au gameplay).
- Accessibilité :
  - Taille de texte réglable.
  - Contraste élevé.
  - Réduction des effets visuels / secousses.
  - Options de simplification des contrôles.
- Sauvegarde automatique fréquente (après chaque zone importante / quête).
- Indicateurs clairs de progression et de quêtes.
- Support des interruptions système (appels, notifications).

---

## 10. Roadmap Indicative (détaillée)

1. **Prototype** (2-3 mois)  
   Acte 1 complet (berger + Goliath) + système de combat + progression de base + contrôles mobile.

2. **Alpha** (4-6 mois)  
   Campagne complète solo + tous les systèmes (craft, quêtes, collectibles, choix) + art direction de base.

3. **Beta** (2-3 mois)  
   Polish, optimisations mobile, tests stores (TestFlight / Play Console), accessibilité, bugfix.

4. **Soft Launch**  
   Lancement dans quelques pays pour ajuster les métriques.

5. **Lancement Global**  
   App Store + Google Play.

---

## 11. Risques et Points d’Attention (détaillés)

- **Sensibilité du contenu religieux** : Rester fidèle et respectueux. Éviter tout prosélytisme agressif pour maximiser les chances de validation sur les stores.
- **Performance mobile** : Zones denses (Jérusalem, combats multiples) nécessitent une optimisation soignée.
- **Durée et pacing** : Veiller à ce que les 5h30–7h soient bien rythmées, sans zones de grind inutiles.
- **Taille du build** : Gérer les assets pour rester sous 2 Go si possible.
- **Accessibilité et contrôles** : Les contrôles tactiles doivent être excellents pour un RPG d’action.
- **Budget et équipe** : Un RPG narratif de cette qualité demande des ressources en art, level design et narrative.

---

## 12. Conclusion

Ce cahier des charges (version 2.0 enrichie) constitue une base complète et détaillée pour le développement de **David : L’Élu** en **RPG solo** mobile.

Il reste strictement fidèle au design du dépôt GitHub, intègre toutes les contraintes techniques et de distribution pour Apple App Store et Google Play, et propose un modèle économique adapté.

**Version** : Solo uniquement, sans éléments MMO.

---

*Document généré et enrichi à partir du dépôt jacktourre-bit/David – Décembre 2026 – Version 2.0.*