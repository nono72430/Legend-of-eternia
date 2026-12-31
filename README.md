# Legends of Eternia — MMORPG 2D (première version jouable)

Serveur Node.js autoritaire + client navigateur (canvas, pixel art généré en code).
**Aucune dépendance npm** : le serveur HTTP/WebSocket est écrit à la main (Node 18+ recommandé, testé sur Node 22).

## Lancer
```bash
node server/index.js            # http://localhost:3000
PORT=8080 node server/index.js  # autre port
```
Ouvrez l'adresse dans un navigateur (PC ou mobile). Pour jouer à plusieurs : même adresse sur plusieurs appareils
(réseau local : `http://IP-DE-LA-MACHINE:3000`). Créez un héros (nom + mot de passe + classe + apparence).

Variables d'environnement : `PORT`, `DATA_DIR` (dossier des sauvegardes), `WORLD_SEED` (graine du monde),
`ETERNIA_DEV=1` (commandes de test `/dev ...`, **à ne pas activer en production**).

## Contrôles
| Action | PC | Mobile |
|---|---|---|
| Déplacement | ZQSD / WASD / flèches | joystick à gauche |
| Compétences 1 à 7 | touches 1-7, clic gauche (=1), clic droit (=2) | boutons à droite (visée auto) |
| Potions vie / mana | R / G | boutons |
| Interagir (coffre, marchand) | E | bouton qui apparaît |
| Menus | C perso · I sac · K talents · F amis · L classement · M carte · O options | boutons en haut à droite |
| Chat | Entrée · `/w nom message` pour chuchoter | bouton 💬 |

## Ce qui est réellement implémenté
- **Monde** 160×120 généré par graine : plaines, forêt, marais, désert, monts enneigés, volcan ; village avec zone sûre, routes, lacs, lave, montagnes.
  Régions verrouillées par niveau (5 / 8 / 10 / 14 / 20) — le serveur refuse l'accès. Cycle jour/nuit synchronisé sur l'horloge serveur.
- **3 classes** (Guerrier, Magicien, Archer) × **6 compétences** chacune, dont **2 ultimes d'inspiration anime** par classe
  (onde de domination qui étourdit, éveil à aura dorée, territoire sombre, explosion colossale à charge, clones d'ombre, rayon d'énergie).
  Noms, effets, graphismes et sons sont **originaux** (aucune technique ou nom de licence existante).
- **Créatures** : 6 animaux passifs, 7 monstres hostiles (IA : aggro, poursuite, retour au point d'origine, tirs à distance),
  1 créature rare (Phénix), 1 **boss à 3 phases** (Ignaroth : morsures, boules de feu, nova télégraphiée, invocations, pluie de météores).
- **Progression** : niveaux jusqu'à 50 (`MAX_LEVEL` dans `server/data.js`), 3 points de caractéristiques + 1 point de talent par niveau,
  **arbre de talents** (6 talents × 5 rangs par classe, réinitialisables), raretés Commun → Mythique, équipement (arme / armure / anneau), potions, marchand (achat/vente).
- **Coffres** (≈ 30 dans le monde, meilleur butin en s'éloignant) : armes et armures avec **affixes de style de combat**
  (brûlure, ralentissement, éclair en chaîne, vol de vie, recharge réduite, dégâts accrus, critiques, régénération, vie, défense).
  L'équipement **change l'apparence** (palier de matériau, aura de rareté, éclat de l'affixe) et reste visible par les autres joueurs.
- **Personnalisation** : peau, cheveux, coiffure, tenue — à la création, et modifiable gratuitement au village.
- **Multijoueur** : serveur 20 Hz, snapshots 10 Hz avec filtrage par zone d'intérêt, prédiction côté client, joueurs visibles en temps réel,
  chat général, chuchotements, **liste d'amis** (demande/acceptation, présence en ligne), classement, boss et coffres partagés.
- **Sauvegarde** : personnages et inventaires (`data/players.json`), amis (`data/friends.json`, fichier séparé et versionné).
  Écriture atomique toutes les 10 s et à l'arrêt, **copie quotidienne** (7 jours) dans `data/backups/`.
  Les anciens enregistrements sont migrés automatiquement lors des mises à jour : **ne supprimez jamais le dossier `data/`**
  quand vous mettez à jour le code (seul le dossier `server/`, `client/`, `shared/` est remplacé).
- **Audio** 100 % synthétisé (WebAudio) : effets de sorts, impacts, musique d'ambiance, et **voix de personnages** (cris d'attaque, ultimes, douleur,
  « babillage » lors des messages de chat) à base de synthèse de formants — profil de voix stable par personnage. Aucun enregistrement n'est utilisé.
- **Sécurité de base** : mots de passe hachés (scrypt), limitation des tentatives et des messages, validation serveur de toutes les entrées, texte du chat jamais interprété comme HTML.

## Histoire, PNJ et quêtes
- **12 personnages** dans le village (Roi Eldran, Aldric, Tharion, Elowen, Kaelen, Maître Orvann, Nymera, garde, villageois, chasseur, enfant) et **le Voyageur masqué**, qui change de région toutes les 8 minutes. Chacun a sa silhouette et sa **voix synthétisée** propre.
- **Dialogues à choix** (touches 1-5, clic ou toucher). Les réponses changent selon : première rencontre, quête en cours / à rendre / terminée, niveau trop bas ou élevé, boss vaincu, retour du joueur, jour ou nuit.
- **Quêtes** : *Les premiers signes du Néant* (Eldran → garde → 8 hostiles des plaines), *Le feu sous la montagne* (Ignaroth, niveau 15), *Les ingrédients oubliés* (5 fleurs lunaires en forêt), *Faire ses preuves* (Kaelen). Journal (touche J), suivi à l'écran, « ! » / « ? » au-dessus des PNJ.
- **Forge de Tharion** : rangs 1 à 5 (+10 % de statistiques par rang), payés en or.
- **Boss** : Ignaroth parle à l'éveil, à chaque phase et à sa défaite. Les répliques de Sylvarion, Nécroth et Malakar sont écrites dans `shared/dialogues/bosses.json` mais ces boss n'existent pas encore.
- Les textes sont dans `shared/dialogues/*.json` (conditions `q.id=état`, `lvl>=N`, `flag.x`, `night`…) : on ajoute des répliques sans toucher au moteur. Les quêtes sont dans `server/quests.js`.

## Races
Humain, Elfe, Draconien, Homme-loup, Homme-renard, Demi-géant : choix à la création (définitif), apparence propre (oreilles, cornes et queue, museau, taille), couleurs de peau / écailles / pelage adaptées, et un bonus passif chacune. Tout est dans `RACES` (`server/data.js`) : ajouter une race = une ligne de données + un dessin dans `client/sprites.js`. Les anciens personnages deviennent Humains sans rien perdre.

## Lune rouge
Un jour par mois, tiré au hasard et enregistré dans `data/moon.json` (heure de Paris, réglable avec `MOON_TZ`). Ce jour-là : ciel rouge, créatures hostiles et boss **+50 % de vie, +35 % de dégâts**, mais **+50 % d'XP et d'or**. Annonce à tous les joueurs au lever et au coucher, effets rétablis exactement après.

## Non disponible pour l'instant (non simulé)
Spécialisations de classe · spécialisations · groupes et guildes · échanges entre joueurs ·
PvP et zones PvP · hôtel des ventes et monnaies multiples · minerai et filons (la forge n'utilise que l'or) · guildes (Kaelen l'indique) · événements mondiaux (les dialogues temporaires ne sont pas branchés) · autres boss de région · métiers, récolte, artisanat · familiers, apprivoisement, montures ·
météo · événements saisonniers et mondiaux · réputation · collections · îles mystérieuses · donjons instanciés · boss mondiaux.
Limites techniques : un seul processus serveur (pas de sharding), pas de pathfinding (les monstres glissent le long des obstacles),
pixel art généré par code (pas d'assets dessinés), sauvegarde JSON (à remplacer par une base de données pour une grosse population : interface `server/store.js`).

## Architecture
```
shared/worldgen.js   génération du monde + collisions (identique serveur/client)
server/ws.js         serveur WebSocket RFC 6455 minimal
server/store.js      persistance (personnages, amis, sauvegardes quotidiennes)
server/data.js       classes, compétences, monstres, objets, affixes, talents  ← ajouter ici classes/boss/créatures
server/game.js       simulation autoritaire (déplacements, combat, IA, boss, loot, coffres, amis…)
server/index.js      HTTP statique + WebSocket + boucle de jeu
client/              audio.js · sprites.js · game.js (réseau, entrées, effets) · render.js · ui.js · index.html · style.css
server/quests.js     définition et progression des quêtes
server/dialogue.js   moteur de dialogues, PNJ, forge, cueillette
server/moon.js       lune rouge
shared/dialogues/    textes des PNJ et des boss (JSON)
client/dialogue-ui.js fenêtre de dialogue + voix
test/story.js        test en processus : races, dialogues, quêtes, forge, lune rouge
test/bots.js         test d'intégration (3 bots, combat, coffres, amis, persistance, redémarrage)
```
Tests : `node test/story.js` puis `node test/bots.js` (lance un serveur temporaire et vérifie ~20 scénarios).

## Comptes et écrans illustrés (nouveau)
- Un **compte** (pseudo + mot de passe) contient jusqu'à **4 personnages**. Flux : accueil → connexion/création de compte → sélection → création de personnage → monde.
- Les écrans d'accueil, de sélection, de création et l'**inventaire** utilisent les illustrations de `client/img/` (1672x941) avec des zones cliquables positionnées en coordonnées d'image. Fonctionnalités non existantes (sexe, yeux, animaux, classes Invocateur/Barbare/Moine, matériaux/quêtes/divers) : affichées comme « bientôt » ou vides, jamais simulées.
- `client/config.js` : lien de la communauté. Hébergement : voir `HOSTING.md`.

## Nouvelles régions (inspirées de la planche d'illustrations)
- **Cimetière oublié** (niv. 12+), **Forêt interdite** (16+), **Grottes profondes** (22+) : disques aménagés reliés au village par des routes, avec leurs décors, coffres et monstres (zombie, spectre vengeur, tréant corrompu, golem de cristal, chauve-souris…).
- **Labyrinthe antique** (donjon secret) : on n'y entre pas à volonté. Ouvrir un coffre du monde avec un personnage de niveau 20+ a **1 % de chances** de téléporter dedans (`ETERNIA_LAB_CHANCE` pour changer, ex. 0.05). Labyrinthe généré (connexe, testé), gardiens de pierre (niv. 30-38), 4 coffres rares, **Minotaure Berserker** (niv. 34) au centre. Le portail d'entrée ramène au village. Absent de la carte tant qu'on n'y est pas.
- Limites honnêtes : le Minotaure est une créature d'élite sans phases de combat spéciales ; les salles secrètes sont les raccourcis du labyrinthe, pas des salles scénarisées.
- **Volcan de la Mort** (30+, sol de cendre et lave, démons, orcs, élémentaires de lave), **Montagne glacée** (24+, glace, yétis, esprits de givre, trolls), **Marais empoisonné** (18+, mares toxiques, crapauds venimeux, sorcières, araignées). Pas de boss dédié à ces trois régions pour l'instant.

## Compagnons (animaux passifs)
14 compagnons (sprites découpés des illustrations, `client/img/pets/`). Un seul actif à la fois, chacun avec son bonus ; ils gagnent de l'XP (niv. 10 max, bonus ×1 → ×1,45).
Œufs : 1,2 % (hostile), 12 % (rare), 100 % (boss) → « Faire éclore » (touche P). Un doublon donne de l'XP.
Animations procédurales par espèce (trot, bonds du lapin, vol stationnaire, balancement de la tortue, ondulation du léviathan) et attaques propres (morsure, bond, charge, piqué, souffle, jet, corne…).
Limites : les compagnons dont le niveau minimum dépasse le niveau max du jeu (50) sont verrouillés ; l'effet « vision en forêt » du faucon n'est pas encore actif ; la puissance magique ne profite qu'au mage, la physique aux autres classes.
Dev : `/dev egg`, `/dev pet <id>`.

## Monstres illustrés
10 familles (squelette, loup, gobelin, orc, araignée, chauve-souris, golem, griffon, spectre, liche) avec 8 versions : normale, chromatique (rare, 2 % — `ETERNIA_SHINY` — PV ×1,5, XP/or ×3, butin garanti) et régionales (Plaines, Forêt, Marais, Désert, Monts givrés, Cratère ; ailleurs : version normale). Autres monstres et Ignaroth : illustration unique.
Seconde planche : 9 monstres ajoutés (gelée corrompue, œil flottant, gargouille, wyverne, mage corrompu, ogre, ours de lave, colosse de pierre, chevalier noir) ; leur couleur dépend de la région. Dev : `/dev spawn <type>`.

## Apparence : coiffures et espèces
- 5 coiffures illustrées (couleur au choix), personnages et PNJ dessinés en 64 px (marche à 4 images, contours, visage détaillé).
- Oreilles, cornes et queues selon l'espèce (elfe, draconien, homme-loup, homme-renard, demi-géant), dessinées en haute définition sous/sur la coiffure.
- Les PNJ utilisent les mêmes coiffures et traits d'espèce (`NPC_LOOK` dans `client/sprites.js`).
- Page de test : `/client/hairtest.html`.
- Silhouette Homme/Femme à la création et chez le coiffeur du village. L'armure, le casque, les bottes, les gants et l'arme portés utilisent les illustrations fournies (`client/img/gear/`) directement sur le personnage ; sans pièce équipée, un dessin de base est utilisé.

## Classes (9)
Guerrier, Magicien, Archer + Barbare, Assassin, Paladin, Nécromancien, Druide, Invocateur (6 compétences chacun, dont 3 ultimes). Nouveaux types de compétence côté serveur : `heal` (soin des alliés proches) et `summon` (créatures alliées temporaires qui poursuivent et attaquent les monstres). Les monstres ne ciblent pas encore les créatures invoquées.

## Animations en vue de profil
Les héros et PNJ sont dessinés de profil (repos, marche 6 images, course 6 images avec cape au vent, glissade, recul, mort), comme les planches de référence. Coiffures et traits d'espèce sont procéduraux en profil ; les illustrations d'armure/arme/casque sont posées sur le corps. Le pantalon et la cape prennent la couleur moyenne de leur illustration.

Attaques (profil, images 16-35) : 3 coups d'épée en rotation (coup de haut, estoc, balayage) avec traînée, tir à l'arc (encocher, bander, relâcher), sort du mage. Les invocations du nécromancien sont des zombies.

Qualité des sprites : définition interne x3 (192x216), contour plus fin, reflets sur les membres, lissage à l'affichage.

Hommes-bêtes (loup, renard) : corps et visage humains, seules les oreilles et la queue (couleur de fourrure) changent. Vue de face disponible (image 36).

Vue de face (image 36) utilisée à la création, à la sélection, dans l'inventaire et pour le portrait ; corps plus fins, mains, plis.

Hommes-bêtes : modèle illustré du guerrier-loup (client/img/wolf, renard = version orange client/img/fox) en jeu et à la création. Vue de face : gabarit de corps fourni (client/img/body/front.png) recoloré par zones. Attaques à l'épée : 4 coups dont saut tranchant avec traînée de flammes.

Hommes-bêtes (loup, renard, chat) : corps humain entièrement personnalisable ; oreilles et queue prennent la couleur de cheveux choisie. Nouvelle espèce : Homme-chat (+5 % vitesse, +3 % critique, -3 % vie). Femmes : poitrine et hanches/fessier plus marqués (face et profil). Le modèle illustré du loup (client/img/wolf, fox) n'est plus utilisé en jeu.

## Armures et coiffures dessinées à la main
Les armures (plastron, casque, gants, bottes, ceinture, jambières, cape) sont désormais dessinées par code (face et profil), adaptées à la classe (plaque / cuir / tissu), au sexe et au palier. Les images d'armures importées ne sont plus utilisées en jeu (les armes et icônes d'inventaire gardent leurs images). 8 coiffures : court, mi-long, long, frange, hérissée, queue, tresse, chignon.

## Attaques par arme (lames dessinées à la main)
- Épée longue (guerrier) : balayage, fendoir à deux mains, élan, tourbillon. Sabre (barbare) : iaï, balayage, saut tranchant, tourbillon. Épée (paladin) : estoc, élan, saut. Dague (assassin) : double estoc, entaille montante, bond de l'ombre.
- Magie : 5 sorts visuellement distincts selon l'index de compétence (orbe, salve, appel du ciel, rayon chargé, cercle runique).
- Chaque bras a ses angles propres (épaule/coude séparés). Démo : `client/fxdemo.html`.
- Limite : ces 4 lames sont dessinées par code ; les icônes d'inventaire gardent leurs images. Le barbare utilise un sabre (la hache n'est plus affichée sur le personnage).

## Coffres, monstres articulés, bestiaire, carte latérale
- Ouverture de coffre animée (couvercle qui bascule, faisceau de lumière, étincelles/pièces) ; la fenêtre de butin apparaît après l'animation.
- Monstres bipèdes, quadrupèdes et volants : découpés en parties (tête, torse, bras, jambes, queue, ailes) animées séparément (marche, respiration, armement/frappe). Limite : le découpage est fait à partir de l'illustration unique de chaque monstre (tranches rectangulaires), pas de planches par membre.
- Bestiaire en jeu (touche B, bouton 📖) : tous les monstres avec stats, attaques et capacités déduites des vraies données du serveur (portée, cadence, projectile, ralentissement, phases d'Ignaroth…).
- Carte latérale : clic sur la mini-carte ou touche N pour l'agrandir (zone, coordonnées, monstres proches) ; M ouvre toujours la carte du monde.
- Démos : `client/mobdemo.html`, `client/fxdemo.html`.

## Avant-postes, ambiance et décors
- 8 PNJ secondaires (camp avec tente et feu) dans les régions : Mirelle, Anselme, Sylvar, Zahir, Valdrik, Pyrrhus, Brogan, Gruntle. Chacun donne une quête (kill ciblé par type de monstre + rendu). Anselme renvoie vers Nymera.
- Ambiance par biome : étalonnage couleur et particules (neige, braises, spores, poussière, brume, lucioles, gouttes).
- Décor : fondus entre terrains, écume, ombres portées, accessoires par région.
- Monstres : cadavres animés à la mort, recul au coup.
- Limites : articulation obtenue en découpant une seule illustration ; pas de boss dédiés aux nouvelles régions.

## Arènes de boss, Citadelle céleste, cinématiques
- **Boss régionaux (5)** : Ignaroth (Cratère), Sylvarion (Forêt interdite), Nécroth (Marais empoisonné), Gorgul (Grottes), Kryolith (Montagne glacée). Chacun a une arène fermée par une enceinte (une seule ouverture côté village), **4 joueurs maximum** (`cap`), aucun autre monstre n'y entre ni n'y apparaît. IA à phases pilotée par `kit` dans `server/data.js` (projectiles, nova, invocations, zones sur les joueurs) ; code dans `server/bosses.js`.
- **Citadelle de Malakar** : île volante (bande de carte `SKY_Y0`…), 6 niveaux : cour d'arrivée, 4 étages avec un mini-boss (Gargon, l'Archiviste, Vulkan, Vael) et la salle du trône (Malakar). L'escalier de chaque étage reste scellé tant que son mini-boss n'est pas vaincu (par personnage, drapeaux dans `q.f`). Chaque étage est une arène à 4 joueurs.
- **Accès** : Portail céleste (rune au sud de la fontaine du village), niveau 20 minimum et les 5 boss régionaux vaincus.
- **Barres de vie de boss** en haut de l'écran (couleur par boss, cran de phase, traînée de dégâts).
- **Cinématiques** (`client/cine.js`) : éveil et défaite (bandeau « SEIGNEUR ABATTU » / « GARDIEN ABATTU », écran désaturé, boss qui se dissout en braises) de chaque boss, arrivée dans la citadelle, fin après Malakar, première rencontre des PNJ importants (Eldran, Kaelen, Nymera, Orvann, Tharion, Elowen). Passables : Échap / Entrée / Espace ou bouton.
- Dev : `/dev arena <id>`, `/dev unlock`, `/dev sky`, `/dev hurt <boss> <fraction>`.
- Limites : les boss sans illustration propre réutilisent une créature existante agrandie et teintée ; l'état de progression de la citadelle est par personnage, les boss réapparaissent pour tous ; pas de butin unique par boss.

## Qualité visuelle (décors et armes)
- Décors : lumière/ombre douce continue sur toute la carte (casse l'effet damier), grandes couronnes d'arbres arrondies qui se chevauchent (forêts denses), herbe plus fournie, marais empoisonné moins fluo.
- Armes : bâtons (mage, crâne du nécromancien, branche du druide, anneau de l'invocateur) et arc dessinés à la main, avec teinte selon la rareté (`S.VKIND` ; les icônes d'inventaire gardent les anciennes images).
- Page de contrôle : `client/chardemo.html` (les 8 classes côte à côte).

## Style manga et ultimes de grande ampleur (mages)

- **Personnages** : tête agrandie de 20 % (proportions manga), visage à menton pointu, grands yeux à reflets et dégradé d'iris, cils épais, joues rosées, mèches encadrant le visage, pointes de frange et épi rebelle. Vues de face (création, portrait) et de profil (en jeu).
- **Ultimes à 30 s d'incantation** (niveau 30, touche 7), un par classe lanceuse de sorts : *Jugement des Astres* (magicien, zone de 11 cases), *Apocalypse des âmes* (nécromancien, territoire de mort de 11 cases), *Cataclysme de Gaïa* (druide, foudre puis ronces), *Éveil du Dragon ancien* (invocateur, 5 dragonnets + explosion).
- Règles (serveur, `startChan` / `cancelChan` / `finishChan` dans `server/game.js`) : lanceur immobile, zone d'impact annoncée à tous les joueurs proches, −40 % de dégâts subis, incantation annulable (même touche ou Échap, moitié du mana rendue) et interrompue si le lanceur perd 50 % de ses PV ou meurt. Recharge de 120 s après le lancement, 8 s après une annulation.
- Test : `node test/chan.js`.

## Armures par palier

Chaque pièce (plastron, casque) gagne des détails selon son palier, en vue de face comme de profil : liserés et rivets (palier 1), médaillon gravé (2), runes lumineuses et ailes de casque avec gemme (3), pointes d'épaule et plumet (4), finitions dorées (5).

## Finitions visuelles

- Profil des personnages réduit de 8 % autour des pieds (`S.SHRINK`, compensé par `dsp()` dans `render.js`) : plus de chapeaux, plumets ni cornes rognés en haut du sprite.
- Barbare : hache à deux mains dessinée à la main. Paladin : masse étoilée à gemme sacrée.

- Icônes d'armes de l'inventaire : redessinées avec les mêmes armes que celles tenues en main (teinte selon la rareté). Les icônes d'armures et d'accessoires gardent les planches d'illustrations.
- Mobile : la jauge d'incantation est compacte et remontée en mode tactile ; la barre de compétences passe sur 4 colonnes pour 7 compétences.

## Animations des ultimes (`client/ults.js`)

Chaque type de mage a sa propre animation d'impact, déclenchée par l'événement serveur `ult` à la fin des 30 s d'incantation :

- **Magicien** : épée céleste géante tombant du ciel (colonne de lumière, petites lames en pluie), fissures et ondes de choc.
- **Nécromancien** : lances d'ombre qui jaillissent du sol sur toute la zone pendant ~8 s (fissures violettes à leur base).
- **Druide** : orage sombre, éclairs multiples (un gigantesque au centre), puis épines de ronces.
- **Invocateur** : piliers de lumière sur un portail runique, puis déflagration magique en sphère, anneaux d'onde et faisceau vers le ciel.

Des **runes** accompagnent l'incantation : glyphes qui orbitent autour du lanceur (de plus en plus nombreux), cercle runique sous ses pieds, et double anneau de runes qui tourne sur la zone d'impact annoncée.

## Ultimes des classes martiales et lance
- Guerrier (Tempête de Lames), Archer (Pluie de Mille Flèches), Barbare (Séisme du Berserker, étourdit 2,5 s), Assassin (Danse des Mille Ombres), Paladin (Jugement Sacré) : 7ᵉ compétence au niveau 30, charge de 10 s (annulable, lanceur immobile, dégâts subis ×0,6, interruption à 50 % des PV), runes autour du lanceur et sur la zone d'impact. Les dégâts sont une zone circulaire ; les animations sont purement visuelles.
- Lance : arme dessinée procéduralement (sprite et icône), arme du Guerrier. Les animations de coup du Guerrier restent celles de l'épée longue (pas d'animation d'estoc dédiée).

## Nouvelles classes et quêtes (11 classes)
- **Lancier** (arme : lance, retour du Guerrier à l'épée) : allonge, Bond du dragon, Hérissement de piques ; ultime *Pluie de Lances* (charge 10 s, dizaines de lances géantes).
- **Barde** (arme : luth) : soutien. Ballade apaisante, Berceuse, Hymne de bataille (+40 % de puissance aux alliés) ; ultime *Symphonie des Sphères* (charge 30 s, soin et protection des alliés + dégâts aux ennemis).
- 9 quêtes de suite chez les PNJ secondaires (Kaelen et les 8 avant-postes), débloquées après leur première quête ; testées (offre, kills, remise) dans `test/story.js`.
- Limites : le Lancier et le Barde partagent la silhouette du Guerrier et du Magicien (pas de tenue propre) ; leurs coups de base utilisent les animations d'épée et de bâton ; dégâts = zone circulaire simple.

## Diversité des ultimes
Formes de dégâts ajoutées (`server/game.js`) : `ring` (anneau, centre épargné), `cone`, `line` (trait perçant), `waves` (ondes successives), `pull` (attire puis exécute les blessés). Ultimes : Guerrier = 4 ondes de lames ; Archer = pluie + flèche-comète perçante ; Barbare = épicentre + anneau étourdissant ; Assassin = attire puis exécute ; Paladin = soin des alliés + jugement ; Lancier = 5 salves ; Barde = soin + 3 ondes sonores. Lancier et Barde ont une coiffe propre (casque à plume / béret à plume).
Limite : seuls les ultimes ont ces formes ; les ultimes des 4 mages gardent leurs mécaniques précédentes.

## Attaques de mêlée inspirées des traités d'escrime médiévaux
Étude des techniques décrites dans la tradition de Liechtenauer (Fechtbücher allemands : les cinq coups de maître et les gardes Ochs, Pflug, Alber, Vom Tag) et chez Fiore dei Liberi (Flos Duellatorum : postes de l'épée, jeux de lance). Les poses sont des interprétations redessinées en procédural, pas des copies des planches.
- Guerrier (épée longue) : enchaînement de 5 coups — Zornhau (diagonal), Krumphau (mains croisées), Zwerchhau (transversal haut), Schielhau (biais en torsion), Scheitelhau (vertical jusqu'à Alber). Chacun a sa pose (frames 16, 81–96) et sa traînée.
- Lancier : punta (fente basse depuis la garde arrière), balayage de hampe, estoc (frames 97–104, 24–27).
- Paladin (masse) et Barbare (grande hache) : séries propres réutilisant les poses de la fente, du coup montant, du coup vertical et de la levée à deux mains.
- Limite : les dégâts de base restent un arc de cercle devant le joueur ; seules les poses et traînées changent. Je n'ai pas consulté les scans des planches image par image, seulement les descriptions des techniques.

## Jambes des attaques (cinématique inverse)
Les attaques de mêlée (frames 16-19, 24-31, 41-48, 69-76, 81-104) n'utilisent plus des angles de jambes figés : chaque pose décrit hauteur du bassin, position des pieds et talon arrière levé, et les angles hanche/genou sont calculés (IK à deux segments). Résultat : genoux fléchis, fentes basses, pieds posés au sol. Non retouchés : marche/course, sauts (37-40, 49-52, 77-80) et poses de sorts.

## Mouvements : marche, course, attaques fluides
- Marche et course : cycle à pied qui se lève, se pose et glisse vers l'arrière (IK), foulée et rebond du bassin différents entre marche et course.
- Attaques : images intermédiaires (interpolation entre deux poses d'une même série, 7 étapes au lieu de 4) et rythme en trois temps : armer lentement, frapper vite, finir et revenir.
- Sorts et tir à l'arc : jambes en IK (appuis, genoux fléchis).
- Non retouchés : sauts (bond de l'Assassin, tourbillon), recul, mort, glissade ; vue de face.

## Fourreaux et classe Moine (12 classes)
- **Armes rangées** : hors combat (3,5 s sans attaque), l'arme quitte la main. Épées, sabre, dague : fourreau à la hanche ; masse : accrochée à la ceinture ; lance, grande hache et luth : dans le dos. Elle revient en main au premier coup.
- **Moine** (combat à mains nues, arme : gants) : bandeau rouge, gants bandés avec plaques selon la rareté. Combo : directs, coup de pied, poing ascendant bondissant, double paume, coup de pied tournant (poses en IK). Compétences : Poings rapides, Coup de pied bondissant, Souffle intérieur, Paume du tonnerre (cône + étourdissement), Mille poings (6 frappes en rafale), Lotus d'or ; ultime *Poing du Dragon céleste* (charge 10 s, poing géant : écrasement central + onde d'étourdissement en anneau).
- Limites : les rangements ne s'appliquent qu'aux classes de mêlée et au Barde ; l'Assassin voit son petit fourreau de dague à peine ; les poses du Moine sont des mouvements génériques d'arts martiaux (pas de style copié d'un jeu).

## Maître d'armes Aurelio et épreuves de classe
Nouveau PNJ au village (ouest de la place). Trois épreuves en chaîne (niveaux 8, 20, 35) qui rapportent chacune une pièce d'équipement **de la classe du joueur** (rareté croissante jusqu'au rang maximal) ; la troisième demande de vaincre un boss. Il donne aussi un conseil propre à chacune des 12 classes. Les conditions de dialogue acceptent maintenant `cls.<classe>`. Testé dans `test/story.js` (chaîne complète, équipement reçu).

## Guilde des aventuriers, Abysses d'Eternia, carte agrandie

- **Guilde** : Ysolde (village, près de la porte nord). Rangs F → S selon les points de guilde (`p.q.g`). Contrats répétables (tuer N monstres, N monstres d'un biome, N dans les Abysses, N champions, purger un palier) dont la prime augmente avec le rang. 4 quêtes d'histoire de guilde (`guilde1-4`).
- **Abysses d'Eternia** (`server/dungeon.js`) : donjon optionnel de 50 paliers, niveau 10 minimum. Niveau des monstres = 3 + 1,05 × palier. Rencontres : normale, nuée, embuscade (2 vagues), champion doré (butin rare garanti), antichambre d'élite, boss tous les 10 paliers (Gorrak, Vesperia, Ouroboros, Maëlgor, l'Éternel). Point de reprise = dernier boss vaincu. La mort ramène au village.
  - **Instance solo** : une seule salle dans la carte (biome 15), mais chaque joueur a ses monstres (`m.inst`), invisibles et intouchables par les autres. **Pas de groupe** pour l'instant.
- **Monstres** : 16 nouveaux monstres du monde + 6 propres aux Abysses + 5 boss. Leurs illustrations sont des **recolorations / redimensionnements** d'illustrations existantes (`client/mobimg.js`, table `ART`), pas des dessins neufs.
- **Carte** : 160×120 → 200×150 (+56 % de surface). Les anciennes positions sauvegardées (`mv` absent) ramènent au village. Région glacée agrandie, plus de monstres dans les régions-disques.
- Test : `node test/dungeon.js`. Commande dev : `/dev dun N`.

## Minerais des Abysses et pioche de Brokk

- **Brokk** (mineur du village, `shared/dialogues/brokk.json`) donne la pioche (drapeau `pioche`) après la quête « La pioche de Brokk » (niveau 8+, vaincre 10 créatures hostiles).
- **Filons** dans chaque palier des Abysses (3 + palier/12 ; 4 de plus après un boss), propres à l'instance du joueur. [E] pour miner, sans pioche c'est refusé. 4 minerais : fer noirci, argent pâle, mithril bleuté, orichalque rougeoyant — leur rareté dépend de la profondeur.
- Les minerais sont stockés dans une bourse (`p.q.o`), pas dans le sac. Chez Brokk : **vendre** (6 / 18 / 45 / 110 or), **raffiner** l'arme (+1 rang, jusqu'à 5 ; coût en minerai croissant) ou **enchanter** l'arme (affixe aléatoire, remplace l'ancien).
- Limite : l'enchantement est aléatoire (pas de choix), et la bourse de minerais ne s'affiche que par le dialogue de Brokk et le journal de discussion.

## Enchantements (3 max), minerais dans l'inventaire, 20 armes par classe

- **Enchantements** : une arme porte jusqu'à **3 effets** au total (affixe d'origine compris, champ `it.e` pour les ajouts). Chez Brokk, chaque enchantement ajoute un effet aléatoire différent ; le coût en minerai augmente de 50 % par effet déjà posé. Arme pleine : le dernier enchantement est remplacé.
- **Inventaire** : les minerais apparaissent dans l'onglet **Matériau** (et « Tous ») avec icône, quantité et valeur de rachat. Ils ne sont ni jetables ni empilés dans le sac (bourse séparée, `p.q.o`).
- **20 armes par classe** : 20 thèmes (`WTHEMES` dans `server/data.js`, dessins `WSK` dans `client/sprites.js`) × 12 classes = 240 armes nommées (« Épée du Dragon », « Luth de Givrelame »…). Chaque thème a sa rareté (3 communes, 5 magiques, 5 rares, 4 épiques, 3 légendaires), son niveau minimum, sa puissance, sa **capacité propre** (XP, critiques, vol de vie, éclair, brûlure, butin…), sa palette, sa longueur et ses ornements (flammes, givre, ronces, runes, éclairs, ombres…). Les anciennes armes reçoivent un thème au chargement.
- **Amélioration** : chaque rang (jusqu'à 5, chez Brokk avec les minerais ou chez Tharion avec de l'or) donne +10 % de puissance **et +10 % à la capacité** de l'arme.
- Limite : les 20 armes d'une classe ont la même silhouette de base, seuls couleurs, longueur et ornements changent. Les arcs et luths n'ont pas d'ornement dessiné (palette seulement).

## Graphismes (amélioration)
- Fondu en tramage entre biomes voisins (herbe/sable/neige/chemin…), liseré mouillé et écume sur les rivages.
- Personnages : reflet de contour (haut-gauche) et ombrage (bas-droite) pour plus de relief.
- Ombres douces (halo + noyau) modulées par l'heure du jour.

## Décors, camps, matériaux et consommables (extension)
- Rendu client des décors destructibles (`client/props.js`) : arbres (chêne, pommier, bouleau, saule…), plantes et champs (lavande, blé, lin, fougères, ruches…), filons (sel, charbon, ambre), bâtiments abandonnés (moulin, ferme, puits, chapelle, forge, mine, tour de mage, épave) et éléments de camp (caisses, tonneaux, râtelier, bannière, coffre de butin). Barre de vie quand on les abat ; ils repoussent.
- 16 nouveaux matériaux vendables (Aldric) et 10 nouveaux consommables fabriqués par Elowen (pages « Repas et tisanes » et « Élixirs avancés ») : soins, mana, XP, défense, dégâts, vitesse, butin.
- Inventaire : matériaux et fioles s'affichent (onglets Matériau/Consommable) ; les consommables s'utilisent depuis le détail de l'objet.
- Limites : les décors ne bloquent pas le passage ; icônes de matériaux génériques (couleur propre, même forme).

## Interface (finition)
- Panneaux, barres de vie/mana et boutons avec dégradés, reliefs et survols animés ; zone et invite en transition.
- Barre de compétences : compte à rebours chiffré, bordure « prêt », lueur pulsante de l'ultime disponible.
- Nouveau : barre rapide des consommables (clic pour utiliser) et pastilles des effets actifs sous le portrait.
- Commande dev `/dev cons` (ETERNIA_DEV=1 uniquement).

## Arbre de maîtrise (touche T)
- 9 nœuds par classe en 3 voies : 6 passifs (dégâts, défense, vie, recharge, critique, mana) et 3 nouvelles attaques par classe (36 au total, niveaux 8 / 15 / 22) sur les touches 8, 9 et 0.
- Chaque rang (jusqu'à 5) coûte de l'or et des **Éclats d'éveil** ; pour une attaque : +15 % de dégâts et -5 % de recharge par rang.
- Éclats d'éveil : boss et gardiens, boss et champions des Abysses, camps rasés, coffres de camp.
- Commande dev `/dev tree` (ETERNIA_DEV=1 uniquement). Test : `node test/tree.js`.
- Limites : les 36 attaques réutilisent les effets visuels génériques (cône, projectiles, zones, étourdissement, soin) avec des icônes simples.
