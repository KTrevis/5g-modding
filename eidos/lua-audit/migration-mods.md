# Écarts après la migration des fonctionnalités vers les mods

Les mods portent les règles de campagne, le registre des quêtes, le Journal et les préférences facultatives. Des extensions natives restent nécessaires. Le nombre de fichiers divergents baisse de cinq. Le volume total de lignes ajoutées augmente de 273, tests et documentation inclus.

## Comparaison

La référence initiale est le commit local `929aca402`. La colonne finale inclut les modifications locales et les nouveaux fichiers non ignorés. Les deux états sont comparés aux mêmes bases officielles [Eidos 9a6364ebb et Aletheia c020493bea](inventaire-eidos.md). Les chiffres proviennent de `git diff --no-renames --numstat` sur les sous-arbres Git. Ils incluent les tests et les copies générées. Les mods se trouvent hors de ces sous-arbres.

| Périmètre | Fichiers avant | Après | Lignes ajoutées avant | Après |
| --- | ---: | ---: | ---: | ---: |
| Eidos | 266 | 261 | 26 323 | 26 596 |
| dont intégration native | 154 | 133 | 6 652 | 7 441 |
| dont Lua | 40 | 41 | 13 507 | 11 767 |
| dont autres fichiers | 72 | 87 | 6 164 | 7 388 |
| Aletheia | 10 | 10 | 237 | 237 |

Le groupe Lua couvre `sdk/lua/`, `engine/lua_ui/` et `host/lua_bridge.c`. L’intégration native regroupe les autres fichiers sous `engine/`, `sdk/`, `host/` et `stubs/`. Ce classement par chemin inclut donc des services Lua implémentés dans le SDK natif. Le groupe restant comprend la démo, les outils, la compilation, les tests et la documentation.

40 fichiers retrouvent leur état officiel. 35 nouveaux chemins apparaissent, dont les services du SDK et leurs tests. Le [détail par fichier](ecarts-apres-migration.csv) distingue les écarts supprimés, conservés et nouveaux.

## Réutilisation hors de Kanto

- [Scenario Kit](../../eidos/docs/lua-quests.md) sépare les scènes, les dialogues, les interactions, la persistance et le registre des quêtes. Les scènes réservent les déplacements dès le déclenchement. [Battle Kit](../../mods/battle-kit/orchestrate.lua) suit les combats.
- [Les sauvegardes de Kanto](../../mods/kanto/save.lua) conservent leurs clés existantes. Les nouveaux domaines peuvent avoir leur propre préfixe, leurs valeurs initiales et leurs migrations. Les tests couvrent la désactivation, la réactivation et le refus d’une version plus récente.
- [Trainer Kit](../../mods/trainer-kit/README.md) gère les défis, les équipes, les revanches et les récompenses. [Adventure](../../mods/adventure/README.md) expose les modules de terrain séparément.
- Les [imports Lua](../../eidos/engine/lua_ui/README.md#source-libraries-and-public-data) suivent les déclarations de chaque bibliothèque. Les tests couvrent les dépendances transitives et facultatives, les versions, les cycles et le typage LuaLS. Les bibliothèques nécessaires doivent être présentes au lancement.
- Les [interfaces du SDK](../../eidos/sdk/mod_domains.h) séparent les services de combat, de région, de terrain et de présentation. Le chargement et l’état partagé restent dans le moteur.

Le lanceur résout les dépendances obligatoires installées. Le chargeur accepte 32 emplacements. Le verrou de scène empêche deux campagnes qui utilisent Scenario Kit de réserver simultanément le terrain. Le [test de redémarrage](../../eidos/tests/campaign_restart.py) vérifie la concurrence, la libération au rechargement et une migration sur quatre processus successifs.

Les cinq nouvelles bibliothèques couvrent le [casino](../../mods/casino-kit/README.md), les [arènes](../../mods/gym-kit/README.md), les [boutiques](../../mods/shop-kit/README.md), les [énigmes](../../mods/puzzle-kit/README.md) et les [cinématiques](../../mods/cutscene-kit/README.md). Cinq arènes utilisent Gym Kit. Les dresseurs avec récompense déclarent un reçu séparé de la victoire. Une opération personnalisée doit enregistrer immédiatement son succès ou tolérer une nouvelle tentative.

Le [validateur](../../eidos/docs/campaign-validation.md) couvre 668 acteurs, 288 équipes, 4 quêtes et 512 champs référencés. Les équipes créées en plein dialogue et certaines clés calculées restent hors de ce contrôle. Les sept changements de zone testés prennent 47 à 87 ticks de jeu. Le banc Lua mesure uniquement la construction des données du Journal, sans rendu.

Les 113 tests CTest ciblés passent. Le [test de campagne minimale](../../eidos/tests/training_campaign.py) charge quatre bibliothèques et [un dresseur](../../eidos/tests/fixtures/training/main.lua) sur la carte native 391, sans Kanto. Il vérifie l’arrêt du joueur, le format double, une victoire, une seule récompense et la reprise de la marche. Dans la forêt de Jade, le joueur reste sur la case (47, 57) pendant l’approche du dresseur, puis gagne le duel. Les deux essais utilisent des équipes de test.

## Profils de combat et suppression des anciennes API

Les campagnes qui utilisent les anciennes signatures doivent migrer. Les identifiants de sauvegarde de Kanto restent inchangés.

- [Kanto](../../mods/kanto/field_services.lua) déclare les points de retour et les cannes avec [Adventure](../../mods/adventure/README.md). Le moteur ne déduit plus ces règles des anciennes tables. La Super Canne native conserve ses probabilités.
- [Cinematics](../../mods/cinematics/README.md) fournit le profil des zones de caméra. Une valeur absente ou invalide désactive son effet. Sans courbe de déplacement, les panneaux coulissants restent fermés.
- [Visual Effects](../../mods/visual-effects/README.md) fournit les 257 valeurs d’opacité ou une chaîne vide pour éteindre la lumière. Il fournit aussi la période et les dimensions de texture du courant.
- [Battle Kit](../../mods/battle-kit/README.md) compose des menus et des profils. [Kanto](../../mods/kanto/battles.lua) choisit les messages, les effets de masque, les durées, les commandes et les accessoires. Adventure calcule les résultats du Safari. Le moteur exécute les événements du jeu, affiche quatre commandes et applique les résultats. Seul le mod propriétaire peut répondre au tour en cours.
- Dans [Scenario Kit](../../eidos/docs/lua-quests.md), remplacer les anciens appels de combat spécial par `Q.wildBattle(species, level, profile, music)` ou `Q.attachBattle(profile, onReturn)`. Sans profil, `Q.wildBattle` lance un combat ordinaire. Les primitives du SDK sont `Mod.Field.startBattle`, `attachBattle` et `battleTurn`.

LuaLS et les contrôles de génération passent. Le [test en jeu](../../eidos/tests/kanto_battle_profiles.py) lance directement les quatre profils depuis une copie de la sauvegarde de démonstration en zone 391. Il vérifie le retour au terrain après la démonstration de capture, la fuite face au fantôme, la victoire après révélation et un tour de Safari dont le résultat est imposé. Il ne couvre pas le trajet jusqu’aux rencontres.

Vol, les badges entre régions et le menu avec ou sans Journal ont aussi été testés. Les neuf captures de terrain sont identiques à la passe précédente hors des 60 lignes supérieures. Deux défaites complètes contre un Pokémon sauvage de niveau 90 ont ramené le joueur au Centre de Jadielle (zone 439, 7, 12) après une visite et à la maison (zone 430, 10, 6) sans visite. À Bourg Palette, la Canne (objet 665 ajouté au Sac pour le test) a lancé un combat contre un Magicarpe de niveau 5. Les panneaux coulissants restent vérifiés sur un bloc synthétique.

## Historique des passes précédentes

Les sections suivantes décrivent chaque état intermédiaire. Les mécanismes de compatibilité décrits dans ces sections ont depuis été retirés pour les API ci-dessus.

### Simplification après la cinquième passe

Le nombre de fichiers Eidos divergents reste à 238. La lecture des marqueurs rejoint le gestionnaire de ressources régionales. Le test du menu vérifie désormais la suppression des tables de la campagne précédente. Les lignes ajoutées par rapport à la base officielle passent de 24 686 à 24 788. Les fichiers de test comptent 104 lignes ajoutées de plus. Hors tests, le solde des ajouts et suppressions diminue de 35 lignes.

- Le chargeur alloue les régions et les textures de courant à la demande. Les 16 emplacements réservaient ensemble 945 408 octets de régions et 262 144 octets de textures. Ces chiffres décrivent les anciens tableaux statiques. La consommation réelle dépend des cartes publiées et des textures chargées.
- Les tables statiques et les exports Lua partagent une recherche binaire. Les coordonnées de retour et les raccourcis hérités restent associés à la campagne qui les fournit.
- Lua et l’interface utilisent le même cache des marqueurs. Un changement de région ou une nouvelle génération du système de fichiers virtuel invalide cet index.
- Le chargeur et les services de jeu partagent les déclarations C. Les combats réutilisent les mêmes validations pour les textes et les commandes.

Les 101 tests CTest ciblés passent. Le contrôle LuaLS, les tests du cache régional et la vérification des fichiers générés passent aussi. En jeu, Vol, les badges après un aller-retour interrégional et le menu avec ou sans Journal fonctionnent sur sauvegarde jetable. Les sept captures comparables de Safrania, de la Sylphe SARL, de la Grotte Sombre et de la Forêt de Jade sont identiques hors des 60 lignes supérieures de l’affichage. Les combats spéciaux, la pêche et la défaite complète restent couverts par des tests techniques.

### Cinquième passe

Par rapport à la quatrième passe, Eidos passe de 236 à 238 fichiers divergents et de 24 040 à 24 686 lignes ajoutées. Ces 646 lignes supplémentaires se répartissent entre le groupe Lua (+294), l’intégration native (+182) et les autres fichiers (+170). Les contrats de données, les tests et la compatibilité expliquent cette hausse. Aletheia compte trois lignes ajoutées de plus.

Les mods publient maintenant des règles calculées au chargement. Le moteur lit les valeurs sans rappeler de script Lua pour chaque image ou déplacement. Les deux opérations génériques sont `Mod.ReadTable` et `Mod.ExportTable`.

- [Adventure](../../mods/adventure/README.md) enregistre les points de retour après une défaite, les cannes, les raccourcis et les probabilités. [Kanto](../../mods/kanto/field_services.lua) conserve les identifiants de sauvegarde et choisit les coordonnées. Les campagnes qui utilisent uniquement les anciennes tables bénéficient encore du traitement natif.
- [Battle Kit](../../mods/battle-kit/README.md) et [Scenario Kit](../../mods/scenario-kit/quest.lua) portent les textes et les décisions de repli des combats spéciaux. Les scripts API 7 qui utilisent Scenario Kit gardent leurs appels. Les appels directs à `Mod.Field` exigent désormais un profil et des réponses complètes.
- [Regions](../../mods/regions/markers.lua) calcule l’ordre des marqueurs, les chevauchements, les destinations, les styles et le rayon de survol. Le moteur mesure la distance au curseur et écrit le format de la carte DS.
- [Cinematics](../../mods/cinematics/field-camera.txt) règle le retour de la caméra en orbite, la largeur de la transition et l’inclinaison maximale au-dessus des toits. [Visual Effects](../../mods/visual-effects/field.lua) calcule les courbes d’ouverture des portes et d’opacité de la lumière. Le moteur garde des valeurs de repli pour les anciennes cartes.

### Quatrième passe

Par rapport à la troisième passe, Eidos compte un fichier divergent de moins. Le nombre de lignes ajoutées baisse de 708, dont 730 dans le groupe Lua et 24 dans l’intégration native. Les autres fichiers gagnent 46 lignes.

- [Actors](../../mods/actors/patrol.lua) prépare les déplacements, les patrouilles et les séquences des PNJ. Le SDK valide et exécute les opérations sur le terrain. Le format NPC1 reste lisible.
- [Battle Kit](../../mods/battle-kit/README.md) interprète les [profils de Kanto](../../mods/kanto/battles.lua) pour les combats masqués, le Safari et la démonstration de capture. Le moteur conserve les valeurs de repli des campagnes API 7 et les animations natives.
- [Regions](../../mods/regions/README.md) gère les régions, les visites, les autorisations de Vol et les badges. Kanto conserve les clés de sauvegarde `kantoBadges` et `flyTowns`.
- [Visual Effects](../../mods/visual-effects/README.md) fournit le dessin des effets de scène, les particules, la lumière et les paramètres des courants. [Kanto](../../mods/kanto/atmosphere.lua) choisit les ambiances. Le moteur compose les calques et applique les textures sur l’eau.

### Troisième passe

Depuis le bilan de la deuxième passe, Eidos est passé de 240 à 237 chemins différents. Le nombre de fichiers d’intégration native reste à 126. Leur volume de lignes ajoutées passe de 6 946 à 7 001. Le périmètre de cette comparaison inclut aussi le passage à `require` et le typage LuaLS.

- [Scenario Kit](../../mods/scenario-kit/quest.lua) fournit les quêtes, les scènes, leurs [types](../../mods/scenario-kit/types/quest.lua) et la [commande de diagnostic](../../mods/scenario-kit/commands/quest.lua). Les consommateurs déclarent la dépendance et chargent `require("mods.scenario-kit.quest")`. Le moteur garde les primitives de terrain, les événements et la sauvegarde. Kanto garde son espace `kanto-lab`.
- [UI Kit](../../mods/ui-kit/pause.lua) prépare les onglets, les lignes, les styles et les palettes. Lors de cet audit, le mod Quest Journal utilisait cette bibliothèque et le format de publication de Scenario Kit. Ce mod a depuis été retiré. Le menu natif traite les entrées, la mise en page, le défilement et le dessin sans rappeler Lua à chaque image.
- [Cinematics](../../mods/cinematics/README.md) fournit la durée, la trajectoire normalisée, le zoom, les fondus et la visibilité du joueur. [Kanto](../../mods/kanto/new-game-flyover.txt) choisit les coordonnées. Sans la piste, la partie commence directement dans la chambre. Le moteur gère le chargement du terrain et la lecture de la piste.
- [Regions](../../mods/regions/README.md) décide quelles régions relier par Vol. Le menu et la liste de secours utilisent les mêmes autorisations. Le moteur conserve la carte, les banques de badges et les transitions.
- [Adventure](../../mods/adventure/README.md) choisit les résultats de pêche, de capture et de fuite au Safari. [Kanto](../../mods/kanto/battles.lua) paramètre le fantôme, les entrées au Pokédex et le tutoriel. Les modes de combat, les animations, les valeurs de repli et les interfaces avec Aletheia restent natifs.
- [Quality of Life](../../mods/quality-of-life/README.md) propose des réglages et la liste des écrans à vitesse normale. Le moteur respecte les préférences explicites lors des désactivations et réactivations du mod.

Le moteur conserve également les services de contrôle des PNJ, le rendu des courants, les outils de diagnostic et les correctifs de compatibilité. Les dix écarts Aletheia concernent la carte de Dresseur, les échanges et les combats. Pour ajouter une primitive qui accède à la mémoire du jeu, il faut encore une modification native.

### Vérification des cinq migrations

- 81 tests CTest, dont 61 scénarios Kanto. Vérification du chargeur, de LuaLS, des pistes de caméra, des préférences et du lanceur.
- Essais en jeu sur sauvegarde jetable avec les onze mods, sans Journal, avec une deuxième page et sans contenu ajouté. La commande de diagnostic lit la progression après rechargement.
- Les 301 échantillons de caméra et les décisions de combat ont été testés par le code. Le survol et les combats spéciaux restent à contrôler visuellement en jeu.
- Captures sur sauvegarde jetable par téléportation dans la Forêt de Jade, au Mont Sélénite, aux deux étages de la Grotte Sombre et aux niveaux B3F et B4F des Îles Écume. Déplacement et ouverture du menu vérifiés en forêt.
- Cinquième passe en jeu sur sauvegarde jetable. Vol vers le Plateau Indigo, aller-retour entre Kanto et Unys avec deux jeux de badges, caméra de Safrania, éclairage de la Grotte Sombre et menu pause. Les blocs de carte Kanto actuels ne contiennent aucun répertoire `SLID`. Les portes coulissantes ont été vérifiées sur un bloc synthétique et par test de la courbe Lua.
- Les tables de pêche et de retour après une défaite ont été vérifiées dans le SDK et au chargement du jeu. Aucune partie de pêche ni défaite complète n’a été rejouée pendant cette passe.
