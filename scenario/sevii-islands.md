# Îles Sevii · Pokémon Rouge Feu

[Progression de Kanto](walkthrough.md) · [Cramois’Île](cinnabar-island.md) · [Après la Ligue](postgame.md) · [Caverne Azurée](cerulean-cave.md)

**Premier voyage** · [Léo et Ciléo](#invitation) → [Lostelle et les motards](#lostelle) → [Météorite et retour](#retour)

**Après la Ligue** · [Rubis](#rubis) → [Olga](#olga) → [Vol du Saphir](#saphir) → [Entrepôt Rocket](#entrepot) → [Réseau de Hoenn](#hoenn)

**Compléments** · [Quêtes annexes](#annexes) · [Tests de progression](#tests) · [Index des cartes et dialogues](#index)

Cette extension appartient à Rouge Feu et Vert Feuille. La progression du dépôt suit Rouge et Bleu. Les états et coordonnées ci-dessous décrivent la version GBA. Leur présence dans cette fiche ne confirme aucune intégration dans Eidos.

Les noms français servent au récit. Les répliques conservent l’anglais de la référence locale, comme dans les [fiches de Kanto](maps/README.md). Léo correspond à **Bill**, Ciléo à **Celio**, Olga à **Lorelei**, Chen à **Oak** et Gédéon à **Gideon**. Les liens de chaque scène ouvrent le détail des placements, répliques et mouvements.

## Acte I · La commission de Léo

<a id="invitation"></a>

### 1 · À la sortie de l’arène de Cramois’Île

1. [Auguste vaincu](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/CinnabarIsland_Gym/scripts.inc#L56), le jeu enregistre le septième badge, rend Léo visible et arme la rencontre **avant** de vérifier la place pour la CT38.
2. [Sur la place](#cinnabarisland), Léo repère le joueur, marque une pause, s’approche et propose une excursion. La position du joueur à la sortie détermine le trajet de Léo et du bateau.
3. **Oui** · Léo annonce le bateau. Les personnages se tournent vers la mer, embarquent et disparaissent. La traversée commence.
4. **Non** · Léo gagne le [Centre Pokémon](#cinnabarisland_pokemoncenter_1f). Le joueur le suit du regard. Il peut revenir après la Ligue. Une nouvelle réponse négative conserve l’offre. Une réponse positive lance l’une des trois sorties selon le côté d’approche. Sur la place, les deux personnages rejoignent la rive avant d’embarquer.

### 2 · Île 1, première visite au Centre Réseau

1. [Au port](#oneisland_harbor), le joueur fait trois pas au nord. [Dehors](#oneisland), il avance encore d’une case. Léo présente l’île et son ami, seul responsable des PC de l’archipel.
2. Léo marche de quatre cases au nord, deux à l’est, six au nord. Le joueur marche en parallèle, cinq au nord, deux à l’est, cinq au nord. La porte en (14, 5) s’ouvre. Léo entre le premier. Le joueur arrive en (9, 9).
3. [Dans le Centre](#oneisland_pokemoncenter_1f), Léo et le joueur avancent ensemble. Léo interpelle Ciléo. Celui-ci réagit, se tourne et reconnaît Léo. Léo présente son ami, puis le joueur. La présentation tient compte du titre de Maître déjà obtenu ou non.
4. Ciléo explique que son réseau ne communique pas avec celui de Kanto. Léo reste pour l’aider. Il confie au joueur une Météorite pour le propriétaire de la Salle de Jeu de l’Île 2.
5. Ciléo remet le Tri-Passe. Si le joueur possède la Carte, il reçoit une page. Sinon, il obtient la Carte elle-même et le retrait à Bourg Palette est désactivé.
6. Le stockage PC devient indisponible. Le [ferry](#vermilioncity) dessert les trois premières îles. Le retour libre à Carmin sur Mer attend la fin du voyage.

<a id="lostelle"></a>

### 3 · Île 2, le père attend son déjeuner

[Île 2](#twoisland) · [Salle de Jeu, bloc HelpFindLostelleScene](#twoisland_joyfulgamecorner)

1. Le père fait les cent pas. Sa fille lui apporte d’habitude son déjeuner à cette heure. Il regarde vers le bas, remarque le joueur et s’avance de trois cases.
2. Il se tourne vers la gauche. Le joueur se tourne vers la droite. Le père demande si le joueur connaît Lostelle, s’inquiète et l’envoie sur l’Île 3.
3. La porte retentit. Le joueur fait un pas à gauche et se retourne. Un motard apparaît. Il regarde à gauche, à droite, puis au nord. Il croit être sur l’Île 3.
4. Le père le détrompe. Le motard repart vers le bas. Après une pause, le père constate les traces sur son sol. La dispute de l’Île 3 peut maintenant commencer.
5. Si le joueur repart sans trouver Lostelle, le père répète sa demande. La visite du motard ne se rejoue pas.

### 4 · Île 3, protéger les habitants

- [Port](#threeisland_port) · L’entrée sur cette carte réactive le stockage et pose `FLAG_SEVII_DETOUR_FINISHED`. Ce drapeau peut être actif avant le sauvetage. La femme du port distingue les troubles, le départ des motards et le retour de Lostelle.
- [Ville](#threeisland) · Avant l’arrivée du chef, parler aux deux habitants ou au motard donne plusieurs angles sur leur dispute. Après la scène de l’Île 2, franchir la ligne Y = 27 entre X = 7 et 11 lance les accusations et les réponses du chef. L’état passe de 2 à 3.
- À Y = 26, les cinq colonnes déterminent l’approche du chef. Le premier motard provoque le joueur. **Non** fait reculer le joueur d’une case vers le sud. Le motard remonte et se tourne à gauche. La provocation reste disponible.
- **Oui** enchaîne quatre combats. Aucun retour au contrôle libre entre eux.

| Adversaire | Équipe | Mise en scène |
|---|---|---|
| Motard 1 | Smogo 37, Tadmorv 37 | Il accepte le défi et prédit que le joueur perdra son argent. |
| Motard 2 | Smogo 38 | Il reproche au joueur de ne pas soutenir les gens de Kanto. |
| Motard 3 | Tadmorv 38 | Il accuse le joueur d’avoir gâché la visite du chef. Les autres se tournent vers la scène. |
| Paxton | Smogogo 39, Grotadmorv 39 | Il rejoint le joueur selon la colonne choisie. Vaincu, il consent à quitter l’île. |

Le fondu retire Paxton et les six motards. Le premier défenseur propose une Guérison. Le second indique le [Pont du Lien](#threeisland_bondbridge). Récupérer la Guérison avant le sauvetage si possible. Une fois Lostelle secourue, la prochaine entrée en ville masque les défenseurs.

### 5 · Bois Baies, retrouver Lostelle

1. Traverser le pont vers l’ouest. Parler à [Lostelle en (4, 8)](#threeisland_berryforest). Elle se tourne vers le joueur et explique qu’elle n’ose plus bouger.
2. Un point d’exclamation apparaît. Elle regarde à gauche, attend 16 unités, regarde à droite, attend 8 unités et revient à gauche. Elle annonce le retour du Pokémon.
3. Cri puis rencontre sauvage avec **Hypnomade niveau 30**. Le script ne demande pas de le capturer. Au retour du combat, Lostelle se tourne vers le joueur.
4. Elle propose une Baie Papaya. Si la poche est pleine, elle le signale et poursuit la scène. Elle demande le nom du joueur et lui propose de rentrer ensemble.
5. Le jeu masque Lostelle dans la forêt et la rend visible dans la Salle de Jeu. Transfert direct en (6, 6) sur l’Île 2. Aucun trajet de retour à pied.

<a id="retour"></a>

### 6 · Remettre la Météorite puis rentrer à Kanto

1. [Retrouvailles](#twoisland_joyfulgamecorner) · Le joueur regarde vers le nord. Le père remercie le joueur et s’excuse. Lostelle le rassure et se tourne vers le joueur. La Salle passe à l’état 3.
2. **Reparler au père** pour remettre la Météorite. Il reconnaît l’envoi de Léo et offre une Pierre Lune. Si le sac est plein, l’échange reste enregistré. La prochaine interaction reprend au don de la pierre. Le retour sur l’Île 1 est déjà prêt.
3. [Centre Réseau](#oneisland_pokemoncenter_1f) · Léo attend en (14, 7), Ciléo en (14, 8), tous deux orientés à gauche. Franchir X = 12 entre Y = 6 et 9. Léo interpelle le joueur. Les quatre trajets aboutissent en (13, 7).
4. Léo annonce la fin des travaux. Ciléo s’excuse de les avoir laissés partir seuls et promet une visite. Léo et le joueur sortent ensemble. Le bateau les ramène à [Cramois’Île](#cinnabarisland).
5. Léo rappelle l’usage du Tri-Passe et s’en va. L’état de Cramois’Île passe à 4. Lostelle regagne sa maison. Les prochains départs se font à [Carmin sur Mer](#vermilioncity). Si le huitième badge manque, reprendre la route de [Jadielle](viridian-gym.md).

## Acte II · Relier Kanto à Hoenn

<a id="rubis"></a>

### 7 · Le Pokédex National et le premier mot de passe

1. Après la [Ligue](league.md), faire évaluer le Pokédex par [Chen](#pallettown_professoroakslab). La branche manuelle vérifie 60 espèces capturées et `FLAG_WORLD_MAP_ONE_ISLAND`. Si le premier voyage a été différé, le terminer puis revenir. Le rival participe à la mise à jour des deux appareils.
2. Retourner voir [Ciléo](#oneisland_pokemoncenter_1f). Sans Pokédex National, il donne un autre dialogue. Avec le Pokédex, il demande une pierre. Cette demande arme la scène du Mont Braise. La visite de Sulfura reste indépendante.
3. Suivre la [Route Tison](#oneisland_kindleroad). Au [Mont Braise](#mtember_exterior), traverser Y = 43, X = 37 à 39. Les deux sbires viennent de percer la roche. Le second réclame le mot de passe. Le premier donne **« GOLDEEN need log »** et repère le joueur avant de livrer le suivant.
4. Affronter les deux hommes séparément, dans l’ordre choisi. Le premier utilise Osselait et Ossatueur niveau 37. Le second utilise Rattata, Rattatac, Sabelette et Sablaireau niveau 35. Après la seconde victoire, les deux disparaissent sous un fondu.

### 8 · Récupérer le Rubis et changer de passe

- Descendre dans le passage latéral, utiliser Force et consulter l’[alphabet en braille](#mtember_rubypath_b4f). La pierre se trouve en **(7, 7) au [cinquième sous-sol](#mtember_rubypath_b5f)**. Le [script de ramassage](#mtember_rubypath_b3f) est rangé au troisième sous-sol. Le libellé et le placement de l’objet indiquent bien B5F.
- [Ciléo](#oneisland_pokemoncenter_1f) reçoit le Rubis, se tourne vers la machine, insère la pierre et revient vers le joueur. Il demande une seconde faveur. **Non** relance la question. **Oui** retire le Rubis et le Tri-Passe, ajoute le Passe Prisme et la page des îles 4 à 7.
- Les quatre îles sont accessibles immédiatement. L’ordre utile à l’enquête est **4 → 6 → 5 → 1**. L’Île 7 n’est pas un prérequis.

<a id="olga"></a>

### 9 · Île 4, les braconniers de la Grotte de Glace

1. [Le rival](#fourisland) avance deux fois à droite et deux fois vers le bas. Il évoque son Œuf, se moque du joueur et suggère de chercher une connaissance. Il part sans combat. Si le joueur a déjà vu le rival au Centre de l’Île 6, cette rencontre est désactivée.
2. Dans la [Grotte de Glace](#fourisland_icefallcave_1f), utiliser les plaques fragiles pour atteindre la CS07, puis remonter la chute avec Cascade. Rejoindre la [salle du fond](#fourisland_icefallcave_back), Y = 18, X = 11 à 13.
3. Olga ordonne aux trois braconniers de laisser les Pokémon tranquilles. Un sbire lui répond. Elle remarque le joueur, se retourne et lui demande de l’aider. Olga, le troisième sbire et le joueur se déplacent en parallèle.
4. Un seul combat est confié au joueur. Le sbire 45 utilise deux Nosferapti et un Nosferalto niveau 38. Olga interroge ensuite le groupe. Face au silence, elle menace de les geler. Le cri de Lokhlass fait céder le premier sbire.
5. Les Rockets révèlent l’entrepôt de l’Île 5. Les trois s’enfuient pendant qu’Olga et le joueur les suivent du regard. Olga revient vers le joueur et le remercie. Le scientifique quitte l’entrée du Trou Percé. Olga peut être retrouvée [chez elle](#fourisland_loreleishouse).

<a id="saphir"></a>

### 10 · Île 6, le scientifique suit le joueur

1. [Centre Pokémon](#sixisland_pokemoncenter_1f) · Rencontre facultative. Le rival se tourne vers l’entrée, réagit et s’avance. Il parle des limites de sa recherche de Pokémon. Le joueur le suit du regard jusqu’à la sortie. Cette scène clôt les deux rencontres insulaires du rival.
2. [Vallée Ruine](#sixisland_ruinvalley) · Avant Olga, le scientifique bloque la porte. Il se tourne vers le joueur puis reprend sa pose. Après Olga, lire le braille et utiliser Coupe devant la porte en (24, 24). L’ouverture persiste.
3. [Trou Percé](#sixisland_dottedhole_1f) · Tomber dans le trou central. Les inscriptions indiquent successivement [haut](#sixisland_dottedhole_b1f), [gauche](#sixisland_dottedhole_b2f), [droite](#sixisland_dottedhole_b3f), [bas](#sixisland_dottedhole_b4f).
4. [Salle du Saphir](#sixisland_dottedhole_sapphireroom) · Examiner la pierre en (7, 7). Le texte de découverte précède la chute du scientifique. Le joueur se tourne vers lui. L’écran tremble. Gédéon révèle qu’il suivait le joueur.
5. Selon l’orientation initiale, quatre parcours permettent au voleur de rejoindre la pierre puis de sortir. Il emporte le Saphir, annonce sa vente et donne le second mot de passe **« Yes, nah, CHANSEY. »** Le joueur n’a encore aucun Saphir dans son sac.

<a id="entrepot"></a>

### 11 · Île 5, l’Entrepôt Rocket

1. [Pré de l’Île 5](#fiveisland_meadow) · Avant le vol, le premier mot de passe ne suffit pas. Après le vol, la porte reconnaît le second, attend 60 unités et change de tuile. Les visites suivantes conservent l’ouverture.
2. [Entrepôt](#fiveisland_rocketwarehouse) · Examiner les cages et le rapport informatique. Les flèches conduisent aux sbires puis aux administrateurs. Les dialogues des cages changent après la défaite du groupe.
3. En (27, 16), la première administratrice utilise Grotadmorv 52, Arbok 53 et Rafflesia 54. Après sa défaite, elle gagne l’interrupteur ou se tourne vers lui selon la position du joueur. Les deux flèches en (26, 20) et (27, 20) pointent désormais au nord. Le raccourci reste ouvert.
4. En (25, 11), le second administrateur utilise Nosferalto 53, Smogogo 54 et Démolosse 55. Il reconnaît le Badge Terre, comprend que Giovanni a dissous l’organisation et abandonne le dépôt. Il promet de retrouver Giovanni et de reformer la Team Rocket. Fondu, disparition du groupe et libération des Pokémon.
5. Gédéon reste en (27, 4). Son équipe réunit Voltorbe, Électrode, Magnéti, Magnéton et Porygon niveau 46. Sa défaite donne enfin le Saphir. Lui reparler avant puis après la réparation du réseau pour entendre ses deux réponses. La dernière évoque les cheveux rouges de l’enfant de Giovanni.

<a id="hoenn"></a>

### 12 · Île 1, mise en service

[Ciléo](#oneisland_pokemoncenter_1f) retire le Saphir du sac. Il remercie le joueur, se tourne vers la machine et place la gemme en (16, 4). Deux séries de gestes précèdent l’allumage de l’écran. La connexion avec Lanette réussit.

| État du Centre Réseau | Résultat et reprise |
|---|---|
| 0 → 1 | Présentation et commission. Le PC redevient disponible au port de l’Île 3. |
| 2 → 3 | Météorite remise, puis départ avec Léo. |
| 4 | Recherche du Rubis. Les sbires du Mont Braise deviennent accessibles au combat. |
| 5 | Passe Prisme obtenu. Ciléo rappelle la portée du passe jusqu’au retour du Saphir. |
| 6 | Réseau actif. Le dialogue de remerciement reste disponible jusqu’à la sortie. |
| 7 | À la prochaine entrée, Ciléo raconte des anecdotes sur Léo. |

Le script active `FLAG_SYS_CAN_LINK_WITH_RS`, retire le garde de la [Caverne Azurée](cerulean-cave.md), masque Olga chez elle et appelle `InitRoamer`. Le combat de [Mewtwo](mewtwo.md) reste une rencontre distincte.

<a id="annexes"></a>

## Quêtes annexes et retours

| Île | Rencontre | Déroulé et variantes |
|---|---|---|
| 1 | [Source chaude](#oneisland_kindleroad_emberspa) · [Sommet](#mtember_summit) | Le vieil homme donne Éclate-Roc. Sulfura occupe le sommet. Distinguer capture, défaite et fuite. |
| 2 | [Cap Falaise](#twoisland_capebrink_house) · [Maison](#twoisland_house) | La maîtresse examine le premier Pokémon et propose une capacité ultime compatible. Le spécialiste des capacités demande deux Petits Champis ou un Gros Champi. Vérifier les refus et les ressources insuffisantes. |
| 3 | [Tunnel](#threeisland_dunsparcetunnel) | Avant le Pokédex National, le prospecteur travaille face au mur. Après la mise à jour, la galerie traverse le rocher. Le prospecteur offre une Pépite. |
| 4 | [Pension](#fourisland_pokemondaycare) | Dépôt, reprise, prix et Œuf. Un Œuf en attente modifie la position du responsable dehors. |
| 5 | [Labyrinthe d’O](#fiveisland_waterlabyrinth) | Le premier Pokémon doit avoir atteint le palier maximal d’amitié. Prévoir une place pour l’Œuf de Togepi. L’homme garde l’Œuf si l’équipe est pleine. |
| 5 | [Mémorial](#fiveisland_memorialpillar) | Examiner le monument, proposer une Limonade et recevoir la CT42. La reprise du don tient compte du sac plein. |
| 5 | [Grotte Perdue](#fiveisland_lostcave_room10) → [Résidence](#fiveisland_resortgorgeous_house) | Selphy erre, s’approche et défie le joueur. Après sa défaite, retour en (39, 10). Elle demande à voir une espèce. Si le délai expire, elle change de demande. Le majordome rejoint le joueur selon son orientation. |
| 6 | [Forbuissons](#sixisland_patternbush) · [Maison](#sixisland_waterpath_house1) | Dresseurs et revanches dans les herbes. Sur l’Agualcanal, montrer un Scarhino et comparer sa taille au record. |
| 7 | [Tour Dresseurs](#trainertower_lobby) | Choix du défi, chronométrage, étages, interruption et résultat au [sommet](#trainertower_roof). Aucun de ces états ne commande le réseau. |
| 7 | [Clé Tanoby](#sevenisland_sevaultcanyon_tanobykey) → [Ruines](#sevenisland_tanobyruins) | Pousser les sept rochers sur les interrupteurs. Deux secousses et un grondement précèdent `FLAG_SYS_UNLOCKED_TANOBY_RUINS`. Les chambres des Zarbi deviennent actives. |

<a id="tests"></a>

## Parcours à vérifier lors du portage

- Accepter immédiatement, puis refaire le départ après un refus. Essayer les trois côtés de Léo au Centre. Comparer les présentations avant et après la Ligue, avec et sans Carte.
- Visiter le port de l’Île 3 avant la Salle de Jeu. Vérifier séparément le stockage, la dispute, le retour vers Kanto et la quête de Lostelle.
- Refuser la provocation, puis gagner depuis chacune des cinq colonnes. Contrôler la disparition du groupe et le don de la Guérison.
- Aborder Lostelle par le côté. Tester la poche à Baies pleine, puis le sac plein chez le père. Vérifier une seule remise de la Météorite. Tester les quatre entrées de la scène de retour.
- Comparer 59 et 60 espèces. Inverser les victoires du Mont Braise. Répondre deux fois non à Ciléo et vérifier l’échange unique des passes.
- Visiter l’Île 6 avant la 4. Vérifier la présence du scientifique, le rival et la porte. Revenir après Olga et examiner le Saphir de chaque côté.
- Tester l’entrepôt avant le vol, après le vol et après chaque administrateur. Sortir et revenir. Vérifier le raccourci, les cages et les deux réponses de Gédéon.
- Après le Saphir, comparer le dialogue immédiat à celui du retour. Vérifier la machine, Olga et le garde de la caverne. Terminer l’arc sans visiter l’Île 7.


<a id="index"></a>

## Index des cartes et dialogues

Référence locale [pret/pokefirered, révision ce6406d](https://github.com/pret/pokefirered/tree/ce6406d8c2eaf46d543c8a2606de0c3cb1951982). Les liens des blocs pointent vers leur ligne source. Les liens de carte ouvrent les placements et les textes. Les équipes proviennent de [trainers.h](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/src/data/trainers.h) et [trainer_parties.h](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/src/data/trainer_parties.h).

- **Lecture** · Choisir la carte puis le bloc nommé dans la colonne Entrée. Les blocs suivent l’ordre des fichiers. Les conditions déterminent lesquels jouent. Un appel revient à la ligne suivante. Un saut rejoint un autre bloc. Les variantes et les textes inutilisés ne sont pas des répliques successives.
- **Repères** · X croît vers l’est, Y vers le sud. Les positions initiales peuvent être remplacées à l’entrée. Un drapeau de masquage actif cache l’acteur. Une entrée nulle indique l’absence de script de conversation direct.
- **Mouvements** · Une flèche seule vaut une case. Un pivot, un regard ou un pas sur place ne déplace pas l’acteur. Les déplacements lancés avant la même attente se déroulent en parallèle. Les pauses conservent les valeurs du script. Voir les [mouvements communs](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/movement.inc).
- **Texte** · Les retours de ligne et les paragraphes reproduisent la mise en page GBA. ↳ indique un défilement. Les variables entre accolades sont remplies en jeu. Dans une adaptation Lua, laisser le moteur adapter la largeur. Les noms de bloc et de texte sont abrégés du préfixe local.
- **Combats** · « Défaite » désigne la réplique du dresseur battu. Pour les revanches, l’équipe indiquée est celle de l’identifiant de base. La sélection dynamique des revanches et des adversaires de la Tour relève du moteur.
- **Périmètre** · Cartes des sept îles et scènes liées à Kanto. Les menus génériques, les services communs aux autres régions, les modes multijoueurs, les dialogues générés en C et les destinations événementielles ne sont pas transcrits intégralement. Les effets sonores sont indiqués par leur identifiant. Vérification statique, sans exécution dans Eidos.

### Scènes principales

- **CinnabarIsland** · [Extérieur](#cinnabarisland) · [PokemonCenter 1F](#cinnabarisland_pokemoncenter_1f)
- **OneIsland** · [Harbor](#oneisland_harbor) · [Extérieur](#oneisland) · [PokemonCenter 1F](#oneisland_pokemoncenter_1f)
- **TwoIsland** · [Extérieur](#twoisland) · [JoyfulGameCorner](#twoisland_joyfulgamecorner)
- **ThreeIsland** · [Port](#threeisland_port) · [Extérieur](#threeisland) · [BondBridge](#threeisland_bondbridge) · [BerryForest](#threeisland_berryforest)
- **PalletTown** · [ProfessorOaksLab](#pallettown_professoroakslab)
- **VermilionCity** · [Extérieur](#vermilioncity)
- **MtEmber** · [Exterior](#mtember_exterior) · [RubyPath B3F](#mtember_rubypath_b3f) · [RubyPath B5F](#mtember_rubypath_b5f)
- **FourIsland** · [Extérieur](#fourisland) · [IcefallCave 1F](#fourisland_icefallcave_1f) · [IcefallCave Back](#fourisland_icefallcave_back) · [LoreleisHouse](#fourisland_loreleishouse)
- **SixIsland** · [PokemonCenter 1F](#sixisland_pokemoncenter_1f) · [RuinValley](#sixisland_ruinvalley) · [DottedHole 1F](#sixisland_dottedhole_1f) · [DottedHole B1F](#sixisland_dottedhole_b1f) · [DottedHole B2F](#sixisland_dottedhole_b2f) · [DottedHole B3F](#sixisland_dottedhole_b3f) · [DottedHole B4F](#sixisland_dottedhole_b4f) · [DottedHole SapphireRoom](#sixisland_dottedhole_sapphireroom)
- **FiveIsland** · [Meadow](#fiveisland_meadow) · [RocketWarehouse](#fiveisland_rocketwarehouse)

### Autres cartes

- **OneIsland** · [TreasureBeach](#oneisland_treasurebeach) · [House1](#oneisland_house1) · [KindleRoad](#oneisland_kindleroad) · [House2](#oneisland_house2) · [KindleRoad EmberSpa](#oneisland_kindleroad_emberspa) · [PokemonCenter 2F](#oneisland_pokemoncenter_2f)
- **MtEmber** · [RubyPath B2F Stairs](#mtember_rubypath_b2f_stairs) · [RubyPath B1F Stairs](#mtember_rubypath_b1f_stairs) · [Summit](#mtember_summit) · [RubyPath 1F](#mtember_rubypath_1f) · [RubyPath B1F](#mtember_rubypath_b1f) · [RubyPath B2F](#mtember_rubypath_b2f) · [SummitPath 2F](#mtember_summitpath_2f) · [RubyPath B4F](#mtember_rubypath_b4f)
- **TwoIsland** · [PokemonCenter 2F](#twoisland_pokemoncenter_2f) · [PokemonCenter 1F](#twoisland_pokemoncenter_1f) · [House](#twoisland_house) · [CapeBrink House](#twoisland_capebrink_house) · [Harbor](#twoisland_harbor)
- **ThreeIsland** · [PokemonCenter 1F](#threeisland_pokemoncenter_1f) · [PokemonCenter 2F](#threeisland_pokemoncenter_2f) · [House3](#threeisland_house3) · [House4](#threeisland_house4) · [DunsparceTunnel](#threeisland_dunsparcetunnel) · [House5](#threeisland_house5) · [House2](#threeisland_house2) · [Mart](#threeisland_mart) · [Harbor](#threeisland_harbor) · [House1](#threeisland_house1)
- **FourIsland** · [IcefallCave B1F](#fourisland_icefallcave_b1f) · [PokemonDayCare](#fourisland_pokemondaycare) · [Mart](#fourisland_mart) · [House2](#fourisland_house2) · [IcefallCave Entrance](#fourisland_icefallcave_entrance) · [Harbor](#fourisland_harbor) · [PokemonCenter 2F](#fourisland_pokemoncenter_2f) · [PokemonCenter 1F](#fourisland_pokemoncenter_1f) · [House1](#fourisland_house1)
- **FiveIsland** · [Harbor](#fiveisland_harbor) · [Extérieur](#fiveisland) · [LostCave Entrance](#fiveisland_lostcave_entrance) · [LostCave Room14](#fiveisland_lostcave_room14) · [ResortGorgeous](#fiveisland_resortgorgeous) · [LostCave Room13](#fiveisland_lostcave_room13) · [LostCave Room12](#fiveisland_lostcave_room12) · [LostCave Room4](#fiveisland_lostcave_room4) · [House1](#fiveisland_house1) · [MemorialPillar](#fiveisland_memorialpillar) · [LostCave Room10](#fiveisland_lostcave_room10) · [WaterLabyrinth](#fiveisland_waterlabyrinth) · [LostCave Room11](#fiveisland_lostcave_room11) · [LostCave Room1](#fiveisland_lostcave_room1) · [PokemonCenter 2F](#fiveisland_pokemoncenter_2f) · [House2](#fiveisland_house2) · [ResortGorgeous House](#fiveisland_resortgorgeous_house) · [PokemonCenter 1F](#fiveisland_pokemoncenter_1f)
- **SixIsland** · [WaterPath House2](#sixisland_waterpath_house2) · [PokemonCenter 2F](#sixisland_pokemoncenter_2f) · [WaterPath](#sixisland_waterpath) · [GreenPath](#sixisland_greenpath) · [OutcastIsland](#sixisland_outcastisland) · [Harbor](#sixisland_harbor) · [WaterPath House1](#sixisland_waterpath_house1) · [House](#sixisland_house) · [PatternBush](#sixisland_patternbush) · [AlteringCave](#sixisland_alteringcave) · [Extérieur](#sixisland) · [Mart](#sixisland_mart)
- **SevenIsland** · [House Room1](#sevenisland_house_room1) · [TanobyRuins](#sevenisland_tanobyruins) · [PokemonCenter 2F](#sevenisland_pokemoncenter_2f) · [SevaultCanyon](#sevenisland_sevaultcanyon) · [PokemonCenter 1F](#sevenisland_pokemoncenter_1f) · [Extérieur](#sevenisland) · [TanobyRuins MoneanChamber](#sevenisland_tanobyruins_moneanchamber) · [TanobyRuins RixyChamber](#sevenisland_tanobyruins_rixychamber) · [TanobyRuins WeepthChamber](#sevenisland_tanobyruins_weepthchamber) · [TrainerTower](#sevenisland_trainertower) · [TanobyRuins ScufibChamber](#sevenisland_tanobyruins_scufibchamber) · [TanobyRuins DilfordChamber](#sevenisland_tanobyruins_dilfordchamber) · [Harbor](#sevenisland_harbor) · [House Room2](#sevenisland_house_room2) · [SevaultCanyon House](#sevenisland_sevaultcanyon_house) · [SevaultCanyon Entrance](#sevenisland_sevaultcanyon_entrance) · [TanobyRuins LiptooChamber](#sevenisland_tanobyruins_liptoochamber) · [Mart](#sevenisland_mart) · [TanobyRuins ViapoisChamber](#sevenisland_tanobyruins_viapoischamber) · [SevaultCanyon TanobyKey](#sevenisland_sevaultcanyon_tanobykey)
- **TrainerTower** · [Roof](#trainertower_roof) · [3F](#trainertower_3f) · [Lobby](#trainertower_lobby) · [7F](#trainertower_7f) · [Elevator](#trainertower_elevator) · [4F](#trainertower_4f) · [5F](#trainertower_5f) · [6F](#trainertower_6f) · [8F](#trainertower_8f) · [2F](#trainertower_2f) · [1F](#trainertower_1f)

## CinnabarIsland

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/CinnabarIsland/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/CinnabarIsland/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 20, 7 | `CINNABAR_BILL` | `FACE_RIGHT` | `0x0` | `FLAG_HIDE_CINNABAR_BILL` |
| 23, 7 | `CINNABAR_SEAGALLOP` | `FACE_LEFT` | `0x0` | `FLAG_HIDE_CINNABAR_SEAGALLOP` |

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/CinnabarIsland/scripts.inc#L1)**

1. `map_script MAP_SCRIPT_ON_TRANSITION, CinnabarIsland_OnTransition`
2. `map_script MAP_SCRIPT_ON_FRAME_TABLE, CinnabarIsland_OnFrame`

**[OnTransition](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/CinnabarIsland/scripts.inc#L6)**

1. `setworldmapflag FLAG_WORLD_MAP_CINNABAR_ISLAND`
2. Appeler · `CheckUnlockGym`
3. `call_if_eq VAR_MAP_SCENE_CINNABAR_ISLAND, 1, ReadyObjectsSailToOneIsland`
4. `call_if_eq VAR_MAP_SCENE_CINNABAR_ISLAND, 3, ReadyObjectsReturnFromSeviiIslands`
5. `call_if_eq VAR_MAP_SCENE_CINNABAR_ISLAND_2, 1, ReadyObjectsSailToOneIslandFromPokeCenter`

**[ReadyObjectsSailToOneIslandFromPokeCenter](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/CinnabarIsland/scripts.inc#L14)**

1. `savebgm MUS_FOLLOW_ME`
2. Activer · `FLAG_TEMP_2`
3. Placer · `CINNABAR_BILL, 15, 12`
4. Posture · `CINNABAR_BILL, MOVEMENT_TYPE_FACE_LEFT`
5. Placer · `CINNABAR_SEAGALLOP, 30, 12`

**[ReadyObjectsSailToOneIsland](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/CinnabarIsland/scripts.inc#L22)**

1. `getplayerxy VAR_0x8004, VAR_0x8005`
2. `goto_if_ge VAR_0x8004, 18, MoveSeagallopDown`
3. Activer · `FLAG_TEMP_2`
4. Placer · `CINNABAR_BILL, 18, 12`
5. Posture · `CINNABAR_BILL, MOVEMENT_TYPE_FACE_UP`
6. Placer · `CINNABAR_SEAGALLOP, 30, 12`

**[MoveSeagallopDown](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/CinnabarIsland/scripts.inc#L31)**

1. Placer · `CINNABAR_SEAGALLOP, 30, 8`

**[ReadyObjectsReturnFromSeviiIslands](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/CinnabarIsland/scripts.inc#L35)**

1. Placer · `CINNABAR_BILL, 21, 8`
2. Posture · `CINNABAR_BILL, MOVEMENT_TYPE_FACE_UP`

**[CheckUnlockGym](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/CinnabarIsland/scripts.inc#L40)**

1. `goto_if_set FLAG_HIDE_POKEMON_MANSION_B1F_SECRET_KEY, UnlockGym`

**[UnlockGym](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/CinnabarIsland/scripts.inc#L44)**

1. État · `VAR_TEMP_1, 1`

**[OnFrame](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/CinnabarIsland/scripts.inc#L48)**

1. `map_script_2 VAR_MAP_SCENE_CINNABAR_ISLAND_2, 1, ExitPokeCenterForOneIsland`
2. `map_script_2 VAR_MAP_SCENE_CINNABAR_ISLAND, 1, BillScene`
3. `map_script_2 VAR_MAP_SCENE_CINNABAR_ISLAND, 3, ReturnFromSeviiIslands`

**[ExitPokeCenterForOneIsland](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/CinnabarIsland/scripts.inc#L54)**

1. Désactiver · `FLAG_DONT_TRANSITION_MUSIC`
2. `savebgm MUS_DUMMY`
3. État · `VAR_MAP_SCENE_CINNABAR_ISLAND_2, 2`
4. Pause · `20`
5. Appeler · `SailToOneIsland`

**[ReturnFromSeviiIslands](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/CinnabarIsland/scripts.inc#L65)**

1. Texte · `IfYouHaveTriPassYouCanGoAgain`<br>Hey, wasn't that a long cruise?<br><br>My buddy CELIO seemed to enjoy<br>your company.<br><br>I'm sure he'd welcome you if you<br>were to visit him again.<br><br>If you have a TRI-PASS, you can<br>always take a ferry there from<br>↳ VERMILION PORT.<br><br>All right, thanks for your company!
2. Fermer la boîte
3. **CINNABAR_BILL** · ↓ ×6
4. Attendre la fin des mouvements
5. Retirer · `CINNABAR_BILL`
6. État · `VAR_MAP_SCENE_CINNABAR_ISLAND, 4`
7. Activer · `FLAG_HIDE_TWO_ISLAND_GAME_CORNER_LOSTELLE`
8. Désactiver · `FLAG_HIDE_LOSTELLE_IN_HER_HOME`

**[BillScene](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/CinnabarIsland/scripts.inc#L88)**

1. `call_if_unset FLAG_TEMP_2, BillFacePlayer1`
2. `call_if_set FLAG_TEMP_2, BillFacePlayer2`
3. `playse SE_PIN`
4. **CINNABAR_BILL** · !
5. Attendre la fin des mouvements
6. **CINNABAR_BILL** · pause 16 ×3
7. Attendre la fin des mouvements
8. `call_if_unset FLAG_TEMP_2, BillApproachPlayer1`
9. `call_if_set FLAG_TEMP_2, BillApproachPlayer2`
10. Texte · `HeyIfItIsntPlayer`<br>Huh?<br>Hey, if it isn't {PLAYER}!
11. `msgbox ComeWithMeToOneIsland, MSGBOX_YESNO`
12. Texte · `ComeWithMeToOneIsland`<br>Look, it's me, BILL.<br>Long time no see!<br><br>I hope you're still using my<br>PC system.<br><br>Well, listen, since we met up here,<br>how about spending time with me?<br><br>There's this little island in the far<br>south called ONE ISLAND.<br><br>A friend invited me, so I'm on my<br>way out there.<br><br>How about it?<br>Do you feel like coming with me?
13. `goto_if_eq VAR_RESULT, YES, AgreeSailToOneIsland`
14. `goto_if_eq VAR_RESULT, NO, DeclineSailToOneIsland`

**[BillFacePlayer1](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/CinnabarIsland/scripts.inc#L106)**

1. **CINNABAR_BILL** · pivot ↑
2. Attendre la fin des mouvements

**[BillFacePlayer2](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/CinnabarIsland/scripts.inc#L111)**

1. **CINNABAR_BILL** · pivot ←
2. Attendre la fin des mouvements

**[BillApproachPlayer1](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/CinnabarIsland/scripts.inc#L116)**

1. **CINNABAR_BILL** · ↑
2. Attendre la fin des mouvements

**[BillApproachPlayer2](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/CinnabarIsland/scripts.inc#L121)**

1. **CINNABAR_BILL** · ← ×3
2. Attendre la fin des mouvements
3. **PLAYER** · pivot →
4. Attendre la fin des mouvements

**[AgreeSailToOneIsland](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/CinnabarIsland/scripts.inc#L128)**

1. Texte · `AllRightLetsGo`<br>All right, then.<br>Let's go!
2. Fermer la boîte
3. Appeler · `SailToOneIsland`

**[DeclineSailToOneIsland](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/CinnabarIsland/scripts.inc#L135)**

1. Texte · `IllBeWaitingInPokeCenter`<br>What, are you too busy?<br><br>Well, all right.<br>The boat hasn't arrived yet anyway.<br><br>I'll be waiting at the POKéMON<br>CENTER over there.<br><br>Come see me when you're done with<br>your business here.
2. Fermer la boîte
3. `call_if_unset FLAG_TEMP_2, BillExitToPokeCenter`
4. `call_if_set FLAG_TEMP_2, BillReturnToPokeCenter`
5. Retirer · `CINNABAR_BILL`
6. État · `VAR_MAP_SCENE_CINNABAR_ISLAND, 2`
7. Désactiver · `FLAG_HIDE_CINNABAR_POKECENTER_BILL`

**[BillExitToPokeCenter](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/CinnabarIsland/scripts.inc#L146)**

1. **CINNABAR_BILL** · → · ↓ ×6
2. Attendre la fin des mouvements

**[BillReturnToPokeCenter](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/CinnabarIsland/scripts.inc#L161)**

1. **PLAYER** · ← · pivot →
2. **CINNABAR_BILL** · pause 16 · ← · pivot ↑
3. Attendre la fin des mouvements
4. `opendoor 14, 11`
5. Attendre la porte
6. **CINNABAR_BILL** · ↑ · pause 4 · masquer
7. Attendre la fin des mouvements
8. `closedoor 14, 11`
9. Attendre la porte

**[SailToOneIsland](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/CinnabarIsland/scripts.inc#L191)**

1. `call_if_set FLAG_TEMP_2, ApproachShore`
2. Faire apparaître · `CINNABAR_SEAGALLOP`
3. `call_if_unset FLAG_TEMP_2, BoatArrive`
4. `call_if_set FLAG_TEMP_2, BoatArriveExitedPokeCenter`
5. Texte · `MyPalsBoatArrived`<br>Looks like my pal's boat arrived,<br>too.<br><br>He sent it specially here to<br>CINNABAR to pick me up.
6. Fermer la boîte
7. `call_if_unset FLAG_TEMP_2, BoardBoat`
8. `call_if_set FLAG_TEMP_2, BoardBoatExitedPokeCenter`
9. État · `VAR_MAP_SCENE_CINNABAR_ISLAND, 2`
10. Retirer · `CINNABAR_BILL`
11. Pause · `40`
12. Activer · `FLAG_HIDE_CINNABAR_SEAGALLOP`
13. État · `VAR_MAP_SCENE_ONE_ISLAND_HARBOR, 1`
14. État · `VAR_0x8004, SEAGALLOP_CINNABAR_ISLAND`
15. État · `VAR_0x8006, SEAGALLOP_ONE_ISLAND`
16. Rejoindre · `EventScript_SetSail`

**[ApproachShore](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/CinnabarIsland/scripts.inc#L210)**

1. **CINNABAR_BILL** · → ×6
2. **PLAYER** · → ×6
3. Attendre la fin des mouvements

**[BoatArrive](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/CinnabarIsland/scripts.inc#L216)**

1. **CINNABAR_BILL** · pause 16 ×2 · pause 8 · pivot →
2. **CINNABAR_SEAGALLOP** · pause 16 ×2 · rapide ← ×2 · ← · slower_← ×2
3. Attendre la fin des mouvements

**[BoatArriveExitedPokeCenter](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/CinnabarIsland/scripts.inc#L222)**

1. **CINNABAR_SEAGALLOP** · pause 16 ×2 · rapide ← ×2 · ← · slower_← ×2
2. Attendre la fin des mouvements

**[BoardBoat](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/CinnabarIsland/scripts.inc#L227)**

1. **CINNABAR_BILL** · → · ↓ ×2 · → · pause 4 · masquer
2. **PLAYER** · ↓ · → · ↓ ×2 · pivot → · pause 4 · → · pause 4 · masquer
3. Attendre la fin des mouvements

**[BoardBoatExitedPokeCenter](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/CinnabarIsland/scripts.inc#L233)**

1. **CINNABAR_BILL** · → · pause 4 · masquer
2. **PLAYER** · → · pause 4 · → · pause 4 · masquer
3. Attendre la fin des mouvements

## CinnabarIsland_PokemonCenter_1F

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/CinnabarIsland_PokemonCenter_1F/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/CinnabarIsland_PokemonCenter_1F/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 11, 5 | `CINNABAR_POKEMON_CENTER_BILL` | `FACE_DOWN` | `Bill` | `FLAG_HIDE_CINNABAR_POKECENTER_BILL` |

**[Bill](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/CinnabarIsland_PokemonCenter_1F/scripts.inc#L29)**

1. Se tourner vers le joueur
2. `msgbox ReadyToSailToOneIsland, MSGBOX_YESNO`
3. Texte · `ReadyToSailToOneIsland`<br>BILL: Hey, you kept me waiting!<br>Ready to set sail to ONE ISLAND?
4. `goto_if_eq VAR_RESULT, NO, NotReadyToSail`
5. Texte · `LetsGo`<br>Well, that's it.<br>Let's go!
6. Fermer la boîte
7. `playbgm MUS_FOLLOW_ME, 1`
8. `savebgm MUS_FOLLOW_ME`
9. Activer · `FLAG_DONT_TRANSITION_MUSIC`
10. Activer · `FLAG_HIDE_CINNABAR_POKECENTER_BILL`
11. Pause · `20`
12. `call_if_eq VAR_FACING, DIR_SOUTH, ExitWithBillSouth`
13. `call_if_eq VAR_FACING, DIR_EAST, ExitWithBillEast`
14. `call_if_eq VAR_FACING, DIR_WEST, ExitWithBillWest`
15. Retirer · `CINNABAR_POKEMON_CENTER_BILL`
16. État · `VAR_MAP_SCENE_CINNABAR_ISLAND_2, 1`
17. Désactiver · `FLAG_HIDE_CINNABAR_BILL`
18. Transfert · `MAP_CINNABAR_ISLAND, 14, 11`

**[ExitWithBillSouth](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/CinnabarIsland_PokemonCenter_1F/scripts.inc#L52)**

1. **CINNABAR_POKEMON_CENTER_BILL** · ← ×4 · ↓ ×3 · pause 8 · masquer
2. **PLAYER** · ↓ · ← ×4 · ↓ ×2 · pause 16 · ↓
3. Attendre la fin des mouvements

**[ExitWithBillEast](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/CinnabarIsland_PokemonCenter_1F/scripts.inc#L58)**

1. **CINNABAR_POKEMON_CENTER_BILL** · ↑ · ← ×2 · ↓ · ← ×2 · ↓ ×3 · pause 8 · masquer
2. **PLAYER** · pause 16 ×3 · regard ← · pause 16 · ← ×3 · ↓ ×2 · pause 8 · ↓ · pause 8 · masquer
3. Attendre la fin des mouvements

**[ExitWithBillWest](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/CinnabarIsland_PokemonCenter_1F/scripts.inc#L64)**

1. **CINNABAR_POKEMON_CENTER_BILL** · ← ×4 · ↓ ×3 · pause 8 · masquer
2. **PLAYER** · ← ×5 · ↓ ×2 · pause 16 · ↓
3. Attendre la fin des mouvements

**[NotReadyToSail](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/CinnabarIsland_PokemonCenter_1F/scripts.inc#L70)**

1. Texte · `OhNotDoneYet`<br>Oh, you're still not done yet?

## OneIsland_Harbor

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_Harbor/map.json)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 8, 9 | `SEAGALLOP` | `FACE_DOWN` | `0x0` | `0` |
| 8, 6 | `SAILOR` | `FACE_UP` | `Sailor` | `0` |

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_Harbor/scripts.inc#L1)**

1. `map_script MAP_SCRIPT_ON_WARP_INTO_MAP_TABLE, OneIsland_Harbor_OnWarp`
2. `map_script MAP_SCRIPT_ON_FRAME_TABLE, OneIsland_Harbor_OnFrame`

**[OnWarp](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_Harbor/scripts.inc#L6)**

1. `map_script_2 VAR_MAP_SCENE_ONE_ISLAND_HARBOR, 1, TurnPlayerNorth`

**[TurnPlayerNorth](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_Harbor/scripts.inc#L10)**

1. `turnobject PLAYER, DIR_NORTH`

**[OnFrame](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_Harbor/scripts.inc#L14)**

1. `map_script_2 VAR_MAP_SCENE_ONE_ISLAND_HARBOR, 1, PlayerEnterHarborFirstTime`

**[PlayerEnterHarborFirstTime](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_Harbor/scripts.inc#L18)**

1. **PLAYER** · ↑ ×3
2. Attendre la fin des mouvements
3. État · `VAR_MAP_SCENE_ONE_ISLAND_HARBOR, 2`
4. Transfert · `MAP_ONE_ISLAND, 12, 18`

**[Sailor](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_Harbor/scripts.inc#L35)**

1. Se tourner vers le joueur
2. Texte · `WhereDoYouWantToSail`<br>Ahoy, there!<br>Where do you want to sail?
3. État · `VAR_0x8004, SEAGALLOP_ONE_ISLAND`
4. Rejoindre · `EventScript_ChooseDestFromOneIsland`

## OneIsland

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 12, 16 | `ONE_ISLAND_BILL` | `FACE_DOWN` | `0x0` | `FLAG_HIDE_ONE_ISLAND_BILL` |
| 16, 12 | `OLD_MAN_1` | `WANDER_AROUND (1, 1)` | `OldMan` | `0` |
| 13, 9 | `BALDING_MAN` | `FACE_DOWN_AND_UP` | `BaldingMan` | `0` |
| 14, 13 | `sign` | `—` | `IslandSign` | `—` |
| 15, 6 | `sign` | `—` | `PokemonNetCenterSign` | `—` |

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland/scripts.inc#L1)**

1. `map_script MAP_SCRIPT_ON_TRANSITION, OneIsland_OnTransition`
2. `map_script MAP_SCRIPT_ON_FRAME_TABLE, OneIsland_OnFrame`

**[OnTransition](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland/scripts.inc#L6)**

1. `setworldmapflag FLAG_WORLD_MAP_ONE_ISLAND`

**[OnFrame](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland/scripts.inc#L10)**

1. `map_script_2 VAR_MAP_SCENE_ONE_ISLAND_HARBOR, 2, EnterOneIslandFirstTime`

**[EnterOneIslandFirstTime](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland/scripts.inc#L14)**

1. **PLAYER** · ↑
2. Attendre la fin des mouvements
3. Texte · `BillLetsGoSeeCelio`<br>BILL: Here we are!<br>This is ONE ISLAND.<br><br>There are several islands around<br>here, and this is one of them.<br><br>My friend CELIO sent the boat to<br>fetch me here.<br><br>He's in charge of the island's PC<br>network by his lonesome.<br><br>…Why am I telling you this now?<br>Let's just go see CELIO!
4. Fermer la boîte
5. **ONE_ISLAND_BILL** · ↑ ×4 · → ×2 · ↑ ×6
6. **PLAYER** · ↑ ×5 · → ×2 · ↑ ×5
7. Attendre la fin des mouvements
8. `opendoor 14, 5`
9. Attendre la porte
10. **ONE_ISLAND_BILL** · ↑ · masquer
11. **PLAYER** · ↑ ×2 · masquer
12. Attendre la fin des mouvements
13. `closedoor 14, 5`
14. Attendre la porte
15. Retirer · `ONE_ISLAND_BILL`
16. État · `VAR_MAP_SCENE_ONE_ISLAND_HARBOR, 3`
17. Transfert · `MAP_ONE_ISLAND_POKEMON_CENTER_1F, 9, 9`

**[OldMan](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland/scripts.inc#L77)**

1. Se tourner vers le joueur
2. `goto_if_set FLAG_SYS_CAN_LINK_WITH_RS, OldManLinkHoenn`
3. `goto_if_set FLAG_SEVII_DETOUR_FINISHED, OldManLinkKanto`
4. Texte · `LuckyToHaveCelioHere`<br>Here we are on an island smack in<br>the middle of nowhere.<br><br>We're lucky to have an upstanding<br>young man like CELIO here.<br><br>My granddaughter was in a tizzy<br>over CELIO's friend.<br><br>Something about a famous<br>POKéMANIAC?<br><br>I'm not sure what that means, but<br>CELIO is quite the man!

**[OldManLinkKanto](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland/scripts.inc#L86)**

1. Texte · `HavePCLinkageWithKanto`<br>My granddaughter was in a tizzy<br>over a new breakthrough.<br><br>She said we now have PC linkage<br>with people in KANTO.<br><br>I'm not sure what that means, but<br>CELIO is quite the man!

**[OldManLinkHoenn](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland/scripts.inc#L91)**

1. Texte · `HavePCLinkageWithHoenn`<br>My granddaughter was in a tizzy<br>over a new breakthrough.<br><br>She said we finally have PC linkage<br>with people in HOENN.<br><br>I'm not sure what that means, but<br>CELIO is quite the man.<br><br>He would make a fine husband for<br>my granddaughter!

**[BaldingMan](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland/scripts.inc#L96)**

1. Texte · `IsntWarmClimateHereGreat`<br>Hi, sight-seeing, are you?<br>Isn't the warm climate here great?

**[IslandSign](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland/scripts.inc#L100)**

1. Texte · `IslandSign`<br>ONE ISLAND<br>Friends Gather at Knot Island

**[PokemonNetCenterSign](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland/scripts.inc#L104)**

1. Texte · `PokemonNetCenterSign`<br>Expanding the POKéMON World!<br>POKéMON NET CENTER

**Textes locaux sans appel direct dans les blocs ci-dessus**

- `WhereDoYouWantToSail`<br>Ahoy, there!<br>Where do you want to sail?
- `ReturnToCinnabar`<br>グレンタウンに　もどりますか？

## OneIsland_PokemonCenter_1F

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_PokemonCenter_1F/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_PokemonCenter_1F/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 5, 2 | `ONE_ISLAND_NURSE` | `FACE_DOWN` | `Nurse` | `0` |
| 14, 6 | `ONE_ISLAND_POKEMON_CENTER_BILL` | `FACE_UP` | `Bill` | `FLAG_HIDE_ONE_ISLAND_POKECENTER_BILL` |
| 15, 6 | `CELIO` | `FACE_UP` | `Celio` | `FLAG_HIDE_ONE_ISLAND_POKECENTER_CELIO` |
| 6, 8 | `LITTLE_BOY` | `WANDER_AROUND (1, 1)` | `LittleBoy` | `0` |
| 3, 7 | `HIKER` | `FACE_DOWN` | `Hiker` | `0` |
| 7, 4 | `CRUSH_GIRL` | `FACE_RIGHT` | `CrushGirl` | `0` |
| 12, 6 | `trigger` | `—` | `LeaveOneIslandTriggerTop` | `VAR_MAP_SCENE_ONE_ISLAND_POKEMON_CENTER_1F = 2` |
| 12, 7 | `trigger` | `—` | `LeaveOneIslandTriggerMidTop` | `VAR_MAP_SCENE_ONE_ISLAND_POKEMON_CENTER_1F = 2` |
| 12, 8 | `trigger` | `—` | `LeaveOneIslandTriggerMidBottom` | `VAR_MAP_SCENE_ONE_ISLAND_POKEMON_CENTER_1F = 2` |
| 12, 9 | `trigger` | `—` | `LeaveOneIslandTriggerBottom` | `VAR_MAP_SCENE_ONE_ISLAND_POKEMON_CENTER_1F = 2` |
| 12, 2 | `sign` | `—` | `NetworkMachine` | `—` |
| 12, 3 | `sign` | `—` | `NetworkMachine` | `—` |
| 12, 4 | `sign` | `—` | `NetworkMachine` | `—` |
| 12, 5 | `sign` | `—` | `NetworkMachine` | `—` |
| 13, 5 | `sign` | `—` | `NetworkMachine` | `—` |
| 15, 5 | `sign` | `—` | `NetworkMachine` | `—` |
| 14, 5 | `sign` | `—` | `NetworkMachine` | `—` |
| 16, 5 | `sign` | `—` | `NetworkMachine` | `—` |
| 17, 5 | `sign` | `—` | `NetworkMachine` | `—` |

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_PokemonCenter_1F/scripts.inc#L1)**

1. `map_script MAP_SCRIPT_ON_TRANSITION, OneIsland_PokemonCenter_1F_OnTransition`
2. `map_script MAP_SCRIPT_ON_RESUME, CableClub_OnResume`
3. `map_script MAP_SCRIPT_ON_LOAD, OneIsland_PokemonCenter_1F_OnLoad`
4. `map_script MAP_SCRIPT_ON_FRAME_TABLE, OneIsland_PokemonCenter_1F_OnFrame`

**[OnLoad](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_PokemonCenter_1F/scripts.inc#L8)**

1. `call_if_ge VAR_MAP_SCENE_ONE_ISLAND_POKEMON_CENTER_1F, 5, SetRubyMetatile`
2. `call_if_set FLAG_SYS_CAN_LINK_WITH_RS, SetNetworkMachineOn`

**[SetRubyMetatile](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_PokemonCenter_1F/scripts.inc#L13)**

1. `setmetatile 13, 4, METATILE_PokemonCenter_NetworkMachine_Ruby, 1`

**[SetSapphireMetatile](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_PokemonCenter_1F/scripts.inc#L17)**

1. `setmetatile 16, 4, METATILE_PokemonCenter_NetworkMachine_Sapphire, 1`

**[SetNetworkMachineOn](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_PokemonCenter_1F/scripts.inc#L21)**

1. Appeler · `SetSapphireMetatile`
2. `setmetatile 14, 4, METATILE_PokemonCenter_NetworkMachine_ScreenLeft_On, 1`
3. `setmetatile 15, 4, METATILE_PokemonCenter_NetworkMachine_ScreenRight_On, 1`

**[OnTransition](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_PokemonCenter_1F/scripts.inc#L27)**

1. `setrespawn HEAL_LOCATION_ONE_ISLAND`
2. `call_if_eq VAR_MAP_SCENE_ONE_ISLAND_POKEMON_CENTER_1F, 6, SetCelioQuestDone`
3. `call_if_eq VAR_MAP_SCENE_ONE_ISLAND_POKEMON_CENTER_1F, 0, SetBillCelioFirstMeetingPos`
4. `call_if_eq VAR_MAP_SCENE_ONE_ISLAND_POKEMON_CENTER_1F, 2, SetBillCelioReadyToLeavePos`

**[SetCelioQuestDone](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_PokemonCenter_1F/scripts.inc#L34)**

1. État · `VAR_MAP_SCENE_ONE_ISLAND_POKEMON_CENTER_1F, 7`

**[SetBillCelioFirstMeetingPos](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_PokemonCenter_1F/scripts.inc#L38)**

1. Placer · `ONE_ISLAND_POKEMON_CENTER_BILL, 9, 8`
2. Posture · `ONE_ISLAND_POKEMON_CENTER_BILL, MOVEMENT_TYPE_FACE_UP`
3. Placer · `CELIO, 15, 6`
4. Posture · `CELIO, MOVEMENT_TYPE_FACE_UP`

**[SetBillCelioReadyToLeavePos](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_PokemonCenter_1F/scripts.inc#L45)**

1. Placer · `ONE_ISLAND_POKEMON_CENTER_BILL, 14, 7`
2. Posture · `ONE_ISLAND_POKEMON_CENTER_BILL, MOVEMENT_TYPE_FACE_LEFT`
3. Placer · `CELIO, 14, 8`
4. Posture · `CELIO, MOVEMENT_TYPE_FACE_LEFT`

**[OnFrame](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_PokemonCenter_1F/scripts.inc#L52)**

1. `map_script_2 VAR_MAP_SCENE_ONE_ISLAND_POKEMON_CENTER_1F, 0, MeetCelioScene`

**[MeetCelioScene](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_PokemonCenter_1F/scripts.inc#L56)**

1. **PLAYER** · ↑ ×2 · → ×5 · pivot ↑
2. **ONE_ISLAND_POKEMON_CENTER_BILL** · ↑ · → ×5 · ↑ · pivot →
3. Attendre la fin des mouvements
4. Texte · `BillHeyThereCelio`<br>BILL: Hey, there!<br>CELIO!
5. **PLAYER** · pivot →
6. Attendre la fin des mouvements
7. `playse SE_PIN`
8. **CELIO** · !
9. Attendre la fin des mouvements
10. **CELIO** · pivot ←
11. Attendre la fin des mouvements
12. **CELIO** · pause 16 ×3
13. Attendre la fin des mouvements
14. Texte · `CelioCantBelieveYouCameOut`<br>CELIO: BILL!<br>I can't believe you came out here.
15. Texte · `BillHowsYourResearchComing`<br>BILL: Well, absolutely!<br>How's your research coming along?<br><br>…Oh, wait a sec.
16. **ONE_ISLAND_POKEMON_CENTER_BILL** · pivot ↓
17. **PLAYER** · pivot ↑
18. Attendre la fin des mouvements
19. Texte · `ThisIsMyBuddyCelio`<br>{PLAYER}, this is my buddy CELIO.<br>He's one dedicated PC MANIAC!
20. **ONE_ISLAND_POKEMON_CENTER_BILL** · pivot →
21. Attendre la fin des mouvements
22. **PLAYER** · pivot →
23. Attendre la fin des mouvements
24. `call_if_set FLAG_SYS_GAME_CLEAR, IntroducePlayerChamp`
25. `call_if_unset FLAG_SYS_GAME_CLEAR, IntroducePlayerNotChamp`
26. **CELIO** · pivot ↓
27. Attendre la fin des mouvements
28. Texte · `CelioThatsReallyImpressive`<br>CELIO: That's really impressive.<br><br>I hate to say it, but I have zero<br>aptitude for battling.<br><br>Anyways, I'm glad to meet you.
29. Texte · `BillBringMeUpToSpeed`<br>BILL: So, bring me up to speed.<br>How's your machine running?
30. **CELIO** · pivot ←
31. Attendre la fin des mouvements
32. Texte · `CelioPCsCantLinkWithYours`<br>CELIO: It's running fine, but we're<br>too remote out here.<br><br>The PCs on this island just can't<br>link with your PC, BILL.
33. Fermer la boîte
34. **ONE_ISLAND_POKEMON_CENTER_BILL** · pivot ↑
35. Attendre la fin des mouvements
36. Texte · `BillLetMeHelpYou`<br>BILL: Oh, yeah?<br>Okay, let me take a look-see.<br><br>…Hang on here…<br>I think we can make it work.<br>↳ Let me help you, okay?
37. **ONE_ISLAND_POKEMON_CENTER_BILL** · pivot ↓
38. Attendre la fin des mouvements
39. **PLAYER** · pivot ↑
40. Attendre la fin des mouvements
41. Texte · `CanYouDeliverThisMeteoritePlayer`<br>{PLAYER}, can I get you to wait for<br>me just a bit?<br><br>…Actually, can I get you to do<br>me a favor?<br><br>The island next to this one's<br>called TWO ISLAND.<br><br>There's a guy there that runs<br>a GAME CORNER.<br><br>He has this thing for rare rocks<br>and gems.<br><br>We keep in touch, being fellow<br>maniacs.<br><br>So, can I get you to deliver this<br>METEORITE to him?
42. Réception · `AcceptedMeteoriteFromBill, ITEM_METEORITE, 1, MUS_OBTAIN_KEY_ITEM`
43. Texte · `AcceptedMeteoriteFromBill`<br>{PLAYER} accepted the METEORITE<br>from BILL.
44. `additem ITEM_METEORITE`
45. **CELIO** · pivot ↓
46. Attendre la fin des mouvements
47. Texte · `CelioPleaseTakeThis`<br>CELIO: {PLAYER}, if you are going<br>to TWO ISLAND, please take this.
48. Don · `ObtainedTriPass, ITEM_TRI_PASS, 1, MUS_OBTAIN_KEY_ITEM`
49. Texte · `ObtainedTriPass`<br>Obtained the TRI-PASS!
50. Texte · `PassLetsYouTravelBetweenIslands`<br>It's a PASS for the ferry service<br>serving the local islands.<br><br>It will let you travel between the<br>ISLANDS ONE, TWO, and THREE.<br><br>Oh, you should have this, too.
51. `call_if_ge VAR_MAP_SCENE_PALLET_TOWN_RIVALS_HOUSE, 2, ReceiveTownMapPage`
52. `call_if_lt VAR_MAP_SCENE_PALLET_TOWN_RIVALS_HOUSE, 2, ReceiveTownMap`
53. Activer · `FLAG_SYS_SEVII_MAP_123`
54. Texte · `BillCatchYouLater`<br>BILL: I'll catch you later!<br>Say hi to the guy for me!
55. Fermer la boîte
56. **ONE_ISLAND_POKEMON_CENTER_BILL** · pivot ↑
57. Attendre la fin des mouvements
58. **CELIO** · pivot ↑
59. Attendre la fin des mouvements
60. Activer · `FLAG_SYS_PC_STORAGE_DISABLED`
61. État · `VAR_MAP_SCENE_ONE_ISLAND_POKEMON_CENTER_1F, 1`

**[IntroducePlayerChamp](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_PokemonCenter_1F/scripts.inc#L121)**

1. Texte · `PlayerIsReigningPokemonChamp`<br>CELIO, this is {PLAYER}, the<br>reigning POKéMON CHAMP!

**[IntroducePlayerNotChamp](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_PokemonCenter_1F/scripts.inc#L125)**

1. Texte · `PlayerIsRisingPokemonChamp`<br>CELIO, this is {PLAYER}, a rising<br>contender as the POKéMON CHAMP!

**[ReceiveTownMapPage](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_PokemonCenter_1F/scripts.inc#L129)**

1. `playfanfare MUS_OBTAIN_KEY_ITEM`
2. Texte · `ReceivedExtraPageForTownMap`<br>{PLAYER} received an extra page<br>for the TOWN MAP!
3. Appeler · `EventScript_RestorePrevTextColor`

**[ReceiveTownMap](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_PokemonCenter_1F/scripts.inc#L138)**

1. Activer · `FLAG_HIDE_TOWN_MAP`
2. État · `VAR_MAP_SCENE_PALLET_TOWN_RIVALS_HOUSE, 2`
3. Don · `ReceivedTownMap, ITEM_TOWN_MAP, 1, MUS_OBTAIN_KEY_ITEM`
4. Texte · `ReceivedTownMap`<br>{PLAYER} received<br>a TOWN MAP!

**[Nurse](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_PokemonCenter_1F/scripts.inc#L177)**

1. Se tourner vers le joueur
2. Appeler · `EventScript_PkmnCenterNurse`

**[Bill](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_PokemonCenter_1F/scripts.inc#L184)**

1. `goto_if_set FLAG_SEVII_DETOUR_FINISHED, BillGoTakeStroll`
2. Texte · `HmmHowAboutLikeThis`<br>Hmm…<br><br>How about we try this like this…

**[BillGoTakeStroll](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_PokemonCenter_1F/scripts.inc#L191)**

1. **ONE_ISLAND_POKEMON_CENTER_BILL** · face au joueur
2. Attendre la fin des mouvements
3. Texte · `GotPCWorkingStrollAWhileMore`<br>Oh, hey, {PLAYER}!<br><br>Did you see?<br>We got the PC working!<br><br>I've got a few things to show<br>CELIO here.<br><br>Can you go out on a stroll or<br>something for a while more?

**[Celio](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_PokemonCenter_1F/scripts.inc#L198)**

1. Se tourner vers le joueur
2. `goto_if_eq VAR_MAP_SCENE_ONE_ISLAND_POKEMON_CENTER_1F, 7, CelioGiveBillFact`
3. `goto_if_eq VAR_MAP_SCENE_ONE_ISLAND_POKEMON_CENTER_1F, 6, CelioJustGivenSapphire`
4. `goto_if_set FLAG_RECOVERED_SAPPHIRE, GiveCelioSapphire`
5. `goto_if_eq VAR_MAP_SCENE_ONE_ISLAND_POKEMON_CENTER_1F, 5, ExplainRainbowPass`
6. `goto_if_set FLAG_GOT_RUBY, GiveCelioRuby`
7. `goto_if_eq VAR_MAP_SCENE_ONE_ISLAND_POKEMON_CENTER_1F, 4, CelioWaitingForRuby`
8. `specialvar VAR_RESULT, IsNationalPokedexEnabled`
9. `goto_if_eq VAR_RESULT, TRUE, CelioRequestRuby`
10. `goto_if_eq VAR_MAP_SCENE_ONE_ISLAND_POKEMON_CENTER_1F, 3, CelioPlayerMissingNationalDex`
11. Texte · `SorryForBeingPoorHost`<br>I'm sorry for taking up so much of<br>BILL's time.<br><br>I'm also sorry for being such a <br>poor host on your visit here.
12. Fermer la boîte
13. **CELIO** · orientation initiale
14. Attendre la fin des mouvements

**[CelioGiveBillFact](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_PokemonCenter_1F/scripts.inc#L217)**

1. Texte · `CelioHearingRumorsAboutYou`<br>CELIO: Hello!<br><br>{PLAYER}, I've been hearing rumors<br>about you.
2. `random 3`
3. `goto_if_eq VAR_RESULT, 0, BillFact1`
4. `goto_if_eq VAR_RESULT, 1, BillFact2`
5. `famechecker FAMECHECKER_BILL, 5`
6. Texte · `BillCantStomachMilk`<br>{PLAYER}, is there anything that<br>you can't stand?<br><br>Apparently, BILL simply can't<br>stomach milk at all.

**[BillFact1](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_PokemonCenter_1F/scripts.inc#L227)**

1. `famechecker FAMECHECKER_BILL, 3`
2. Texte · `BillsFirstMonWasAbra`<br>{PLAYER}, what's your favorite kind<br>of POKéMON?<br><br>BILL is a POKéMANIAC, so he loves<br>every kind.<br><br>Apparently, the first one he caught<br>was an ABRA.

**[BillFact2](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_PokemonCenter_1F/scripts.inc#L233)**

1. `famechecker FAMECHECKER_BILL, 4`
2. Texte · `BillsHometownInGoldenrod`<br>By the way, {PLAYER}, you're from<br>PALLET TOWN, aren't you?<br><br>I've heard that it's a quiet and<br>pleasant place.<br><br>BILL's hometown is GOLDENROD CITY,<br>where his folks still live.<br><br>I've heard that it's quite the<br>festive, bustling city.<br><br>I'd like to go there one day.

**[CelioJustGivenSapphire](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_PokemonCenter_1F/scripts.inc#L239)**

1. Texte · `WishYouBestOfLuck`<br>I…<br>I'm not crying.<br><br>That's enough about me!<br><br>{PLAYER}, you're going to keep<br>looking for exotic POKéMON, right?<br><br>I wish you the best of luck!

**[GiveCelioSapphire](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_PokemonCenter_1F/scripts.inc#L244)**

1. `playfanfare MUS_OBTAIN_TMHM`
2. Texte · `HandedSapphireToCelio`<br>{PLAYER} handed the SAPPHIRE<br>to CELIO.
3. Appeler · `EventScript_RestorePrevTextColor`
4. Retrait · `ITEM_SAPPHIRE`
5. Texte · `ThankYouGiveMeTime`<br>CELIO: So this is the gem that<br>forms a pair with the RUBY…<br><br>{PLAYER}, you've gone through a lot<br>to get this, didn't you?<br><br>You don't have to tell me. I know<br>it wasn't easy.<br><br>Thank you so much!<br><br>Now it's my turn to work for you!<br>Please give me a little time.
6. Fermer la boîte
7. **CELIO** · pivot ↑ · sur place ↑ · pause 16 · sur place ↑ ×2
8. Attendre la fin des mouvements
9. `playse SE_CLICK`
10. Appeler · `SetSapphireMetatile`
11. `special DrawWholeMapView`
12. Texte · `OkayThisIsGood`<br>Okay, this is good…
13. Fermer la boîte
14. Pause · `60`
15. **CELIO** · sur place ↑ · pause 8 · sur place ↑
16. Attendre la fin des mouvements
17. Pause · `30`
18. **CELIO** · sur place ↑ · pause 8 · sur place ↑
19. Attendre la fin des mouvements
20. Pause · `40`
21. `playse SE_PC_ON`
22. Appeler · `SetNetworkMachineOn`
23. `special DrawWholeMapView`
24. Texte · `LinkedUpWithLanette`<br>I did it!<br>I linked up with LANETTE!
25. **CELIO** · face au joueur
26. Attendre la fin des mouvements
27. Texte · `ManagedToLinkWithHoennThankYou`<br>{PLAYER}…<br>{PLAYER}, I did it!<br><br>I've managed to link up with<br>TRAINERS in the HOENN region!<br><br>Finally, the Network Machine is<br>fully operational!<br><br>{PLAYER}, I owe it all to you!<br><br>Thanks to you, my dream came<br>true…
28. `special SetPostgameFlags`
29. Activer · `FLAG_SYS_CAN_LINK_WITH_RS`
30. Activer · `FLAG_HIDE_CERULEAN_CAVE_GUARD`
31. Activer · `FLAG_HIDE_LORELEI_IN_HER_HOUSE`
32. État · `VAR_MAP_SCENE_ONE_ISLAND_POKEMON_CENTER_1F, 6`
33. `special InitRoamer`

**[ExplainRainbowPass](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_PokemonCenter_1F/scripts.inc#L284)**

1. Texte · `PassLetYouGetToAllIslands`<br>This is my own ferry PASS.<br><br>It will let you get to all the<br>SEVII ISLANDS.<br><br>{PLAYER}, please, I can't do<br>it without your help.

**[GiveCelioRuby](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_PokemonCenter_1F/scripts.inc#L289)**

1. Texte · `OhThats`<br>Oh!<br>Th-that's…
2. `playfanfare MUS_OBTAIN_TMHM`
3. Texte · `HandedRubyToCelio`<br>{PLAYER} handed the RUBY<br>to CELIO.
4. Appeler · `EventScript_RestorePrevTextColor`
5. Fermer la boîte
6. **CELIO** · pivot ↑ · sur place ↑ · pause 16 · sur place ↑ ×2
7. Attendre la fin des mouvements
8. `playse SE_CLICK`
9. Appeler · `SetRubyMetatile`
10. `special DrawWholeMapView`
11. Pause · `30`
12. **CELIO** · face au joueur
13. Attendre la fin des mouvements
14. `msgbox MayIAskOneMoreFavor, MSGBOX_YESNO`
15. Texte · `MayIAskOneMoreFavor`<br>Thank you!<br>{PLAYER}, you're simply amazing.<br><br>… … …  … … …<br><br>Um… May I ask one more giant favor<br>of you?
16. `goto_if_eq VAR_RESULT, NO, DeclineHelpCelio`
17. Rejoindre · `GiveRainbowPass`

**[DeclineHelpCelio](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_PokemonCenter_1F/scripts.inc#L311)**

1. `msgbox PleaseINeedYourHelp, MSGBOX_YESNO`
2. Texte · `PleaseINeedYourHelp`<br>It… It's not anything weird.<br>Please, I need your help.
3. `goto_if_eq VAR_RESULT, NO, DeclineHelpCelio`
4. Rejoindre · `GiveRainbowPass`

**[GiveRainbowPass](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_PokemonCenter_1F/scripts.inc#L317)**

1. Texte · `AnotherGemstoneInSeviiIslands`<br>While I was studying gemstones,<br>I discovered something important.<br><br>There is another gem that forms<br>a pair with this RUBY.<br><br>That other gemstone is supposed to<br>be in the SEVII ISLANDS.<br><br>{PLAYER}, please, I need you to go<br>find the other gem.<br><br>{PLAYER}, may I have your ferry<br>PASS and the TOWN MAP?
2. Retrait · `ITEM_RUBY`
3. Retrait · `ITEM_TRI_PASS`
4. État · `VAR_MAP_SCENE_ONE_ISLAND_POKEMON_CENTER_1F, 5`
5. `additem ITEM_RAINBOW_PASS`
6. Activer · `FLAG_SYS_SEVII_MAP_4567`
7. `playfanfare MUS_OBTAIN_KEY_ITEM`
8. Texte · `ReturnedTriPassForRainbowPass`<br>{PLAYER} returned the TRI-PASS and<br>received the RAINBOW PASS.
9. `playfanfare MUS_OBTAIN_KEY_ITEM`
10. Texte · `ObtainedExtraMapPage`<br>Obtained an extra page for the<br>TOWN MAP!
11. Appeler · `EventScript_RestorePrevTextColor`
12. Rejoindre · `ExplainRainbowPass`

**[CelioWaitingForRuby](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_PokemonCenter_1F/scripts.inc#L337)**

1. Texte · `TryingToFindGem`<br>I was trying to find the gem<br>even while I was studying.<br><br>As a result, I've made no headway<br>in both my search and studies…<br><br>If I relied on BILL, I'm sure my<br>research would progress.<br><br>But this time, I want to try to do<br>things by myself.

**[CelioRequestRuby](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_PokemonCenter_1F/scripts.inc#L342)**

1. Texte · `CelioCaughtMoreMonMaybeICanBeUseful`<br>CELIO: {PLAYER}, how have things<br>been for you?<br><br>Oh, is that right?<br>You've caught more POKéMON.<br><br>Do you know what?<br>Maybe I can be useful to you.
2. **CELIO** · pivot ↑
3. Attendre la fin des mouvements
4. Texte · `YoullBeTradingFromTrainersFarAway`<br>I'm modifying the Network Machine<br>right now.<br><br>I'm changing it so it can handle<br>trades over long distances.<br><br>When I get finished, you'll be<br>trading for exotic POKéMON from<br>↳ TRAINERS far away.
5. **CELIO** · face au joueur
6. Attendre la fin des mouvements
7. Texte · `NeedsSpecialGemstone`<br>But, there is a slight catch.<br><br>For the link to work, the Machine<br>needs a special gemstone.<br><br>It's supposed to be on ONE ISLAND,<br>but I haven't found one yet.<br><br>Who knows where it could be.
8. État · `VAR_MAP_SCENE_MT_EMBER_EXTERIOR, 1`
9. État · `VAR_MAP_SCENE_ONE_ISLAND_POKEMON_CENTER_1F, 4`

**[CelioPlayerMissingNationalDex](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_PokemonCenter_1F/scripts.inc#L355)**

1. Texte · `CelioImModifyingMyNetworkMachine`<br>CELIO: Hello!<br>You look awfully busy as always.<br><br>How am I doing?<br><br>Well, I'm modifying my Network<br>Machine.<br><br>When I get done with the machine,<br>I hope you'll be first to use it,<br>↳ {PLAYER}.

**[LittleBoy](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_PokemonCenter_1F/scripts.inc#L374)**

1. Texte · `CameFromPalletDontKnowIt`<br>Oh, you're a stranger here!<br>Hi! Where did you come from?<br><br>…PALLET TOWN?<br>I don't know it!

**[Hiker](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_PokemonCenter_1F/scripts.inc#L378)**

1. Texte · `EnormousVolcanoOnIsland`<br>On this island, there's an enormous<br>volcano.<br><br>It hasn't erupted lately, so why<br>not enjoy a hike?

**[CrushGirl](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_PokemonCenter_1F/scripts.inc#L382)**

1. Se tourner vers le joueur
2. `goto_if_set FLAG_SYS_CAN_LINK_WITH_RS, CrushGirlHoennLinked`
3. Texte · `WishICouldTradeWithBoyfriend`<br>I wish I could trade POKéMON with<br>my boyfriend who lives far away…

**[CrushGirlHoennLinked](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_PokemonCenter_1F/scripts.inc#L390)**

1. Texte · `TradedWithFarAwayBoyfriend`<br>I traded POKéMON with my boyfriend<br>far away!<br><br>Everyone's saying that we can<br>thank you and CELIO.<br><br>So, thank you!

**[NetworkMachine](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_PokemonCenter_1F/scripts.inc#L395)**

1. `goto_if_set FLAG_SYS_CAN_LINK_WITH_RS, NetworkMachineLinkedWithHoenn`
2. `goto_if_set FLAG_SEVII_DETOUR_FINISHED, NetworkMachineLinkedWithKanto`
3. Texte · `MachineUnderAdjustment`<br>Network Machine<br>Link Level 0<br><br>…POKéMON Storage System under<br>adjustment…

**[NetworkMachineLinkedWithKanto](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_PokemonCenter_1F/scripts.inc#L403)**

1. Texte · `MachineLinkedWithKanto`<br>Network Machine<br>Link Level 1<br><br>Link established with the KANTO<br>region.

**[NetworkMachineLinkedWithHoenn](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_PokemonCenter_1F/scripts.inc#L408)**

1. Texte · `MachineLinkedWithKantoAndHoenn`<br>Network Machine<br>Link Level 2<br><br>Link established with the KANTO<br>and HOENN regions.

**[LeaveOneIslandTriggerTop](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_PokemonCenter_1F/scripts.inc#L413)**

1. État · `VAR_TEMP_1, 1`
2. Rejoindre · `LeaveOneIslandScene`

**[LeaveOneIslandTriggerMidTop](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_PokemonCenter_1F/scripts.inc#L419)**

1. État · `VAR_TEMP_1, 2`
2. Rejoindre · `LeaveOneIslandScene`

**[LeaveOneIslandTriggerMidBottom](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_PokemonCenter_1F/scripts.inc#L425)**

1. État · `VAR_TEMP_1, 3`
2. Rejoindre · `LeaveOneIslandScene`

**[LeaveOneIslandTriggerBottom](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_PokemonCenter_1F/scripts.inc#L431)**

1. État · `VAR_TEMP_1, 4`
2. Rejoindre · `LeaveOneIslandScene`

**[LeaveOneIslandScene](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_PokemonCenter_1F/scripts.inc#L437)**

1. `playse SE_PIN`
2. **ONE_ISLAND_POKEMON_CENTER_BILL** · !
3. Attendre la fin des mouvements
4. Texte · `BillOhHeyPlayer`<br>BILL: Oh, hey!<br>{PLAYER}!
5. Fermer la boîte
6. `call_if_eq VAR_TEMP_1, 1, PlayerWalkToBillTop`
7. `call_if_eq VAR_TEMP_1, 2, PlayerWalkToBillMidTop`
8. `call_if_eq VAR_TEMP_1, 3, PlayerWalkToBillMidBottom`
9. `call_if_eq VAR_TEMP_1, 4, PlayerWalkToBillBottom`
10. Pause · `10`
11. Texte · `BillWeGotItDone`<br>BILL: What kept you so long?<br>Been out having a good time?<br><br>We got it done.<br>The PCs are up and running!
12. **PLAYER** · pivot ↓
13. Attendre la fin des mouvements
14. Texte · `CelioJobWentQuick`<br>CELIO: The job went incredibly<br>quick.<br><br>BILL is one amazing guy…
15. **ONE_ISLAND_POKEMON_CENTER_BILL** · pivot ↓
16. Attendre la fin des mouvements
17. **CELIO** · pivot ↑
18. Attendre la fin des mouvements
19. Texte · `BillYouveLearnedALot`<br>BILL: No, no! There was almost<br>nothing left for me to do.<br><br>CELIO, I have to hand it to you.<br>You've learned a lot.
20. Texte · `CelioOhReallyEhehe`<br>CELIO: Oh, really?<br>Ehehe…
21. Fermer la boîte
22. **ONE_ISLAND_POKEMON_CENTER_BILL** · pivot ←
23. Attendre la fin des mouvements
24. Pause · `10`
25. **PLAYER** · pivot →
26. Attendre la fin des mouvements
27. Pause · `15`
28. Texte · `BillWeShouldHeadBackToKanto`<br>BILL: Well, there you have it.<br>I'm finished with the job.<br>↳ We should head back to KANTO.<br><br>CELIO, I'll be seeing you again.
29. Fermer la boîte
30. **ONE_ISLAND_POKEMON_CENTER_BILL** · pivot ↓
31. Attendre la fin des mouvements
32. Pause · `15`
33. **CELIO** · pivot ←
34. Attendre la fin des mouvements
35. **PLAYER** · pivot ↓
36. Attendre la fin des mouvements
37. Texte · `CelioPromiseIllShowYouAroundSometime`<br>CELIO: {PLAYER}, I'm really sorry<br>that we sent you off alone today.<br><br>I promise, I will show you around<br>these islands sometime.
38. Fermer la boîte
39. Pause · `25`
40. **PLAYER** · ← ×4 · ↓ ×2
41. **ONE_ISLAND_POKEMON_CENTER_BILL** · ← ×5 · ↓
42. Attendre la fin des mouvements
43. `playse SE_EXIT`
44. Activer · `FLAG_HIDE_ONE_ISLAND_POKECENTER_BILL`
45. État · `VAR_MAP_SCENE_ONE_ISLAND_POKEMON_CENTER_1F, 3`
46. Désactiver · `FLAG_HIDE_CINNABAR_BILL`
47. État · `VAR_MAP_SCENE_CINNABAR_ISLAND, 3`
48. État · `VAR_0x8004, SEAGALLOP_ONE_ISLAND`
49. État · `VAR_0x8006, SEAGALLOP_CINNABAR_ISLAND`
50. Rejoindre · `EventScript_SetSail`

**[PlayerWalkToBillTop](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_PokemonCenter_1F/scripts.inc#L491)**

1. **PLAYER** · → · ↓ · pivot →
2. Attendre la fin des mouvements

**[PlayerWalkToBillMidTop](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_PokemonCenter_1F/scripts.inc#L496)**

1. **PLAYER** · →
2. Attendre la fin des mouvements

**[PlayerWalkToBillMidBottom](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_PokemonCenter_1F/scripts.inc#L501)**

1. **PLAYER** · → · ↑ · pivot →
2. Attendre la fin des mouvements

**[PlayerWalkToBillBottom](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_PokemonCenter_1F/scripts.inc#L506)**

1. **PLAYER** · → · ↑ ×2 · pivot →
2. Attendre la fin des mouvements

**Textes locaux sans appel direct dans les blocs ci-dessus**

- `UsualPCServicesUnavailable`<br>The usual PC services aren't<br>available…

## TwoIsland

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 28, 4 | `CLERK` | `FACE_DOWN` | `Clerk` | `0` |
| 31, 6 | `WOMAN_1` | `FACE_UP` | `Woman` | `FLAG_HIDE_TWO_ISLAND_WOMAN` |
| 30, 11 | `BEAUTY` | `FACE_UP` | `Beauty` | `FLAG_HIDE_TWO_ISLAND_BEAUTY` |
| 26, 5 | `SAILOR` | `FACE_RIGHT` | `Sailor` | `0` |
| 27, 6 | `POKE_MANIAC` | `FACE_RIGHT` | `PokeManiac` | `FLAG_HIDE_TWO_ISLAND_POKE_MANIAC` |
| 30, 16 | `CUT_TREE` | `LOOK_AROUND` | `CutTree` | `FLAG_TEMP_12` |
| 39, 16 | `ITEM_BALL` | `FACE_DOWN` | `ItemRevive` | `FLAG_HIDE_TWO_ISLAND_REVIVE` |
| 37, 12 | `LITTLE_BOY` | `FACE_DOWN` | `LittleBoy` | `0` |
| 24, 12 | `BOY` | `WANDER_AROUND (1, 1)` | `Boy` | `0` |
| 29, 8 | `sign` | `—` | `IslandSign` | `—` |
| 40, 10 | `sign` | `—` | `JoyfulGameCornerSign` | `—` |
| 8, 3 | `sign` | `—` | `FastCurrentSign` | `—` |

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland/scripts.inc#L1)**

1. `map_script MAP_SCRIPT_ON_TRANSITION, TwoIsland_OnTransition`

**[OnTransition](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland/scripts.inc#L5)**

1. `setworldmapflag FLAG_WORLD_MAP_TWO_ISLAND`
2. Activer · `FLAG_VISITED_TWO_ISLAND`
3. Appeler · `SetShopState`

**[SetShopState](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland/scripts.inc#L11)**

1. `goto_if_set FLAG_SYS_CAN_LINK_WITH_RS, SetShopStateAfterHoennLink`
2. `goto_if_set FLAG_SYS_GAME_CLEAR, SetShopStateAfterChampion`
3. `goto_if_set FLAG_RESCUED_LOSTELLE, SetShopStateAfterLostelleRescue`
4. Rejoindre · `SetShopStateDefault`

**[SetShopStateAfterHoennLink](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland/scripts.inc#L18)**

1. `goto_if_unset FLAG_TWO_ISLAND_SHOP_INTRODUCED, SetShopInitial`
2. `goto_if_unset FLAG_TWO_ISLAND_SHOP_EXPANDED_1, SetShopExpanded1`
3. `goto_if_unset FLAG_TWO_ISLAND_SHOP_EXPANDED_2, SetShopExpanded2`
4. Rejoindre · `SetShopExpanded3`

**[SetShopStateAfterChampion](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland/scripts.inc#L25)**

1. `goto_if_unset FLAG_TWO_ISLAND_SHOP_INTRODUCED, SetShopInitial`
2. `goto_if_unset FLAG_RESCUED_LOSTELLE, SetShopInitial`
3. `goto_if_unset FLAG_TWO_ISLAND_SHOP_EXPANDED_1, SetShopExpanded1`
4. Rejoindre · `SetShopExpanded2`

**[SetShopStateAfterLostelleRescue](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland/scripts.inc#L32)**

1. `goto_if_unset FLAG_TWO_ISLAND_SHOP_INTRODUCED, SetShopInitial`
2. Rejoindre · `SetShopExpanded1`

**[SetShopStateDefault](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland/scripts.inc#L37)**

1. Rejoindre · `SetShopInitial`

**[SetShopInitial](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland/scripts.inc#L41)**

1. État · `VAR_MAP_SCENE_TWO_ISLAND, 1`

**[SetShopExpanded1](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland/scripts.inc#L45)**

1. État · `VAR_MAP_SCENE_TWO_ISLAND, 2`
2. Désactiver · `FLAG_HIDE_TWO_ISLAND_WOMAN`

**[SetShopExpanded2](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland/scripts.inc#L50)**

1. État · `VAR_MAP_SCENE_TWO_ISLAND, 3`
2. Désactiver · `FLAG_HIDE_TWO_ISLAND_BEAUTY`

**[SetShopExpanded3](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland/scripts.inc#L55)**

1. État · `VAR_MAP_SCENE_TWO_ISLAND, 4`
2. Désactiver · `FLAG_HIDE_TWO_ISLAND_POKE_MANIAC`

**[Clerk](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland/scripts.inc#L60)**

1. `goto_if_questlog EventScript_ReleaseEnd`
2. Se tourner vers le joueur
3. `goto_if_eq VAR_MAP_SCENE_TWO_ISLAND, 4, ClerkShopExpanded3`
4. `goto_if_eq VAR_MAP_SCENE_TWO_ISLAND, 3, ClerkShopExpanded2`
5. `goto_if_eq VAR_MAP_SCENE_TWO_ISLAND, 2, ClerkShopExpanded1`
6. Rejoindre · `ClerkShopInitial`

**[ClerkShopExpanded3](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland/scripts.inc#L70)**

1. `goto_if_set FLAG_TWO_ISLAND_SHOP_EXPANDED_3, ClerkShopSkipIntro`
2. Activer · `FLAG_TWO_ISLAND_SHOP_EXPANDED_3`
3. Texte · `BringingItemsFromDistantLands`<br>Oh, hello, {PLAYER}!<br>Welcome!<br><br>I've started bringing in items from<br>distant lands.<br><br>I've got some rare items in, too.<br>Please have a look!
4. Rejoindre · `ShopExpanded3`

**[ClerkShopExpanded2](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland/scripts.inc#L78)**

1. `goto_if_set FLAG_TWO_ISLAND_SHOP_EXPANDED_2, ClerkShopSkipIntro`
2. Activer · `FLAG_TWO_ISLAND_SHOP_EXPANDED_2`
3. Texte · `HopeYouGiveItYourBest`<br>Hi! I'm giving it my best here.<br>I hope you do too, {PLAYER}.
4. Rejoindre · `ShopExpanded2`

**[ClerkShopExpanded1](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland/scripts.inc#L86)**

1. `goto_if_set FLAG_TWO_ISLAND_SHOP_EXPANDED_1, ClerkShopSkipIntro`
2. Activer · `FLAG_TWO_ISLAND_SHOP_EXPANDED_1`
3. Texte · `AddedMerchandiseForLostelle`<br>I can't tell you how grateful I am<br>for your rescue of LOSTELLE.<br><br>Thanks to your feat, the people of<br>THREE ISLAND have changed their<br>↳ attitudes about KANTO people.<br><br>And, I'm from KANTO, you see.<br><br>The people of THREE ISLAND<br>helped me add to my merchandise.
4. Rejoindre · `ShopExpanded1`

**[ClerkShopInitial](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland/scripts.inc#L94)**

1. `goto_if_set FLAG_TWO_ISLAND_SHOP_INTRODUCED, ClerkShopSkipIntro`
2. Activer · `FLAG_TWO_ISLAND_SHOP_INTRODUCED`
3. Texte · `WelcomeToShopMerchandiseLimited`<br>Oh!<br>Hello, welcome to my shop!<br><br>We've only opened up recently.<br><br>Our merchandise is limited, but I<br>hope we can serve your needs.
4. Rejoindre · `ShopInitial`

**[ClerkShopSkipIntro](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland/scripts.inc#L102)**

1. Texte · `MayIHelpYou`<br>Hi, there!<br>May I help you?
2. `goto_if_eq VAR_MAP_SCENE_TWO_ISLAND, 4, ShopExpanded3`
3. `goto_if_eq VAR_MAP_SCENE_TWO_ISLAND, 3, ShopExpanded2`
4. `goto_if_eq VAR_MAP_SCENE_TWO_ISLAND, 2, ShopExpanded1`
5. Rejoindre · `ShopInitial`

**[ShopInitial](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland/scripts.inc#L111)**

1. `pokemart TwoIsland_Items_ShopInitial`
2. `msgbox Text_PleaseComeAgain`

**[Items_ShopInitial](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland/scripts.inc#L118)**

1. Fin du bloc.

**[ShopExpanded1](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland/scripts.inc#L125)**

1. `pokemart TwoIsland_Items_ShopExpanded1`
2. `msgbox Text_PleaseComeAgain`

**[Items_ShopExpanded1](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland/scripts.inc#L132)**

1. Fin du bloc.

**[ShopExpanded2](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland/scripts.inc#L141)**

1. `pokemart TwoIsland_Items_ShopExpanded2`
2. `msgbox Text_PleaseComeAgain`

**[Items_ShopExpanded2](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland/scripts.inc#L148)**

1. Fin du bloc.

**[ShopExpanded3](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland/scripts.inc#L159)**

1. `pokemart TwoIsland_Items_ShopExpanded3`
2. `msgbox Text_PleaseComeAgain`

**[Items_ShopExpanded3](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland/scripts.inc#L166)**

1. Fin du bloc.

**[Sailor](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland/scripts.inc#L179)**

1. Texte · `FellowMovedFromCeladonCity`<br>That fellow there, he moved here<br>from CELADON CITY.<br><br>He started up a shop with his<br>younger brother.<br><br>You have to wonder if he knew what<br>he was getting into.

**[Woman](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland/scripts.inc#L183)**

1. Texte · `ShopkeepersBrotherWorksGameCorner`<br>The shopkeeper's brother took<br>a job at the GAME CORNER.<br><br>He's trying to pull together money<br>so they can buy more merchandise.

**[Beauty](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland/scripts.inc#L187)**

1. Se tourner vers le joueur
2. `famechecker FAMECHECKER_BRUNO, 4`
3. Texte · `BrunoCameToIslandWhileBack`<br>Listen, listen.<br>Did you know?<br><br>A famous TRAINER came to the<br>ISLAND a little while back.<br><br>He's one of the ELITE FOUR.<br>His name is BRUNO.<br><br>He went away disappointed when he<br>found out that they were all sold<br>↳ out of Rage Candybars.

**[PokeManiac](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland/scripts.inc#L195)**

1. Texte · `BuyRareItemsHere`<br>The discerning TRAINER knows to<br>buy rare items here!

**[Boy](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland/scripts.inc#L199)**

1. Texte · `OldWomanLivesOutOnCape`<br>There's an old woman who lives in<br>a cottage out on the cape.<br><br>She gives the eye to POKéMON.<br>It's a bit unnerving.

**[LittleBoy](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland/scripts.inc#L203)**

1. Texte · `HaveYouTriedJumpingGame`<br>Boing! Boing!<br>Have you tried the jumping game?<br><br>The POKéMON you can enter…<br>Boing!<br><br>Some go boing!<br><br>And some go boooooooing!<br><br>Did you know that?<br>Boing!

**[IslandSign](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland/scripts.inc#L207)**

1. Texte · `IslandSign`<br>TWO ISLAND<br>Boon Island for Two

**[JoyfulGameCornerSign](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland/scripts.inc#L211)**

1. Texte · `JoyfulGameCornerSign`<br>Skip & Chomp!<br>Joyful GAME CORNER

**[FastCurrentSign](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland/scripts.inc#L215)**

1. Texte · `DangerFastCurrent`<br>DANGER! FAST CURRENT!<br>Fishing and surfing prohibited!

**[ItemRevive](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/item_ball_scripts.inc#L405)**

1. `finditem ITEM_REVIVE`

## TwoIsland_JoyfulGameCorner

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland_JoyfulGameCorner/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland_JoyfulGameCorner/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 5, 5 | `JOYFUL_GAME_CORNER_DADDY` | `FACE_RIGHT` | `LostellesDaddy` | `0` |
| 5, 8 | `JOYFUL_GAME_CORNER_BIKER` | `FACE_UP` | `0x0` | `FLAG_HIDE_TWO_ISLAND_GAME_CORNER_BIKER` |
| 6, 5 | `JOYFUL_GAME_CORNER_LOSTELLE` | `FACE_LEFT` | `Lostelle` | `FLAG_HIDE_TWO_ISLAND_GAME_CORNER_LOSTELLE` |
| 4, 2 | `MAN` | `FACE_DOWN` | `InfoMan` | `0` |
| 1, 1 | `sign` | `—` | `ShowPokemonJumpRecords` | `—` |
| 0, 1 | `sign` | `—` | `ShowDodrioBerryPickingRecords` | `—` |

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland_JoyfulGameCorner/scripts.inc#L1)**

1. `map_script MAP_SCRIPT_ON_TRANSITION, TwoIsland_JoyfulGameCorner_OnTransition`
2. `map_script MAP_SCRIPT_ON_WARP_INTO_MAP_TABLE, TwoIsland_JoyfulGameCorner_OnWarp`
3. `map_script MAP_SCRIPT_ON_FRAME_TABLE, TwoIsland_JoyfulGameCorner_OnFrame`
4. `map_script MAP_SCRIPT_ON_LOAD, CableClub_OnLoad`

**[OnTransition](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland_JoyfulGameCorner/scripts.inc#L8)**

1. `call_if_set FLAG_GOT_MOON_STONE_FROM_JOYFUL_GAME_CORNER, SetLostelleReturnedPos`

**[SetLostelleReturnedPos](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland_JoyfulGameCorner/scripts.inc#L12)**

1. Placer · `JOYFUL_GAME_CORNER_DADDY, 6, 2`
2. Posture · `JOYFUL_GAME_CORNER_DADDY, MOVEMENT_TYPE_FACE_DOWN`
3. Posture · `JOYFUL_GAME_CORNER_LOSTELLE, MOVEMENT_TYPE_LOOK_AROUND`
4. État · `VAR_MAP_SCENE_TWO_ISLAND_JOYFUL_GAME_CORNER, 4`

**[OnWarp](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland_JoyfulGameCorner/scripts.inc#L19)**

1. `map_script_2 VAR_MAP_SCENE_TWO_ISLAND_JOYFUL_GAME_CORNER, 2, TurnPlayerNorth`
2. `map_script_2 VAR_CABLE_CLUB_STATE, USING_MINIGAME, EventScript_CheckTurnAttendant`

**[TurnPlayerNorth](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland_JoyfulGameCorner/scripts.inc#L24)**

1. `turnobject PLAYER, DIR_NORTH`

**[OnFrame](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland_JoyfulGameCorner/scripts.inc#L28)**

1. `map_script_2 VAR_MAP_SCENE_TWO_ISLAND_JOYFUL_GAME_CORNER, 0, HelpFindLostelleScene`
2. `map_script_2 VAR_MAP_SCENE_TWO_ISLAND_JOYFUL_GAME_CORNER, 2, FoundLostelleScene`
3. `map_script_2 VAR_CABLE_CLUB_STATE, USING_MINIGAME, CableClub_EventScript_ExitMinigameRoom`

**[FoundLostelleScene](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland_JoyfulGameCorner/scripts.inc#L34)**

1. Texte · `YouRescuedLostelle`<br>So you rescued LOSTELLE?<br>How can I thank you?<br><br>LOSTELLE, darling, forgive me!<br><br>Daddy didn't know you were scared<br>and in trouble!
2. `special BufferBigGuyOrBigGirlString`
3. Texte · `LostelleItsOkayDaddy`<br>LOSTELLE: It's okay, Daddy.<br>I got to be friends with {PLAYER}!
4. Fermer la boîte
5. **JOYFUL_GAME_CORNER_LOSTELLE** · pivot ↓
6. Attendre la fin des mouvements
7. État · `VAR_MAP_SCENE_TWO_ISLAND_JOYFUL_GAME_CORNER, 3`

**[HelpFindLostelleScene](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland_JoyfulGameCorner/scripts.inc#L48)**

1. **JOYFUL_GAME_CORNER_DADDY** · ← · → ×2 · pause 8 · pivot ↑ · pause 16
2. Attendre la fin des mouvements
3. Texte · `WhereHasLostelleGottenTo`<br>Now, where's LOSTELLE gotten to<br>today?<br><br>She always brings me lunch every<br>day right about now…
4. Fermer la boîte
5. **JOYFUL_GAME_CORNER_DADDY** · pivot ↓
6. Attendre la fin des mouvements
7. `playse SE_PIN`
8. **JOYFUL_GAME_CORNER_DADDY** · !
9. Attendre la fin des mouvements
10. **JOYFUL_GAME_CORNER_DADDY** · pause 16 ×3
11. Attendre la fin des mouvements
12. **JOYFUL_GAME_CORNER_DADDY** · ↓ ×3 · pivot ←
13. Attendre la fin des mouvements
14. **PLAYER** · pivot →
15. Attendre la fin des mouvements
16. Texte · `PleaseHelpFindLostelle`<br>Hm? You, there!<br>Are you a friend of LOSTELLE's?<br><br>Have you seen LOSTELLE around?<br>I don't know where she might be.<br>↳ She should've been here long ago.<br><br>LOSTELLE's a cutie - she got my<br>looks - so what if someone…<br><br>What if something's happened to<br>my LOSTELLE?!<br><br>Please, help me find her!<br>Please go search THREE ISLAND!
17. Fermer la boîte
18. `playse SE_RS_DOOR`
19. **PLAYER** · ← · pivot →
20. Attendre la fin des mouvements
21. `playbgm MUS_ENCOUNTER_BOY, 0`
22. Faire apparaître · `JOYFUL_GAME_CORNER_BIKER`
23. **JOYFUL_GAME_CORNER_BIKER** · pivot ← · pause 8 · pivot → · pause 8 · pivot ↑
24. Attendre la fin des mouvements
25. Texte · `IsThisOnlyThreeIsland`<br>Hah? What is this GAME CORNER?<br>How much sadder can this get?<br><br>Those clowns…<br><br>They said they'd be waiting on the<br>island, so where are they?<br><br>Hey, you! Is this the only THREE<br>ISLAND around here?
26. **JOYFUL_GAME_CORNER_BIKER** · pivot →
27. Attendre la fin des mouvements
28. Texte · `ThisIsTwoIslandMoveIt`<br>Try waking up before you crawl out<br>of bed, you punk.<br><br>This is TWO ISLAND!<br><br>Move it! Get your filthy motorbike<br>out of my place!
29. Texte · `TheseIslandsAreConfusing`<br>Huh…<br>Oh, oh, gotcha.<br><br>Tch…<br>These islands are confusing…
30. Fermer la boîte
31. **JOYFUL_GAME_CORNER_BIKER** · pivot ↓
32. Attendre la fin des mouvements
33. `playse SE_EXIT`
34. Retirer · `JOYFUL_GAME_CORNER_BIKER`
35. `fadedefaultbgm`
36. Pause · `60`
37. Texte · `PunkScuffedUpMyFloor`<br>Would you look at that?<br>That punk scuffed up my floor.
38. Désactiver · `FLAG_HIDE_THREE_ISLAND_LONE_BIKER`
39. État · `VAR_MAP_SCENE_THREE_ISLAND, 2`
40. État · `VAR_MAP_SCENE_TWO_ISLAND_JOYFUL_GAME_CORNER, 1`

**[InfoMan](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland_JoyfulGameCorner/scripts.inc#L124)**

1. Se tourner vers le joueur
2. `goto_if_eq VAR_MAP_SCENE_TWO_ISLAND_JOYFUL_GAME_CORNER, 4, JoyfulGameCorner_EventScript_InfoMan2`
3. `goto_if_set FLAG_RESCUED_LOSTELLE, GetGamesGoingSoon`
4. Texte · `NotRunningAnyGamesToday`<br>I'm sorry.<br>We're not running any games today.

**[GetGamesGoingSoon](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland_JoyfulGameCorner/scripts.inc#L133)**

1. Texte · `GetGamesGoingSoon`<br>We'll get the games going soon<br>for you!

**[LostellesDaddy](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland_JoyfulGameCorner/scripts.inc#L139)**

1. Se tourner vers le joueur
2. `goto_if_eq VAR_MAP_SCENE_TWO_ISLAND_JOYFUL_GAME_CORNER, 4, JoyfulGameCorner_EventScript_MinigameAttendant`
3. `goto_if_set FLAG_GOT_MOON_STONE_FROM_JOYFUL_GAME_CORNER, GetGameCornerRunning`
4. `goto_if_eq VAR_MAP_SCENE_TWO_ISLAND_JOYFUL_GAME_CORNER, 3, GiveDaddyMeteorite`
5. Texte · `PleaseGoToThreeIsland`<br>Hey, but listen! I'm begging you,<br>you have to go to THREE ISLAND.<br><br>If anything were to happen to my<br>LOSTELLE…<br><br>My place is the house with the red<br>roof on THREE ISLAND.<br><br>She may just show up late here,<br>so I can't run off anywhere.<br><br>That's why I have to get you to do<br>me this big favor.

**[GiveDaddyMeteorite](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland_JoyfulGameCorner/scripts.inc#L149)**

1. `goto_if_set FLAG_NO_ROOM_FOR_JOYFUL_GAME_CORNER_MOON_STONE, ReceiveMoonStone`
2. Texte · `ThisIsForMe`<br>Oh, what's that?<br>You're saying that this is for me?<br><br>How did you know that I love rare<br>rocks and gems?<br><br>You sure know how to make a guy<br>happy.
3. État · `VAR_MAP_SCENE_ONE_ISLAND_POKEMON_CENTER_1F, 2`
4. `playfanfare MUS_OBTAIN_TMHM`
5. Texte · `HandedMeteoriteToLostellesDaddy`<br>{PLAYER} handed the METEORITE<br>to LOSTELLE's daddy.
6. Appeler · `EventScript_RestorePrevTextColor`
7. Retrait · `ITEM_METEORITE`
8. Texte · `OhThisIsFromBill`<br>Oh, I see, this is from BILL!<br>You have to thank him for me!<br><br>You know, you've been fantastic.<br>I want you to have this.
9. Rejoindre · `ReceiveMoonStone`

**[ReceiveMoonStone](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland_JoyfulGameCorner/scripts.inc#L164)**

1. `checkitemspace ITEM_MOON_STONE`
2. `goto_if_eq VAR_RESULT, FALSE, NoRoomForMoonStone`
3. `additem ITEM_MOON_STONE`
4. Activer · `FLAG_GOT_MOON_STONE_FROM_JOYFUL_GAME_CORNER`
5. Réception · `ReceivedMoonStoneFromLostellesDaddy, ITEM_MOON_STONE`
6. Texte · `ReceivedMoonStoneFromLostellesDaddy`<br>{PLAYER} received a MOON STONE<br>from LOSTELLE's daddy.

**[GetGameCornerRunning](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland_JoyfulGameCorner/scripts.inc#L173)**

1. Texte · `IllGetGameCornerRunning`<br>All right, I'll get the GAME CORNER<br>running right away.<br><br>You have to come visit with a<br>friend.

**[NoRoomForMoonStone](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland_JoyfulGameCorner/scripts.inc#L178)**

1. Activer · `FLAG_NO_ROOM_FOR_JOYFUL_GAME_CORNER_MOON_STONE`
2. Texte · `NotGoingToFitInBag`<br>Your BAG's not going to fit another<br>thing…

**[Lostelle](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland_JoyfulGameCorner/scripts.inc#L184)**

1. Se tourner vers le joueur
2. Texte · `PleaseShowMeYouBeingCool`<br>Listen, listen!<br><br>Please show me you being cool<br>again!

**[JoyfulGameCorner_EventScript_InfoMan2](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/cable_club.inc#L1124)**

1. `goto_if_questlog EventScript_ReleaseEnd`
2. `special QuestLog_CutRecording`
3. Se tourner vers le joueur
4. `message Text_DescribeWhichGame`
5. `multichoice 0, 0, MULTICHOICE_POKEJUMP_DODRIO, FALSE`
6. `switch VAR_RESULT`
7. `case 0, CableClub_EventScript_PokemonJumpInfo`
8. `case 1, CableClub_EventScript_DodrioBerryPickingInfo`
9. `case 2, CableClub_EventScript_MinigameInfoExit`
10. `case SCR_MENU_CANCEL, CableClub_EventScript_MinigameInfoExit`

**[JoyfulGameCorner_EventScript_MinigameAttendant](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/cable_club.inc#L1154)**

1. `goto_if_questlog EventScript_ReleaseEnd`
2. `special QuestLog_CutRecording`
3. Se tourner vers le joueur
4. `message Text_WelcomeCanYouWait`
5. `specialvar VAR_RESULT, IsWirelessAdapterConnected`
6. `goto_if_eq VAR_RESULT, FALSE, CableClub_EventScript_AdapterNotConnectedMinigame`
7. Pause · `60`
8. `special HelpSystem_Disable`
9. `message Text_PlayWhichGame`
10. `multichoice 0, 0, MULTICHOICE_POKEJUMP_DODRIO, FALSE`
11. `switch VAR_RESULT`
12. `case 0, CableClub_EventScript_PlayPokemonJump`
13. `case 1, CableClub_EventScript_PlayDodrioBerryPicking`
14. `case 2, CableClub_EventScript_AbortMinigame`
15. `case SCR_MENU_CANCEL, CableClub_EventScript_AbortMinigame`

**[ShowPokemonJumpRecords](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/cable_club.inc#L1275)**

1. `goto_if_questlog EventScript_ReleaseEnd`
2. `special ShowPokemonJumpRecords`

**[ShowDodrioBerryPickingRecords](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/cable_club.inc#L1283)**

1. `goto_if_questlog EventScript_ReleaseEnd`
2. `special ShowDodrioBerryPickingRecords`

## ThreeIsland_Port

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_Port/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_Port/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 14, 9 | `WOMAN_3` | `LOOK_AROUND` | `Woman` | `0` |
| 8, 8 | `BIKER` | `WALK_RIGHT_AND_LEFT (3, 1)` | `Biker1` | `FLAG_HIDE_THREE_ISLAND_BIKERS` |
| 13, 10 | `BIKER` | `WALK_SEQUENCE_UP_RIGHT_DOWN_LEFT (2, 2)` | `Biker2` | `FLAG_HIDE_THREE_ISLAND_BIKERS` |

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_Port/scripts.inc#L1)**

1. `map_script MAP_SCRIPT_ON_TRANSITION, ThreeIsland_Port_OnTransition`

**[OnTransition](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_Port/scripts.inc#L5)**

1. Désactiver · `FLAG_SYS_PC_STORAGE_DISABLED`
2. Activer · `FLAG_SEVII_DETOUR_FINISHED`

**[Woman](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_Port/scripts.inc#L10)**

1. Se tourner vers le joueur
2. `goto_if_ge VAR_MAP_SCENE_TWO_ISLAND_JOYFUL_GAME_CORNER, 2, WomanLostelleFound`
3. `goto_if_ge VAR_MAP_SCENE_THREE_ISLAND, 4, WomanBikersGone`
4. Texte · `IllCallThePolice`<br>Aiyeeh!<br><br>Wh-who are you?!<br>I… I'll call the police!

**[WomanLostelleFound](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_Port/scripts.inc#L19)**

1. Texte · `EverythingTurnedOutForBest`<br>Those BIKERS ran off, and<br>LOSTELLE was found safe.<br><br>Everything turned out for the best!

**[WomanBikersGone](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_Port/scripts.inc#L24)**

1. Texte · `ThankGoodnessBikersGone`<br>Those BIKERS…<br>Are they gone?<br><br>Oh, thank goodness!<br>They certainly had me terrified!

**[Biker1](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_Port/scripts.inc#L29)**

1. Texte · `WereKantoRiderFederation`<br>We're the KANTO RIDER FEDERATION!<br>Vroom! Vavavavooom! Vroom!<br><br>My bike's wimpy, so I have to<br>make exhaust noises myself!

**[Biker2](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_Port/scripts.inc#L33)**

1. Texte · `ForkOverMoney`<br>Hey, hey, lady!<br>Fork over some spending money!

## ThreeIsland

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 7, 24 | `THREE_ISLAND_ANTIBIKER1` | `FACE_RIGHT` | `AntiBiker1` | `FLAG_HIDE_THREE_ISLAND_ANTIBIKERS` |
| 8, 23 | `THREE_ISLAND_ANTIBIKER2` | `FACE_RIGHT` | `AntiBiker2` | `FLAG_HIDE_THREE_ISLAND_ANTIBIKERS` |
| 8, 24 | `PAXTON` | `FACE_LEFT` | `Biker` | `FLAG_HIDE_THREE_ISLAND_LONE_BIKER` |
| 9, 23 | `THREE_ISLAND_BIKER3` | `FACE_LEFT` | `Biker` | `FLAG_HIDE_THREE_ISLAND_BIKERS` |
| 9, 24 | `THREE_ISLAND_BIKER1` | `FACE_LEFT` | `Biker` | `FLAG_HIDE_THREE_ISLAND_BIKERS` |
| 10, 22 | `THREE_ISLAND_BIKER4` | `FACE_LEFT` | `Biker` | `FLAG_HIDE_THREE_ISLAND_BIKERS` |
| 10, 24 | `THREE_ISLAND_BIKER2` | `FACE_LEFT` | `Biker` | `FLAG_HIDE_THREE_ISLAND_BIKERS` |
| 11, 23 | `THREE_ISLAND_BIKER5` | `FACE_LEFT` | `Biker` | `FLAG_HIDE_THREE_ISLAND_BIKERS` |
| 20, 7 | `CUT_TREE` | `LOOK_AROUND` | `CutTree` | `FLAG_TEMP_12` |
| 18, 17 | `ITEM_BALL` | `FACE_DOWN` | `ItemZinc` | `FLAG_HIDE_THREE_ISLAND_ZINC` |
| 15, 7 | `WOMAN_1` | `WANDER_LEFT_AND_RIGHT (1, 1)` | `Woman` | `0` |
| 14, 14 | `LITTLE_BOY` | `FACE_RIGHT` | `LittleBoy` | `0` |
| 15, 14 | `DODUO` | `FACE_LEFT` | `Doduo` | `0` |
| 15, 31 | `THREE_ISLAND_BIKER6` | `WANDER_LEFT_AND_RIGHT (1, 1)` | `Biker6` | `FLAG_HIDE_THREE_ISLAND_BIKERS` |
| 7, 27 | `trigger` | `—` | `BikerBossIntroTrigger` | `VAR_MAP_SCENE_THREE_ISLAND = 2` |
| 8, 27 | `trigger` | `—` | `BikerBossIntroTrigger` | `VAR_MAP_SCENE_THREE_ISLAND = 2` |
| 9, 27 | `trigger` | `—` | `BikerBossIntroTrigger` | `VAR_MAP_SCENE_THREE_ISLAND = 2` |
| 10, 27 | `trigger` | `—` | `BikerBossIntroTrigger` | `VAR_MAP_SCENE_THREE_ISLAND = 2` |
| 7, 26 | `trigger` | `—` | `BattleBikersTriggerLeft` | `VAR_MAP_SCENE_THREE_ISLAND = 3` |
| 8, 26 | `trigger` | `—` | `BattleBikersTriggerMidLeft` | `VAR_MAP_SCENE_THREE_ISLAND = 3` |
| 9, 26 | `trigger` | `—` | `BattleBikersTriggerMid` | `VAR_MAP_SCENE_THREE_ISLAND = 3` |
| 11, 27 | `trigger` | `—` | `BikerBossIntroTrigger` | `VAR_MAP_SCENE_THREE_ISLAND = 2` |
| 10, 26 | `trigger` | `—` | `BattleBikersTriggerMidRight` | `VAR_MAP_SCENE_THREE_ISLAND = 3` |
| 11, 26 | `trigger` | `—` | `BattleBikersTriggerRight` | `VAR_MAP_SCENE_THREE_ISLAND = 3` |
| 12, 31 | `sign` | `—` | `IslandSign` | `—` |

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland/scripts.inc#L1)**

1. `map_script MAP_SCRIPT_ON_TRANSITION, ThreeIsland_OnTransition`

**[OnTransition](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland/scripts.inc#L5)**

1. `setworldmapflag FLAG_WORLD_MAP_THREE_ISLAND`
2. `call_if_set FLAG_RESCUED_LOSTELLE, HideAntiBikers`
3. `call_if_eq VAR_MAP_SCENE_THREE_ISLAND, 4, SetAntiBikersMovementAfterBikers`

**[HideAntiBikers](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland/scripts.inc#L11)**

1. Activer · `FLAG_HIDE_THREE_ISLAND_ANTIBIKERS`

**[SetAntiBikersMovementAfterBikers](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland/scripts.inc#L15)**

1. Posture · `THREE_ISLAND_ANTIBIKER1, MOVEMENT_TYPE_LOOK_AROUND`
2. Posture · `THREE_ISLAND_ANTIBIKER2, MOVEMENT_TYPE_LOOK_AROUND`

**[Biker](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland/scripts.inc#L20)**

1. État · `VAR_TEMP_1, 2`
2. Appeler · `BikerArgumentScene`

**[AntiBiker1](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland/scripts.inc#L27)**

1. `goto_if_set FLAG_GOT_FULL_RESTORE_FROM_THREE_ISLAND_DEFENDER, AntiBiker1GotFullRestore`
2. `goto_if_eq VAR_MAP_SCENE_THREE_ISLAND, 4, GiveFullRestore`
3. État · `VAR_TEMP_1, 0`
4. Appeler · `BikerArgumentScene`

**[AntiBiker1GotFullRestore](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland/scripts.inc#L36)**

1. **THREE_ISLAND_ANTIBIKER1** · face au joueur
2. Attendre la fin des mouvements
3. Texte · `YouveGotImpressiveMons`<br>You've got seriously impressive<br>POKéMON with you.

**[GiveFullRestore](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland/scripts.inc#L43)**

1. **THREE_ISLAND_ANTIBIKER1** · face au joueur
2. Attendre la fin des mouvements
3. Texte · `ThankYouOhYourMonGotHurt`<br>Thank you! Those goons were<br>nothing but bad trouble.<br><br>Oh, look, your POKéMON got hurt<br>on my account.
4. `checkitemspace ITEM_FULL_RESTORE`
5. `goto_if_eq VAR_RESULT, FALSE, NoRoomForFullRestore`
6. Réception · `GivenFullRestore, ITEM_FULL_RESTORE`
7. Texte · `GivenFullRestore`<br>{PLAYER} was given<br>a FULL RESTORE.
8. `additem ITEM_FULL_RESTORE`
9. Activer · `FLAG_GOT_FULL_RESTORE_FROM_THREE_ISLAND_DEFENDER`
10. Texte · `YouveGotImpressiveMons`<br>You've got seriously impressive<br>POKéMON with you.

**[NoRoomForFullRestore](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland/scripts.inc#L56)**

1. Texte · `OhYourBagIsFull`<br>Oh?<br>Your BAG is full.

**[BikerArgumentScene](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland/scripts.inc#L61)**

1. `call_if_eq VAR_TEMP_1, 1, PlayerFaceLeft`
2. `call_if_eq VAR_TEMP_1, 2, PlayerFaceLeft`
3. **THREE_ISLAND_ANTIBIKER1** · sur place →
4. Attendre la fin des mouvements
5. Texte · `GoBackToKanto`<br>We don't need you people bringing<br>your noise and trouble here!<br><br>We're asking you to go back to<br>KANTO!
6. `call_if_eq VAR_TEMP_1, 0, PlayerFaceRight`
7. `call_if_eq VAR_TEMP_1, 1, PlayerFaceRight`
8. `call_if_eq VAR_TEMP_1, 2, PlayerFaceBiker`
9. **THREE_ISLAND_BIKER1** · sur place ←
10. Attendre la fin des mouvements
11. Texte · `BossIsOnHisWay`<br>Hey, go cry somewhere else.<br>Our boss is on his way.<br><br>When he gets here, we'll give you<br>a k-rad motorbike show you won't<br>↳ soon forget!
12. `call_if_eq VAR_TEMP_1, 0, PlayerFaceUp`
13. `call_if_eq VAR_TEMP_1, 1, PlayerFaceUp`
14. `call_if_eq VAR_TEMP_1, 2, PlayerFaceAntiBiker`
15. **THREE_ISLAND_ANTIBIKER2** · sur place →
16. Attendre la fin des mouvements
17. Texte · `GetOffIslandNow`<br>W-what!? Not on your life!<br>Get off the island now!
18. `call_if_eq VAR_TEMP_1, 0, PlayerFaceRight`
19. `call_if_eq VAR_TEMP_1, 1, PlayerFaceRight`
20. `call_if_eq VAR_TEMP_1, 2, PlayerFaceBiker`
21. **THREE_ISLAND_BIKER3** · sur place ←
22. Attendre la fin des mouvements
23. Texte · `WhosGonnaMakeMe`<br>Who's gonna make me?

**[PlayerFaceUp](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland/scripts.inc#L87)**

1. **PLAYER** · pivot ↑
2. Attendre la fin des mouvements

**[PlayerFaceDown](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland/scripts.inc#L93)**

1. **PLAYER** · pivot ↓
2. Attendre la fin des mouvements

**[PlayerFaceLeft](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland/scripts.inc#L98)**

1. **PLAYER** · pivot ←
2. Attendre la fin des mouvements

**[PlayerFaceRight](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland/scripts.inc#L103)**

1. **PLAYER** · pivot →
2. Attendre la fin des mouvements

**[PlayerFaceBiker](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland/scripts.inc#L108)**

1. `getplayerxy VAR_0x8004, VAR_0x8005`
2. `goto_if_ge VAR_0x8004, 9, PlayerFaceUp`
3. Rejoindre · `PlayerFaceRight`

**[PlayerFaceAntiBiker](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland/scripts.inc#L114)**

1. `getplayerxy VAR_0x8004, VAR_0x8005`
2. `goto_if_ge VAR_0x8004, 9, PlayerFaceLeft`
3. Rejoindre · `PlayerFaceUp`

**[AntiBiker2](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland/scripts.inc#L120)**

1. `goto_if_eq VAR_MAP_SCENE_THREE_ISLAND, 4, AntiBiker2BikersGone`
2. État · `VAR_TEMP_1, 1`
3. Appeler · `BikerArgumentScene`

**[AntiBiker2BikersGone](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland/scripts.inc#L128)**

1. **THREE_ISLAND_ANTIBIKER2** · face au joueur
2. Attendre la fin des mouvements
3. Texte · `LostelleWentOffTowardsBondBridge`<br>It'd be fantastic if someone as<br>strong as you lived here.<br><br>I hope you'll at least stay here<br>a while.<br><br>…I beg your pardon?<br>You're looking for LOSTELLE?<br><br>LOSTELLE went off towards BOND<br>BRIDGE a while ago.

**[BikerBossIntroTrigger](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland/scripts.inc#L135)**

1. **THREE_ISLAND_ANTIBIKER1** · sur place →
2. Attendre la fin des mouvements
3. Texte · `AreYouBossGoBackToKanto`<br>Are you the boss?<br>Go back to KANTO right now!
4. **PAXTON** · sur place ←
5. Attendre la fin des mouvements
6. Texte · `JustGotHerePal`<br>Hah?<br><br>I just got here, pal.<br><br>What's with the hostile attitude?<br>It's mighty cold of you!
7. **THREE_ISLAND_ANTIBIKER1** · sur place →
8. Attendre la fin des mouvements
9. Texte · `FollowersRaisingHavoc`<br>Your gang of followers have been<br>raising havoc on their bikes.<br><br>Do you have any idea how much<br>trouble they've caused us on the<br>↳ island?
10. **PAXTON** · sur place ←
11. Attendre la fin des mouvements
12. Texte · `OughtToBeThankingUs`<br>No, man, I don't get it at all.<br><br>Look at this place.<br>What do you do for entertainment?<br><br>You ought to be thanking us for<br>livening up this sleepy village.<br><br>But hey, if you insist, you can try<br>making us leave.
13. **THREE_ISLAND_ANTIBIKER1** · sur place →
14. Attendre la fin des mouvements
15. Texte · `YouCowardsToughInPack`<br>Grr… You cowards…<br>So tough in a pack…
16. État · `VAR_MAP_SCENE_THREE_ISLAND, 3`

**[BattleBikersTriggerLeft](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland/scripts.inc#L165)**

1. État · `VAR_TEMP_1, 0`
2. Rejoindre · `BattleBikersScene`

**[BattleBikersTriggerMidLeft](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland/scripts.inc#L171)**

1. État · `VAR_TEMP_1, 1`
2. Rejoindre · `BattleBikersScene`

**[BattleBikersTriggerMid](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland/scripts.inc#L177)**

1. État · `VAR_TEMP_1, 2`
2. Rejoindre · `BattleBikersScene`

**[BattleBikersTriggerMidRight](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland/scripts.inc#L183)**

1. État · `VAR_TEMP_1, 3`
2. Rejoindre · `BattleBikersScene`

**[BattleBikersTriggerRight](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland/scripts.inc#L189)**

1. État · `VAR_TEMP_1, 4`
2. Rejoindre · `BattleBikersScene`

**[BattleBikersScene](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland/scripts.inc#L195)**

1. **THREE_ISLAND_BIKER1** · pivot ↓
2. Attendre la fin des mouvements
3. `playse SE_PIN`
4. **THREE_ISLAND_BIKER1** · !
5. Attendre la fin des mouvements
6. **THREE_ISLAND_BIKER1** · pause 16 ×3
7. Attendre la fin des mouvements
8. **THREE_ISLAND_BIKER1** · ↓
9. Attendre la fin des mouvements
10. `playbgm MUS_ENCOUNTER_BOY, 0`
11. `msgbox WannaMakeSomethingOfYourStaring, MSGBOX_YESNO`
12. Texte · `WannaMakeSomethingOfYourStaring`<br>You, what are you staring at?<br>Don't you know it's not polite?<br><br>You wanna make something of it<br>or what?
13. `goto_if_eq VAR_RESULT, NO, LeaveBikersAlone`
14. Texte · `Biker1Intro`<br>Heh, I like your guts.<br>You'll be losing money to me, but…
15. État · `VAR_LAST_TALKED, THREE_ISLAND_BIKER1`
16. **Combat** · `TRAINER_BIKER_GOON` · Koffing 37, Grimer 37
17. Défaite · `Biker1Defeat`<br>Wha…<br>What is this kid?!
18. **THREE_ISLAND_BIKER1** · sur place ↓
19. Attendre la fin des mouvements
20. Texte · `Biker1PostBattle`<br>Aww, man…<br>Don't you dare laugh!
21. Fermer la boîte
22. **THREE_ISLAND_BIKER2** · ↓
23. Attendre la fin des mouvements
24. `playbgm MUS_ENCOUNTER_BOY, 0`
25. Texte · `Biker2Intro`<br>Aren't you from KANTO?<br>You should be on our side!
26. État · `VAR_LAST_TALKED, THREE_ISLAND_BIKER2`
27. **Combat** · `TRAINER_BIKER_GOON_2` · Koffing 38
28. Défaite · `Biker2Defeat`<br>Stop fooling around!
29. **THREE_ISLAND_BIKER2** · sur place ↓
30. Attendre la fin des mouvements
31. Texte · `Biker2PostBattle`<br>What's the matter with you,<br>getting all hot like that?<br><br>Totally uncool, man!
32. Fermer la boîte
33. **THREE_ISLAND_BIKER3** · ↓
34. Attendre la fin des mouvements
35. `playbgm MUS_ENCOUNTER_BOY, 0`
36. Texte · `Biker3Intro`<br>We invited the boss out here,<br>but you had to mess it up!<br><br>You embarrassed us, man!
37. État · `VAR_LAST_TALKED, THREE_ISLAND_BIKER3`
38. **Combat** · `TRAINER_BIKER_GOON_3` · Grimer 38
39. Défaite · `Biker3Defeat`<br>… … …   … … …
40. **THREE_ISLAND_BIKER3** · pivot ←
41. Attendre la fin des mouvements
42. **THREE_ISLAND_BIKER4** · pivot ↓
43. **THREE_ISLAND_BIKER5** · pivot ↓
44. Attendre la fin des mouvements
45. Texte · `Biker3PostBattle`<br>Boss, I'm telling you, you've gotta<br>do something about this kid!
46. Fermer la boîte
47. Pause · `45`
48. `call_if_eq VAR_TEMP_1, 0, PaxtonApproachLeft`
49. `call_if_eq VAR_TEMP_1, 1, PaxtonApproachMidLeft`
50. `call_if_eq VAR_TEMP_1, 2, PaxtonApproachMid`
51. `call_if_eq VAR_TEMP_1, 3, PaxtonApproachMidRight`
52. `call_if_eq VAR_TEMP_1, 4, PaxtonApproachRight`
53. `playbgm MUS_ENCOUNTER_BOY, 0`
54. Texte · `PaxtonIntro`<br>I've been watching you, and I'd say<br>you've done enough.<br><br>What are you, their friend or<br>something?<br><br>Then I guess you'll be battling me<br>in their place.
55. État · `VAR_LAST_TALKED, PAXTON`
56. **Combat** · `TRAINER_CUE_BALL_PAXTON` · Weezing 39, Muk 39
57. Défaite · `PaxtonDefeat`<br>All right, enough!<br>We'll leave like you wanted!<br><br>We'll be happy to see the last of<br>this boring island!
58. Texte · `PaxtonPostBattle`<br>Humph! Yeah, go right on hanging<br>around with these hayseeds!
59. Fermer la boîte
60. `fadescreen FADE_TO_BLACK`
61. Retirer · `PAXTON`
62. Retirer · `THREE_ISLAND_BIKER1`
63. Retirer · `THREE_ISLAND_BIKER2`
64. Retirer · `THREE_ISLAND_BIKER3`
65. Retirer · `THREE_ISLAND_BIKER4`
66. Retirer · `THREE_ISLAND_BIKER5`
67. Retirer · `THREE_ISLAND_BIKER6`
68. `fadescreen FADE_FROM_BLACK`
69. État · `VAR_MAP_SCENE_THREE_ISLAND, 4`

**[PaxtonApproachLeft](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland/scripts.inc#L264)**

1. **THREE_ISLAND_BIKER3** · pivot ↓
2. **PAXTON** · ↓ · ← · pivot ↓
3. Attendre la fin des mouvements

**[PaxtonApproachMidLeft](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland/scripts.inc#L270)**

1. **THREE_ISLAND_BIKER3** · pivot ↓
2. **PAXTON** · ↓
3. Attendre la fin des mouvements

**[PaxtonApproachMid](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland/scripts.inc#L276)**

1. **THREE_ISLAND_BIKER3** · pivot ↓
2. **PAXTON** · ↓ ×2 · pivot →
3. **PLAYER** · pause 16 ×2 · pivot ←
4. Attendre la fin des mouvements

**[PaxtonApproachMidRight](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland/scripts.inc#L283)**

1. **THREE_ISLAND_BIKER3** · pivot ↓
2. **PLAYER** · pause 16 ×2 · pivot ←
3. **PAXTON** · ↓ ×2 · → · pivot →
4. Attendre la fin des mouvements

**[PaxtonApproachRight](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland/scripts.inc#L290)**

1. **THREE_ISLAND_BIKER3** · pivot ↓
2. **PLAYER** · pause 16 ×2 · pivot ←
3. **PAXTON** · ↓ ×2 · → ×2 · pivot →
4. Attendre la fin des mouvements

**[LeaveBikersAlone](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland/scripts.inc#L297)**

1. Texte · `ThatsSmart`<br>That's smart.<br>Keep your nose out of this.
2. Fermer la boîte
3. **PLAYER** · ↓
4. Attendre la fin des mouvements
5. **THREE_ISLAND_BIKER1** · ↑ · pivot ←
6. Attendre la fin des mouvements
7. `fadedefaultbgm`

**[Woman](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland/scripts.inc#L362)**

1. Texte · `WouldntWantToSeeBikersHereAgain`<br>THREE ISLAND is actually the most<br>populous of the islands here.<br><br>Still, it could be less sleepy.<br><br>But I wouldn't want to see goons<br>like those BIKERS here again.

**[LittleBoy](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland/scripts.inc#L366)**

1. Texte · `WhenDodouEvolvesGoingToPlayGame`<br>I'm going to train my DODUO in the<br>BERRY FOREST.<br><br>When it evolves, I'm going to play<br>a game on TWO ISLAND.

**[Doduo](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland/scripts.inc#L370)**

1. Se tourner vers le joueur
2. `playmoncry SPECIES_DODUO, CRY_MODE_NORMAL`
3. Texte · `Doduo`<br>DODUO: Gigiih!

**[IslandSign](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland/scripts.inc#L380)**

1. Texte · `IslandSign`<br>THREE ISLAND<br>Kin Island of Family Bonding

**[Biker6](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland/scripts.inc#L384)**

1. Texte · `IslandBelongsToUs`<br>Hyahoo!<br><br>From this day on, this island<br>belongs to us!

**[ItemZinc](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/item_ball_scripts.inc#L409)**

1. `finditem ITEM_ZINC`

## ThreeIsland_BondBridge

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_BondBridge/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_BondBridge/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 27, 10 | `WOMAN_2` | `WANDER_AROUND (1, 1)` | `Nikki` | `0` |
| 68, 10 | `WOMAN_2` | `FACE_LEFT` | `Violet` | `0` |
| 33, 13 | `TUBER_F` | `FACE_RIGHT` | `Amira` | `0` |
| 50, 11 | `TUBER_F` | `WALK_LEFT_AND_RIGHT (2, 1)` | `Alexis` | `0` |
| 36, 4 | `SWIMMER_F_WATER` | `LOOK_AROUND` | `Tisha` | `0` |
| 77, 5 | `LITTLE_GIRL` | `FACE_DOWN` | `Joy` | `0` |
| 78, 5 | `LITTLE_GIRL` | `FACE_DOWN` | `Meg` | `0` |
| 72, 8 | `CUT_TREE` | `LOOK_AROUND` | `CutTree` | `FLAG_TEMP_12` |
| 86, 13 | `CUT_TREE` | `LOOK_AROUND` | `CutTree` | `FLAG_TEMP_13` |
| 14, 7 | `sign` | `—` | `BerryForestSign` | `—` |
| 91, 9 | `sign` | `—` | `BondBridgeSign` | `—` |

**[BerryForestSign](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_BondBridge/scripts.inc#L4)**

1. Texte · `BerryForestAhead`<br>BERRY FOREST AHEAD

**[BondBridgeSign](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_BondBridge/scripts.inc#L8)**

1. Texte · `BondBridgeSign`<br>BOND BRIDGE<br>Please be quiet when crossing.<br><br>BERRY FOREST AHEAD

**[Nikki](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2137)**

1. **Combat** · `TRAINER_AROMA_LADY_NIKKI` · Bellsprout 37, Weepinbell 37
2. Avant combat · `NikkiIntro`<br>The salty tang of the sea…<br>It tickles my heart.
3. Défaite · `NikkiDefeat`<br>…Sniff, sniff…<br>Something smells unpleasant…
4. `specialvar VAR_RESULT, ShouldTryRematchBattle`
5. `goto_if_eq VAR_RESULT, TRUE, NikkiRematch`
6. Texte · `NikkiPostBattle`<br>Perhaps that reek is your sweaty<br>POKéMON's body odor…

**[NikkiRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2144)**

1. **Combat** · `TRAINER_AROMA_LADY_NIKKI` · Bellsprout 37, Weepinbell 37
2. Avant combat · `NikkiRematchIntro`<br>Are we to battle again?
3. Défaite · `NikkiDefeat`<br>…Sniff, sniff…<br>Something smells unpleasant…
4. Texte · `NikkiPostBattle`<br>Perhaps that reek is your sweaty<br>POKéMON's body odor…

**[Violet](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2149)**

1. **Combat** · `TRAINER_AROMA_LADY_VIOLET` · Bulbasaur 36, Ivysaur 36, Ivysaur 36
2. Avant combat · `VioletIntro`<br>Where are you off to in such<br>a hurry?
3. Défaite · `VioletDefeat`<br>You're raising some wonderful<br>POKéMON.
4. `specialvar VAR_RESULT, ShouldTryRematchBattle`
5. `goto_if_eq VAR_RESULT, TRUE, VioletRematch`
6. Texte · `VioletPostBattle`<br>If you keep going this way, you'll<br>eventually reach BERRY FOREST.

**[VioletRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2156)**

1. **Combat** · `TRAINER_AROMA_LADY_VIOLET` · Bulbasaur 36, Ivysaur 36, Ivysaur 36
2. Avant combat · `VioletRematchIntro`<br>From where have you come, and<br>where are you bound?
3. Défaite · `VioletDefeat`<br>You're raising some wonderful<br>POKéMON.
4. Texte · `VioletPostBattle`<br>If you keep going this way, you'll<br>eventually reach BERRY FOREST.

**[Amira](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2161)**

1. **Combat** · `TRAINER_TUBER_AMIRA` · Poliwag 34, Poliwhirl 35, Poliwag 34
2. Avant combat · `AmiraIntro`<br>My mommy said that I can't swim<br>without my float ring.
3. Défaite · `AmiraDefeat`<br>Waaah!<br>Waaah!
4. `specialvar VAR_RESULT, ShouldTryRematchBattle`
5. `goto_if_eq VAR_RESULT, TRUE, AmiraRematch`
6. Texte · `AmiraPostBattle`<br>This year, I'm going to finally<br>learn how to swim!

**[AmiraRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2168)**

1. **Combat** · `TRAINER_TUBER_AMIRA` · Poliwag 34, Poliwhirl 35, Poliwag 34
2. Avant combat · `AmiraRematchIntro`<br>I want to swim without my float<br>ring soon.
3. Défaite · `AmiraDefeat`<br>Waaah!<br>Waaah!
4. Texte · `AmiraPostBattle`<br>This year, I'm going to finally<br>learn how to swim!

**[Alexis](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2173)**

1. **Combat** · `TRAINER_TUBER_ALEXIS` · Staryu 34, Staryu 34, Krabby 34, Krabby 34
2. Avant combat · `AlexisIntro`<br>Yay, yay!<br>POKéMON!
3. Défaite · `AlexisDefeat`<br>What happens now?
4. `specialvar VAR_RESULT, ShouldTryRematchBattle`
5. `goto_if_eq VAR_RESULT, TRUE, AlexisRematch`
6. Texte · `AlexisPostBattle`<br>Did I just win?<br>Or did I lose?

**[AlexisRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2180)**

1. **Combat** · `TRAINER_TUBER_ALEXIS` · Staryu 34, Staryu 34, Krabby 34, Krabby 34
2. Avant combat · `AlexisRematchIntro`<br>Yay, yay!<br>POKéMON!
3. Défaite · `AlexisDefeat`<br>What happens now?
4. Texte · `AlexisPostBattle`<br>Did I just win?<br>Or did I lose?

**[Tisha](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2185)**

1. **Combat** · `TRAINER_SWIMMER_FEMALE_TISHA` · Kingler 38
2. Avant combat · `TishaIntro`<br>Oh, no, don't come here!<br>Please, stay away from me!
3. Défaite · `TishaDefeat`<br>Okay, you've won!<br>Now will you please go away?
4. `specialvar VAR_RESULT, ShouldTryRematchBattle`
5. `goto_if_eq VAR_RESULT, TRUE, TishaRematch`
6. Texte · `TishaPostBattle`<br>A POKéMON bit through my <br>swimsuit.<br><br>I can't get out of the water!

**[TishaRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2192)**

1. **Combat** · `TRAINER_SWIMMER_FEMALE_TISHA` · Kingler 38
2. Avant combat · `TishaRematchIntro`<br>Oh, no, didn't I tell you already?<br>Please, stay away from me!
3. Défaite · `TishaDefeat`<br>Okay, you've won!<br>Now will you please go away?
4. Texte · `TishaPostBattle`<br>A POKéMON bit through my <br>swimsuit.<br><br>I can't get out of the water!

**[Joy](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2197)**

1. **Combat** · `TRAINER_TWINS_JOY_MEG` · Clefairy 37, Clefairy 37
2. Avant combat · `JoyIntro`<br>JOY: We'll teach you what our<br>favorite POKéMON is!
3. Défaite · `JoyDefeat`<br>JOY: Ohh…<br>MEG!
4. Défaite · `JoyNotEnoughMons`<br>JOY: I really want to battle with<br>MEG.<br><br>One POKéMON isn't enough.
5. `specialvar VAR_RESULT, ShouldTryRematchBattle`
6. `goto_if_eq VAR_RESULT, TRUE, JoyRematch`
7. Texte · `JoyPostBattle`<br>JOY: Wasn't that fun?<br>I hope we can battle again!

**[JoyRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2204)**

1. **Combat** · `TRAINER_TWINS_JOY_MEG` · Clefairy 37, Clefairy 37
2. Avant combat · `JoyRematchIntro`<br>JOY: We've gotten stronger!<br>Lots and lots!
3. Défaite · `JoyDefeat`<br>JOY: Ohh…<br>MEG!
4. Défaite · `JoyNotEnoughMons`<br>JOY: I really want to battle with<br>MEG.<br><br>One POKéMON isn't enough.
5. Texte · `JoyPostBattle`<br>JOY: Wasn't that fun?<br>I hope we can battle again!

**[Meg](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2209)**

1. **Combat** · `TRAINER_TWINS_JOY_MEG` · Clefairy 37, Clefairy 37
2. Avant combat · `MegIntro`<br>MEG: We'll show you our favorite<br>POKéMON.
3. Défaite · `MegDefeat`<br>MEG: Ohh…<br>JOY!
4. Défaite · `MegNotEnoughMons`<br>MEG: I want to battle together<br>with JOY.<br><br>One POKéMON isn't enough.
5. `specialvar VAR_RESULT, ShouldTryRematchBattle`
6. `goto_if_eq VAR_RESULT, TRUE, MegRematch`
7. Texte · `MegPostBattle`<br>MEG: JOY, wasn't that fun?

**[MegRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2216)**

1. **Combat** · `TRAINER_TWINS_JOY_MEG` · Clefairy 37, Clefairy 37
2. Avant combat · `MegRematchIntro`<br>MEG: You can't beat us today!
3. Défaite · `MegDefeat`<br>MEG: Ohh…<br>JOY!
4. Défaite · `MegNotEnoughMons`<br>MEG: I want to battle together<br>with JOY.<br><br>One POKéMON isn't enough.
5. Texte · `MegPostBattle`<br>MEG: JOY, wasn't that fun?

## ThreeIsland_BerryForest

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_BerryForest/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_BerryForest/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 4, 8 | `BERRY_FOREST_LOSTELLE` | `LOOK_AROUND` | `Lostelle` | `FLAG_HIDE_LOSTELLE_IN_BERRY_FOREST` |
| 12, 11 | `CUT_TREE` | `LOOK_AROUND` | `CutTree` | `FLAG_TEMP_12` |
| 19, 7 | `CUT_TREE` | `LOOK_AROUND` | `CutTree` | `FLAG_TEMP_13` |
| 23, 17 | `CUT_TREE` | `LOOK_AROUND` | `CutTree` | `FLAG_TEMP_14` |
| 38, 23 | `CUT_TREE` | `LOOK_AROUND` | `CutTree` | `FLAG_TEMP_15` |
| 44, 23 | `CUT_TREE` | `LOOK_AROUND` | `CutTree` | `FLAG_TEMP_16` |
| 44, 29 | `CUT_TREE` | `LOOK_AROUND` | `CutTree` | `FLAG_TEMP_17` |
| 16, 43 | `CUT_TREE` | `LOOK_AROUND` | `CutTree` | `FLAG_TEMP_18` |
| 17, 39 | `CUT_TREE` | `LOOK_AROUND` | `CutTree` | `FLAG_TEMP_19` |
| 14, 39 | `CUT_TREE` | `LOOK_AROUND` | `CutTree` | `FLAG_TEMP_1A` |
| 11, 39 | `CUT_TREE` | `LOOK_AROUND` | `CutTree` | `FLAG_TEMP_1B` |
| 12, 5 | `ITEM_BALL` | `FACE_DOWN` | `ItemMaxEther` | `FLAG_HIDE_THREE_ISLAND_BERRY_FOREST_MAX_ETHER` |
| 27, 11 | `ITEM_BALL` | `FACE_DOWN` | `ItemFullHeal` | `FLAG_HIDE_THREE_ISLAND_BERRY_FOREST_FULL_HEAL` |
| 12, 43 | `ITEM_BALL` | `FACE_DOWN` | `ItemMaxElixir` | `FLAG_HIDE_THREE_ISLAND_BERRY_FOREST_MAX_ELIXIR` |
| 7, 27 | `sign` | `—` | `BewareSign` | `—` |
| 39, 35 | `sign` | `—` | `WelcomeSign` | `—` |

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_BerryForest/scripts.inc#L1)**

1. `map_script MAP_SCRIPT_ON_TRANSITION, ThreeIsland_BerryForest_OnTransition`

**[OnTransition](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_BerryForest/scripts.inc#L5)**

1. `setworldmapflag FLAG_WORLD_MAP_THREE_ISLAND_BERRY_FOREST`
2. `setescapewarp MAP_THREE_ISLAND_BOND_BRIDGE, 12, 6`

**[Lostelle](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_BerryForest/scripts.inc#L10)**

1. Se tourner vers le joueur
2. Texte · `HelpScaryPokemon`<br>LOSTELLE: Whimper… Sniff…<br>Oh! Please, help!<br><br>A scary POKéMON appeared there<br>a little while ago.<br><br>It kept scaring.<br>It made LOSTELLE scared.<br><br>I'm too scared to move!<br>But I want to go home…
3. `playse SE_PIN`
4. **BERRY_FOREST_LOSTELLE** · !
5. Attendre la fin des mouvements
6. **BERRY_FOREST_LOSTELLE** · pivot ← · pause 16 · pivot → · pause 8 · pivot ←
7. Attendre la fin des mouvements
8. Texte · `HereItComesAgain`<br>Oh! Here it comes again!<br>No! Go away! It's scaring me!<br><br>Waaaaaaah!<br>I want my daddy!
9. `goto_if_questlog EventScript_ReleaseEnd`
10. `playmoncry SPECIES_HYPNO, CRY_MODE_ENCOUNTER`
11. Rencontre · `SPECIES_HYPNO, 30`
12. `dowildbattle`
13. `special QuestLog_CutRecording`
14. **BERRY_FOREST_LOSTELLE** · face au joueur
15. Attendre la fin des mouvements
16. Texte · `ThankYouHaveThis`<br>Ohh! That was so scary!<br>Thank you!<br><br>LOSTELLE came to pick some<br>BERRIES.<br><br>You can have this!
17. Don · `ITEM_IAPAPA_BERRY`
18. `call_if_eq VAR_RESULT, FALSE, NoRoomForBerry`
19. `special BufferBigGuyOrBigGirlString`
20. Texte · `LetsGoHome`<br>What's your name?<br><br>LOSTELLE's scared, so can I go<br>with you to my daddy's house?<br><br>Okay!<br>Let's go home!
21. Fermer la boîte
22. Activer · `FLAG_RESCUED_LOSTELLE`
23. Activer · `FLAG_HIDE_LOSTELLE_IN_BERRY_FOREST`
24. État · `VAR_MAP_SCENE_TWO_ISLAND_JOYFUL_GAME_CORNER, 2`
25. Désactiver · `FLAG_HIDE_TWO_ISLAND_GAME_CORNER_LOSTELLE`
26. Transfert · `MAP_TWO_ISLAND_JOYFUL_GAME_CORNER, 6, 6`

**[NoRoomForBerry](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_BerryForest/scripts.inc#L44)**

1. Texte · `BerryPouchIsFull`<br>Your BERRY POUCH is full.<br>I guess you don't want this.

**[WelcomeSign](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_BerryForest/scripts.inc#L56)**

1. Texte · `WelcomeToBerryForest`<br>Welcome to the BERRY FOREST<br><br>Be friendly and share BERRIES with<br>others and POKéMON.

**[BewareSign](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_BerryForest/scripts.inc#L60)**

1. Texte · `BewareWildBerryLovingMons`<br>Beware of wild, BERRY-loving<br>POKéMON!

**[ItemMaxEther](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/item_ball_scripts.inc#L589)**

1. `finditem ITEM_MAX_ETHER`

**[ItemFullHeal](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/item_ball_scripts.inc#L593)**

1. `finditem ITEM_FULL_HEAL`

**[ItemMaxElixir](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/item_ball_scripts.inc#L597)**

1. `finditem ITEM_MAX_ELIXIR`

## PalletTown_ProfessorOaksLab

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/PalletTown_ProfessorOaksLab/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/PalletTown_ProfessorOaksLab/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 6, 3 | `OAKS_LAB_PROF_OAK` | `FACE_DOWN` | `ProfOak` | `FLAG_HIDE_OAK_IN_HIS_LAB` |
| 5, 4 | `OAKS_LAB_RIVAL` | `FACE_DOWN` | `Rival` | `FLAG_HIDE_RIVAL_IN_LAB` |
| 4, 1 | `POKEDEX_1` | `FACE_DOWN` | `Pokedex` | `FLAG_HIDE_POKEDEX` |
| 5, 1 | `POKEDEX_2` | `FACE_DOWN` | `Pokedex` | `FLAG_HIDE_POKEDEX` |

**[SetNationalDexSceneFinished](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/PalletTown_ProfessorOaksLab/scripts.inc#L26)**

1. État · `VAR_MAP_SCENE_PALLET_TOWN_PROFESSOR_OAKS_LAB, 9`

**[ReadyOakForNationalDexScene](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/PalletTown_ProfessorOaksLab/scripts.inc#L36)**

1. Placer · `OAKS_LAB_PROF_OAK, 6, 11`
2. Posture · `OAKS_LAB_PROF_OAK, MOVEMENT_TYPE_FACE_UP`

**[EnterForNationalDexScene](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/PalletTown_ProfessorOaksLab/scripts.inc#L54)**

1. État · `VAR_FACING, DIR_NORTH`
2. **OAKS_LAB_PROF_OAK** · ↑ ×6
3. Attendre la fin des mouvements
4. Retirer · `OAKS_LAB_PROF_OAK`
5. Placer · `OAKS_LAB_PROF_OAK, 6, 3`
6. Posture · `OAKS_LAB_PROF_OAK, MOVEMENT_TYPE_FACE_DOWN`
7. Désactiver · `FLAG_HIDE_OAK_IN_HIS_LAB`
8. **PLAYER** · ↑ ×8
9. Attendre la fin des mouvements
10. Rejoindre · `NationalDexScene`

**[NationalDexScene](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/PalletTown_ProfessorOaksLab/scripts.inc#L69)**

1. Texte · `OakSightingsOfRareMons`<br>Recently, there have been sightings<br>of many rare POKéMON species.<br><br>I'm talking about POKéMON that<br>have never been seen in KANTO.<br><br>I would love to go see things for<br>myself, but I'm much too old.<br><br>Since I can't do it, {PLAYER}, I'd<br>like you to go in my place.
2. Fermer la boîte
3. `call_if_eq VAR_FACING, DIR_NORTH, NationalDexSceneRivalEnterNorth`
4. `call_if_eq VAR_FACING, DIR_SOUTH, NationalDexSceneRivalEnterSouth`
5. `call_if_eq VAR_FACING, DIR_EAST, NationalDexSceneRivalEnterEastWest`
6. `call_if_eq VAR_FACING, DIR_WEST, NationalDexSceneRivalEnterEastWest`
7. Texte · `RivalJustLetMeHandleEverything`<br>{RIVAL}: Hey, I heard that!<br><br>Gramps, what's with favoring<br>{PLAYER} over me all the time?<br><br>I went and collected more POKéMON,<br>and faster, too.<br><br>You should just let me handle<br>everything.
8. `fadedefaultbgm`
9. Texte · `OakNeedYourHelpTooNeedToSeePokedexes`<br>OAK: I know, I know.<br>Of course I need your help, too.<br><br>Now, I need to see both your<br>POKéDEXES.
10. `call_if_eq VAR_FACING, DIR_NORTH, PlayerFaceOakNorth`
11. `call_if_eq VAR_FACING, DIR_WEST, PlayerFaceOakWest`
12. Texte · `OakTookBothPokedexUnits`<br>PROF. OAK took both POKéDEX<br>units.
13. Fermer la boîte
14. Appeler · `EventScript_RestorePrevTextColor`
15. `call_if_eq VAR_FACING, DIR_NORTH, OakBringDexesToDeskNorth`
16. `call_if_eq VAR_FACING, DIR_SOUTH, OakBringDexesToDeskSouth`
17. `call_if_eq VAR_FACING, DIR_EAST, OakBringDexesToDeskEast`
18. `call_if_eq VAR_FACING, DIR_WEST, OakBringDexesToDeskWest`
19. Faire apparaître · `POKEDEX_1`
20. Faire apparaître · `POKEDEX_2`
21. Pause · `30`
22. Texte · `OakNowTheseUnitsCanRecordMoreData`<br>… … …  … … …<br><br>… … …  … … …<br><br>…And that's done!<br><br>Now these units can record data on<br>a lot more POKéMON.
23. Fermer la boîte
24. Retirer · `POKEDEX_1`
25. Retirer · `POKEDEX_2`
26. Pause · `30`
27. `call_if_eq VAR_FACING, DIR_NORTH, OakBringDexesOverNorth`
28. `call_if_eq VAR_FACING, DIR_SOUTH, OakBringDexesOverSouth`
29. `call_if_eq VAR_FACING, DIR_EAST, OakBringDexesOverEast`
30. `call_if_eq VAR_FACING, DIR_WEST, OakBringDexesOverWest`
31. `playfanfare MUS_OBTAIN_KEY_ITEM`
32. Texte · `PlayersPokedexWasUpgraded`<br>{PLAYER}'s POKéDEX was upgraded!
33. Appeler · `EventScript_RestorePrevTextColor`
34. `special EnableNationalPokedex`
35. Texte · `OakMustReallyWorkToFillPokedex`<br>Now, {PLAYER} and {RIVAL}!<br><br>This time, you really must work<br>towards filling your POKéDEXES.<br><br>I urge you to make them the best<br>and the most complete of all time!<br><br>Truly, this is a monumentally great<br>undertaking in POKéMON history!
36. Texte · `RivalIllCompleteThePokedex`<br>{RIVAL}: Gramps, calm down.<br>Don't get so excited.<br><br>I'll get the POKéDEX completed,<br>don't you worry about a thing.<br><br>I think I'll try looking around<br>ONE ISLAND first…<br><br>Anyways, I'm outta here!
37. Fermer la boîte
38. `playbgm MUS_RIVAL_EXIT, 0`
39. `call_if_eq VAR_FACING, DIR_NORTH, RivalExitNorth`
40. `call_if_eq VAR_FACING, DIR_SOUTH, RivalExit`
41. `call_if_eq VAR_FACING, DIR_EAST, RivalExit`
42. `call_if_eq VAR_FACING, DIR_WEST, RivalExit`
43. Retirer · `OAKS_LAB_RIVAL`
44. `fadedefaultbgm`
45. État · `VAR_MAP_SCENE_PALLET_TOWN_PROFESSOR_OAKS_LAB, 8`

**[NationalDexSceneRivalEnterNorth](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/PalletTown_ProfessorOaksLab/scripts.inc#L122)**

1. Placer · `OAKS_LAB_RIVAL, 5, 10`
2. Faire apparaître · `OAKS_LAB_RIVAL`
3. `playbgm MUS_ENCOUNTER_RIVAL, 0`
4. **PLAYER** · pivot ↓ · pause 16 ×5 · pause 8 · pivot ←
5. **OAKS_LAB_RIVAL** · ↑ ×6
6. Attendre la fin des mouvements

**[NationalDexSceneRivalEnterEastWest](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/PalletTown_ProfessorOaksLab/scripts.inc#L131)**

1. Placer · `OAKS_LAB_RIVAL, 6, 10`
2. Faire apparaître · `OAKS_LAB_RIVAL`
3. `playbgm MUS_ENCOUNTER_RIVAL, 0`
4. **OAKS_LAB_PROF_OAK** · pivot ↓
5. **PLAYER** · pause 4 · pivot ↓
6. **OAKS_LAB_RIVAL** · ↑ ×6
7. Attendre la fin des mouvements

**[NationalDexSceneRivalEnterSouth](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/PalletTown_ProfessorOaksLab/scripts.inc#L141)**

1. Placer · `OAKS_LAB_RIVAL, 6, 10`
2. Faire apparaître · `OAKS_LAB_RIVAL`
3. `playbgm MUS_ENCOUNTER_RIVAL, 0`
4. **OAKS_LAB_PROF_OAK** · pivot ↓
5. **OAKS_LAB_RIVAL** · ↑ ×6
6. Attendre la fin des mouvements

**[PlayerFaceOakNorth](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/PalletTown_ProfessorOaksLab/scripts.inc#L150)**

1. **PLAYER** · pivot ↑
2. Attendre la fin des mouvements

**[PlayerFaceOakWest](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/PalletTown_ProfessorOaksLab/scripts.inc#L155)**

1. **PLAYER** · pivot ←
2. Attendre la fin des mouvements

**[OakBringDexesToDeskNorth](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/PalletTown_ProfessorOaksLab/scripts.inc#L160)**

1. **OAKS_LAB_PROF_OAK** · ↑ · ← · pivot ↑ · pause 16 · pause 4
2. Attendre la fin des mouvements

**[OakBringDexesToDeskSouth](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/PalletTown_ProfessorOaksLab/scripts.inc#L165)**

1. **OAKS_LAB_PROF_OAK** · ← ×2 · ↑ · pause 16 · pause 4
2. **PLAYER** · pause 16 · pause 8 · pivot ←
3. **OAKS_LAB_RIVAL** · pause 16 · pause 8 · pivot ←
4. Attendre `OAKS_LAB_PROF_OAK`

**[OakBringDexesToDeskEast](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/PalletTown_ProfessorOaksLab/scripts.inc#L172)**

1. **OAKS_LAB_PROF_OAK** · ↑ · ← · pivot ↑ · pause 16 · pause 4
2. **PLAYER** · pause 16 · pause 8 · pivot ↑
3. Attendre `OAKS_LAB_PROF_OAK`

**[OakBringDexesToDeskWest](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/PalletTown_ProfessorOaksLab/scripts.inc#L178)**

1. **OAKS_LAB_PROF_OAK** · ↑ · ← · pivot ↑ · pause 16 · pause 4
2. Attendre la fin des mouvements

**[TryStartNationalDexScene](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/PalletTown_ProfessorOaksLab/scripts.inc#L904)**

1. Appeler · `PokedexRating_EventScript_RateInPerson`
2. Fermer la boîte
3. `goto_if_lt VAR_0x8009, 60, DontStartNationalDexScene`
4. `goto_if_unset FLAG_WORLD_MAP_ONE_ISLAND, DontStartNationalDexScene`
5. Pause · `30`
6. Texte · `OakFavorToAskYouPlayer`<br>Ah, now this is excellent!<br><br>{PLAYER}, I have another important<br>favor to ask of you.<br><br>I need you to listen closely.
7. Rejoindre · `NationalDexScene`

**[DontStartNationalDexScene](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/PalletTown_ProfessorOaksLab/scripts.inc#L914)**

1. Fin du bloc.

**[OakBringDexesOverNorth](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/PalletTown_ProfessorOaksLab/scripts.inc#L686)**

1. **OAKS_LAB_PROF_OAK** · → · ↓
2. Attendre la fin des mouvements

**[OakBringDexesOverSouth](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/PalletTown_ProfessorOaksLab/scripts.inc#L691)**

1. **OAKS_LAB_PROF_OAK** · ↓ · →
2. Attendre la fin des mouvements

**[OakBringDexesOverEast](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/PalletTown_ProfessorOaksLab/scripts.inc#L696)**

1. **OAKS_LAB_PROF_OAK** · → · ↓
2. **PLAYER** · pause 16 · pause 8 · pivot →
3. Attendre la fin des mouvements

**[OakBringDexesOverWest](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/PalletTown_ProfessorOaksLab/scripts.inc#L702)**

1. **OAKS_LAB_PROF_OAK** · → · ↓
2. Attendre la fin des mouvements

**[RivalExitNorth](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/PalletTown_ProfessorOaksLab/scripts.inc#L1019)**

1. **PLAYER** · pause 4 · pivot ↓
2. **OAKS_LAB_RIVAL** · ↓ ×6
3. Attendre la fin des mouvements

**[RivalExit](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/PalletTown_ProfessorOaksLab/scripts.inc#L1025)**

1. **OAKS_LAB_RIVAL** · ↓ ×6
2. Attendre la fin des mouvements

## VermilionCity

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/VermilionCity/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/VermilionCity/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 24, 33 | `VERMILION_FERRY_SAILOR` | `FACE_UP` | `FerrySailor` | `0` |

**[FerrySailor](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/VermilionCity/scripts.inc#L49)**

1. Se tourner vers le joueur
2. `goto_if_eq VAR_MAP_SCENE_VERMILION_CITY, 3, CheckSeagallopPresent`
3. Texte · `WelcomeToTheSSAnne`<br>Welcome to the S.S. ANNE!

**[CheckHasMysticTicket](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/VermilionCity/scripts.inc#L57)**

1. `goto_if_unset FLAG_ENABLE_SHIP_NAVEL_ROCK, EventScript_SetResultFalse`
2. `checkitem ITEM_MYSTIC_TICKET`
3. `goto_if_eq VAR_RESULT, FALSE, EventScript_SetResultFalse`
4. Rejoindre · `EventScript_SetResultTrue`

**[CheckHasAuroraTicket](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/VermilionCity/scripts.inc#L64)**

1. `goto_if_unset FLAG_ENABLE_SHIP_BIRTH_ISLAND, EventScript_SetResultFalse`
2. `checkitem ITEM_AURORA_TICKET`
3. `goto_if_eq VAR_RESULT, FALSE, EventScript_SetResultFalse`
4. Rejoindre · `EventScript_SetResultTrue`

**[CheckSeagallopPresent](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/VermilionCity/scripts.inc#L71)**

1. État · `VAR_0x8004, SEAGALLOP_VERMILION_CITY`
2. `goto_if_ge VAR_MAP_SCENE_ONE_ISLAND_POKEMON_CENTER_1F, 5, ChooseSeagallopDestRainbowPass`
3. `goto_if_ge VAR_MAP_SCENE_ONE_ISLAND_POKEMON_CENTER_1F, 1, ChooseSeagallopDestTriPass`
4. Texte · `TheShipSetSail`<br>The ship set sail.

**[ChooseSeagallopDestRainbowPass](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/VermilionCity/scripts.inc#L79)**

1. `goto_if_questlog EventScript_ReleaseEnd`
2. `special QuestLog_CutRecording`
3. Appeler · `CheckHasMysticTicket`
4. `goto_if_eq VAR_RESULT, TRUE, HasMysticTicket`
5. Appeler · `CheckHasAuroraTicket`
6. `goto_if_eq VAR_RESULT, TRUE, HasAuroraTicket`
7. État · `VAR_0x8004, SEAGALLOP_VERMILION_CITY`
8. Texte · `BoardSeagallopRainbowPass`<br>Ah, you have a RAINBOW PASS.<br><br>Would you like to board<br>a SEAGALLOP ferry?
9. Rejoindre · `EventScript_SeviiDestinationsPage1`

**[HasMysticTicket](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/VermilionCity/scripts.inc#L92)**

1. Appeler · `CheckHasAuroraTicket`
2. `goto_if_eq VAR_RESULT, TRUE, HasMysticAndAuroraTickets`
3. `call_if_unset FLAG_SHOWN_MYSTIC_TICKET, ShowMysticTicket`
4. Texte · `BoardSeagallopFerry`<br>Would you like to board<br>a SEAGALLOP ferry?
5. `multichoice 17, 6, MULTICHOICE_SEVII_NAVEL, FALSE`
6. `switch VAR_RESULT`
7. `case 0, EventScript_SeviiDestinationsPage1`
8. `case 1, EventScript_SailToNavelRock`
9. `case 2, EventScript_CancelSail`
10. `case 127, EventScript_CancelSail`

**[ShowMysticTicket](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/VermilionCity/scripts.inc#L106)**

1. Activer · `FLAG_SHOWN_MYSTIC_TICKET`
2. Texte · `OhMysticTicketTakeYouToNavelRock`<br>Oh! That's a MYSTICTICKET!<br>Now that is rare.<br><br>We'll be happy to take you to<br>NAVEL ROCK anytime.

**[HasAuroraTicket](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/VermilionCity/scripts.inc#L111)**

1. `call_if_unset FLAG_SHOWN_AURORA_TICKET, ShowAuroraTicket`
2. Texte · `BoardSeagallopFerry`<br>Would you like to board<br>a SEAGALLOP ferry?
3. `multichoice 13, 6, MULTICHOICE_SEVII_BIRTH, FALSE`
4. `switch VAR_RESULT`
5. `case 0, EventScript_SeviiDestinationsPage1`
6. `case 1, EventScript_SailToBirthIsland`
7. `case 2, EventScript_CancelSail`
8. `case 127, EventScript_CancelSail`

**[ShowAuroraTicket](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/VermilionCity/scripts.inc#L123)**

1. Activer · `FLAG_SHOWN_AURORA_TICKET`
2. Texte · `OhAuroraTicketTakeYouToBirthIsland`<br>Oh! That's an AURORATICKET!<br>Now that is rare.<br><br>We'll be happy to take you to<br>BIRTH ISLAND anytime.

**[HasMysticAndAuroraTickets](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/VermilionCity/scripts.inc#L128)**

1. `call_if_unset FLAG_SHOWN_MYSTIC_TICKET, ShowMysticTicket`
2. `call_if_unset FLAG_SHOWN_AURORA_TICKET, ShowAuroraTicket`
3. Texte · `BoardSeagallopFerry`<br>Would you like to board<br>a SEAGALLOP ferry?
4. `multichoice 13, 5, MULTICHOICE_SEVII_NAVEL_BIRTH, FALSE`
5. `switch VAR_RESULT`
6. `case 0, EventScript_SeviiDestinationsPage1`
7. `case 1, EventScript_SailToNavelRock`
8. `case 2, EventScript_SailToBirthIsland`
9. `case 3, EventScript_CancelSail`
10. `case 127, EventScript_CancelSail`

**[SailToNavelRock](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/VermilionCity/scripts.inc#L142)**

1. Texte · `Seagallop10Departing`<br>Okay, everything's in order for you<br>to board a special ferry.<br><br>SEAGALLOP HI-SPEED 10 will be<br>departing immediately.
2. État · `VAR_0x8004, SEAGALLOP_VERMILION_CITY`
3. État · `VAR_0x8006, SEAGALLOP_NAVEL_ROCK`
4. Rejoindre · `EventScript_SetSail`

**[SailToBirthIsland](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/VermilionCity/scripts.inc#L149)**

1. Texte · `Seagallop12Departing`<br>Okay, everything's in order for you<br>to board a special ferry.<br><br>SEAGALLOP HI-SPEED 12 will be<br>departing immediately.
2. État · `VAR_0x8004, SEAGALLOP_VERMILION_CITY`
3. État · `VAR_0x8006, SEAGALLOP_BIRTH_ISLAND`
4. Rejoindre · `EventScript_SetSail`

**[ChooseSeagallopDestTriPass](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/VermilionCity/scripts.inc#L156)**

1. Texte · `BoardSeagallopTriPass`<br>Ah, you have a TRI-PASS.<br><br>Would you like to board<br>a SEAGALLOP ferry?
2. État · `VAR_0x8004, SEAGALLOP_VERMILION_CITY`
3. `multichoice 19, 5, MULTICHOICE_SEAGALLOP_123, FALSE`
4. `switch VAR_RESULT`
5. `case 0, EventScript_SailToOneIsland2`
6. `case 1, EventScript_SailToTwoIsland2`
7. `case 2, EventScript_SailToThreeIsland2`
8. `case 3, EventScript_CancelSail`
9. `case 127, EventScript_CancelSail`

**[CheckSeagallopPresentTrigger](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/VermilionCity/scripts.inc#L209)**

1. État · `VAR_0x8004, SEAGALLOP_VERMILION_CITY`
2. `goto_if_ge VAR_MAP_SCENE_ONE_ISLAND_POKEMON_CENTER_1F, 5, ChooseSeagallopDestRainbowPass`
3. `goto_if_ge VAR_MAP_SCENE_ONE_ISLAND_POKEMON_CENTER_1F, 1, ChooseSeagallopDestTriPass`
4. Texte · `TheShipSetSail`<br>The ship set sail.
5. Fermer la boîte
6. Rejoindre · `WalkUpPier`

**[ChooseDestFromOneIsland](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/seagallop.inc#L2)**

1. `goto_if_ge VAR_MAP_SCENE_ONE_ISLAND_POKEMON_CENTER_1F, 5, EventScript_SeviiDestinationsPage1`
2. `goto_if_ge VAR_MAP_SCENE_CINNABAR_ISLAND, 4, EventScript_ChooseDestFromOneIslandVermilionAllowed`
3. `multichoice 19, 6, MULTICHOICE_ISLAND_23, FALSE`
4. `switch VAR_RESULT`
5. `case 0, EventScript_SailToTwoIsland2`
6. `case 1, EventScript_SailToThreeIsland2`
7. `case 2, EventScript_CancelSail`
8. `case SCR_MENU_CANCEL, EventScript_CancelSail`

**[ChooseDestFromOneIslandVermilionAllowed](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/seagallop.inc#L13)**

1. `multichoice 19, 5, MULTICHOICE_SEAGALLOP_V23, FALSE`
2. `switch VAR_RESULT`
3. `case 0, EventScript_SailToVermilion2`
4. `case 1, EventScript_SailToTwoIsland2`
5. `case 2, EventScript_SailToThreeIsland2`
6. `case 3, EventScript_CancelSail`
7. `case SCR_MENU_CANCEL, EventScript_CancelSail`

**[ChooseDestFromTwoIsland](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/seagallop.inc#L23)**

1. `goto_if_ge VAR_MAP_SCENE_ONE_ISLAND_POKEMON_CENTER_1F, 5, EventScript_SeviiDestinationsPage1`
2. `goto_if_ge VAR_MAP_SCENE_CINNABAR_ISLAND, 4, EventScript_ChooseDestFromTwoIslandVermilionAllowed`
3. `multichoice 19, 6, MULTICHOICE_ISLAND_13, FALSE`
4. `switch VAR_RESULT`
5. `case 0, EventScript_SailToOneIsland2`
6. `case 1, EventScript_SailToThreeIsland2`
7. `case 2, EventScript_CancelSail`
8. `case SCR_MENU_CANCEL, EventScript_CancelSail`

**[ChooseDestFromTwoIslandVermilionAllowed](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/seagallop.inc#L34)**

1. `multichoice 19, 5, MULTICHOICE_SEAGALLOP_V13, FALSE`
2. `switch VAR_RESULT`
3. `case 0, EventScript_SailToVermilion2`
4. `case 1, EventScript_SailToOneIsland2`
5. `case 2, EventScript_SailToThreeIsland2`
6. `case 3, EventScript_CancelSail`
7. `case SCR_MENU_CANCEL, EventScript_CancelSail`

**[SailToVermilion2](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/seagallop.inc#L44)**

1. État · `VAR_0x8006, SEAGALLOP_VERMILION_CITY`
2. Rejoindre · `EventScript_SailToDest`

**[SailToOneIsland2](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/seagallop.inc#L49)**

1. État · `VAR_0x8006, SEAGALLOP_ONE_ISLAND`
2. Rejoindre · `EventScript_SailToDest`

**[SailToTwoIsland2](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/seagallop.inc#L54)**

1. État · `VAR_0x8006, SEAGALLOP_TWO_ISLAND`
2. Rejoindre · `EventScript_SailToDest`

**[SailToThreeIsland2](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/seagallop.inc#L59)**

1. État · `VAR_0x8006, SEAGALLOP_THREE_ISLAND`
2. Rejoindre · `EventScript_SailToDest`

**[ChooseDestFromIsland](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/seagallop.inc#L64)**

1. `goto_if_ge VAR_MAP_SCENE_ONE_ISLAND_POKEMON_CENTER_1F, 5, EventScript_SeviiDestinationsPage1`
2. `goto_if_ge VAR_MAP_SCENE_CINNABAR_ISLAND, 4, EventScript_ChooseDestFromIslandVermilionAllowed`
3. `multichoice 19, 6, MULTICHOICE_ISLAND_12, FALSE`
4. `switch VAR_RESULT`
5. `case 0, EventScript_SailToOneIsland2`
6. `case 1, EventScript_SailToTwoIsland2`
7. `case 2, EventScript_CancelSail`
8. `case SCR_MENU_CANCEL, EventScript_CancelSail`

**[ChooseDestFromIslandVermilionAllowed](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/seagallop.inc#L75)**

1. `multichoice 19, 5, MULTICHOICE_SEAGALLOP_V12, FALSE`
2. `switch VAR_RESULT`
3. `case 0, EventScript_SailToVermilion2`
4. `case 1, EventScript_SailToOneIsland2`
5. `case 2, EventScript_SailToTwoIsland2`
6. `case 3, EventScript_CancelSail`
7. `case SCR_MENU_CANCEL, EventScript_CancelSail`

**[SailToDest](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/seagallop.inc#L85)**

1. `specialvar VAR_RESULT, GetSeagallopNumber`
2. `buffernumberstring STR_VAR_1, VAR_RESULT`
3. `goto_if_eq VAR_0x8004, SEAGALLOP_VERMILION_CITY, EventScript_DepartingVermilion`
4. `goto_if_ne VAR_0x8004, SEAGALLOP_VERMILION_CITY, EventScript_DepartingNotVermilion`

**[DepartingVermilion](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/seagallop.inc#L92)**

1. Texte · `Seagallop7Departing`<br>Okay, everything's in order.<br><br>SEAGALLOP HI-SPEED 7 will be<br>departing immediately.
2. Rejoindre · `EventScript_SetSail`

**[DepartingNotVermilion](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/seagallop.inc#L97)**

1. Texte · `AllAboardSeagallopNum`<br>All right!<br>All aboard SEAGALLOP HI-SPEED {STR_VAR_1}!
2. Rejoindre · `EventScript_SetSail`

**[SetSail](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/seagallop.inc#L102)**

1. Fermer la boîte
2. Pause · `20`
3. `goto_if_questlog EventScript_ReleaseEnd`
4. `special QuestLog_CutRecording`
5. `fadescreen FADE_TO_BLACK`
6. `special DoSeagallopFerryScene`

**[CancelSail](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/seagallop.inc#L112)**

1. `specialvar VAR_RESULT, IsPlayerLeftOfVermilionSailor`
2. `goto_if_eq VAR_RESULT, TRUE, WalkUpPier`

**[WalkUpPier](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/seagallop.inc#L118)**

1. Fermer la boîte
2. **VERMILION_FERRY_SAILOR** · orientation initiale
3. **PLAYER** · ↑
4. Attendre la fin des mouvements

**[SeviiDestinationsPage1](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/seagallop.inc#L130)**

1. État · `VAR_0x8005, 0`
2. `special DrawSeagallopDestinationMenu`
3. `specialvar VAR_0x8006, GetSelectedSeagallopDestination`
4. `switch VAR_0x8006`
5. `case SEAGALLOP_VERMILION_CITY, EventScript_SailToVermilionCity`
6. `case SEAGALLOP_ONE_ISLAND,     EventScript_SailToOneIsland`
7. `case SEAGALLOP_TWO_ISLAND,     EventScript_SailToTwoIsland`
8. `case SEAGALLOP_THREE_ISLAND,   EventScript_SailToThreeIsland`
9. `case SEAGALLOP_FOUR_ISLAND,    EventScript_SailToFourIsland`
10. `case SEAGALLOP_MORE,           EventScript_SeviiDestinationsPage2`
11. `case SCR_MENU_CANCEL,          EventScript_CancelSail`

**[SeviiDestinationsPage2](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/seagallop.inc#L145)**

1. État · `VAR_0x8005, 1`
2. `special DrawSeagallopDestinationMenu`
3. `specialvar VAR_0x8006, GetSelectedSeagallopDestination`
4. `switch VAR_0x8006`
5. `case SEAGALLOP_FOUR_ISLAND,  EventScript_SailToFourIsland`
6. `case SEAGALLOP_FIVE_ISLAND,  EventScript_SailToFiveIsland`
7. `case SEAGALLOP_SIX_ISLAND,   EventScript_SailToSixIsland`
8. `case SEAGALLOP_SEVEN_ISLAND, EventScript_SailToSevenIsland`
9. `case SEAGALLOP_MORE,         EventScript_SeviiDestinationsPage1`
10. `case SCR_MENU_CANCEL,        EventScript_CancelSail`

**[SailToVermilionCity](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/seagallop.inc#L159)**

1. État · `VAR_0x8006, SEAGALLOP_VERMILION_CITY`
2. Rejoindre · `EventScript_SailToDest`

**[SailToOneIsland](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/seagallop.inc#L164)**

1. État · `VAR_0x8006, SEAGALLOP_ONE_ISLAND`
2. Rejoindre · `EventScript_SailToDest`

**[SailToTwoIsland](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/seagallop.inc#L169)**

1. État · `VAR_0x8006, SEAGALLOP_TWO_ISLAND`
2. Rejoindre · `EventScript_SailToDest`

**[SailToThreeIsland](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/seagallop.inc#L174)**

1. État · `VAR_0x8006, SEAGALLOP_THREE_ISLAND`
2. Rejoindre · `EventScript_SailToDest`

**[SailToFourIsland](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/seagallop.inc#L179)**

1. État · `VAR_0x8006, SEAGALLOP_FOUR_ISLAND`
2. Rejoindre · `EventScript_SailToDest`

**[SailToFiveIsland](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/seagallop.inc#L184)**

1. État · `VAR_0x8006, SEAGALLOP_FIVE_ISLAND`
2. Rejoindre · `EventScript_SailToDest`

**[SailToSixIsland](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/seagallop.inc#L189)**

1. État · `VAR_0x8006, SEAGALLOP_SIX_ISLAND`
2. Rejoindre · `EventScript_SailToDest`

**[SailToSevenIsland](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/seagallop.inc#L194)**

1. État · `VAR_0x8006, SEAGALLOP_SEVEN_ISLAND`
2. Rejoindre · `EventScript_SailToDest`

## MtEmber_Exterior

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/MtEmber_Exterior/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/MtEmber_Exterior/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 29, 45 | `HIKER` | `FACE_UP` | `ExplosionTutor` | `0` |
| 41, 40 | `MT_EMBER_GRUNT1` | `FACE_RIGHT` | `Grunt1` | `FLAG_HIDE_MT_EMBER_EXTERIOR_ROCKETS` |
| 42, 40 | `MT_EMBER_GRUNT2` | `FACE_LEFT` | `Grunt2` | `FLAG_HIDE_MT_EMBER_EXTERIOR_ROCKETS` |
| 22, 35 | `CRUSH_GIRL` | `WALK_SEQUENCE_DOWN_RIGHT_UP_LEFT (5, 3)` | `Jocelyn` | `0` |
| 15, 28 | `CAMPER` | `FACE_DOWN` | `Logan` | `0` |
| 14, 42 | `PICNICKER` | `FACE_DOWN_AND_LEFT` | `Beth` | `0` |
| 29, 41 | `ROCK_SMASH_ROCK` | `LOOK_AROUND` | `RockSmash` | `FLAG_TEMP_12` |
| 30, 42 | `ROCK_SMASH_ROCK` | `LOOK_AROUND` | `RockSmash` | `FLAG_TEMP_13` |
| 22, 45 | `PUSHABLE_BOULDER` | `LOOK_AROUND` | `StrengthBoulder` | `0` |
| 17, 46 | `PUSHABLE_BOULDER` | `LOOK_AROUND` | `StrengthBoulder` | `0` |
| 36, 14 | `PUSHABLE_BOULDER` | `LOOK_AROUND` | `StrengthBoulder` | `0` |
| 34, 14 | `ROCK_SMASH_ROCK` | `LOOK_AROUND` | `RockSmash` | `FLAG_TEMP_14` |
| 36, 15 | `ROCK_SMASH_ROCK` | `LOOK_AROUND` | `RockSmash` | `FLAG_TEMP_15` |
| 35, 14 | `PUSHABLE_BOULDER` | `LOOK_AROUND` | `StrengthBoulder` | `0` |
| 35, 17 | `PUSHABLE_BOULDER` | `LOOK_AROUND` | `StrengthBoulder` | `0` |
| 18, 39 | `ROCK_SMASH_ROCK` | `LOOK_AROUND` | `RockSmash` | `FLAG_TEMP_16` |
| 19, 40 | `ROCK_SMASH_ROCK` | `LOOK_AROUND` | `RockSmash` | `FLAG_TEMP_17` |
| 13, 6 | `ITEM_BALL` | `FACE_DOWN` | `ItemUltraBall` | `FLAG_HIDE_MT_EMBER_EXTERIOR_ULTRA_BALL` |
| 38, 10 | `ITEM_BALL` | `FACE_DOWN` | `ItemFireStone` | `FLAG_HIDE_MT_EMBER_EXTERIOR_FIRE_STONE` |
| 48, 20 | `ITEM_BALL` | `FACE_DOWN` | `ItemDireHit` | `FLAG_HIDE_MT_EMBER_EXTERIOR_DIRE_HIT` |
| 37, 43 | `trigger` | `—` | `RocketPasswordScene` | `VAR_MAP_SCENE_MT_EMBER_EXTERIOR = 1` |
| 38, 43 | `trigger` | `—` | `RocketPasswordScene` | `VAR_MAP_SCENE_MT_EMBER_EXTERIOR = 1` |
| 39, 43 | `trigger` | `—` | `RocketPasswordScene` | `VAR_MAP_SCENE_MT_EMBER_EXTERIOR = 1` |

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/MtEmber_Exterior/scripts.inc#L1)**

1. `map_script MAP_SCRIPT_ON_TRANSITION, MtEmber_Exterior_OnTransition`
2. `map_script MAP_SCRIPT_ON_LOAD, MtEmber_Exterior_OnLoad`

**[OnTransition](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/MtEmber_Exterior/scripts.inc#L6)**

1. `setworldmapflag FLAG_WORLD_MAP_MT_EMBER_EXTERIOR`
2. `call_if_eq VAR_MAP_SCENE_MT_EMBER_EXTERIOR, 2, RocketsFaceDown`

**[RocketsFaceDown](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/MtEmber_Exterior/scripts.inc#L11)**

1. Posture · `MT_EMBER_GRUNT1, MOVEMENT_TYPE_FACE_DOWN`
2. Posture · `MT_EMBER_GRUNT2, MOVEMENT_TYPE_FACE_DOWN`

**[OnLoad](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/MtEmber_Exterior/scripts.inc#L16)**

1. `call_if_ge VAR_MAP_SCENE_ONE_ISLAND_POKEMON_CENTER_1F, 4, OpenCave`

**[OpenCave](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/MtEmber_Exterior/scripts.inc#L20)**

1. `setmetatile 42, 39, METATILE_MtEmber_CaveEntrance, 0`

**[Grunt1](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/MtEmber_Exterior/scripts.inc#L24)**

1. `goto_if_defeated TRAINER_TEAM_ROCKET_GRUNT_43, Grunt1Defeated`
2. `goto_if_eq VAR_MAP_SCENE_ONE_ISLAND_POKEMON_CENTER_1F, 4, BattleGrunt1`
3. Texte · `WellTryDiggingHere`<br>Over here.<br>We'll try digging here.<br><br>That treasure the ADMINS've been<br>talking about should be here.

**[Grunt1Defeated](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/MtEmber_Exterior/scripts.inc#L32)**

1. Texte · `Grunt1PostBattle`<br>Why'd you have to win?

**[BattleGrunt1](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/MtEmber_Exterior/scripts.inc#L37)**

1. **MT_EMBER_GRUNT1** · face au joueur
2. Attendre la fin des mouvements
3. `playbgm MUS_ENCOUNTER_ROCKET, 0`
4. Texte · `Grunt1Intro`<br>You've been eavesdropping on us,<br>haven't you?
5. **Combat** · `TRAINER_TEAM_ROCKET_GRUNT_43` · Cubone 37, Marowak 37
6. Défaite · `Grunt1Defeat`<br>Huh, what?
7. Texte · `Grunt1PostBattle`<br>Why'd you have to win?
8. `goto_if_defeated TRAINER_TEAM_ROCKET_GRUNT_44, DefeatedBothGrunts`

**[DefeatedBothGrunts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/MtEmber_Exterior/scripts.inc#L48)**

1. Texte · `WellRegroupDontStepInsideThere`<br>What a setback…<br>We'll have to regroup.<br><br>You! Don't even think about taking<br>a step inside here!<br><br>If you know what's good for you,<br>don't even think about this!
2. Fermer la boîte
3. `fadescreen FADE_TO_BLACK`
4. Retirer · `MT_EMBER_GRUNT1`
5. Retirer · `MT_EMBER_GRUNT2`
6. `fadescreen FADE_FROM_BLACK`

**[Grunt2](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/MtEmber_Exterior/scripts.inc#L58)**

1. Se tourner vers le joueur
2. `goto_if_defeated TRAINER_TEAM_ROCKET_GRUNT_44, DefeatedGrunt2`
3. `goto_if_eq VAR_MAP_SCENE_ONE_ISLAND_POKEMON_CENTER_1F, 4, BattleGrunt2`
4. Texte · `YoureInTheWayGetLost`<br>What the…?<br>You're in the way. Get lost.
5. Fermer la boîte
6. **MT_EMBER_GRUNT2** · orientation initiale
7. Attendre la fin des mouvements

**[DefeatedGrunt2](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/MtEmber_Exterior/scripts.inc#L70)**

1. Texte · `Grunt2PostBattle`<br>Develop amnesia conveniently and<br>forget everything you heard!

**[BattleGrunt2](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/MtEmber_Exterior/scripts.inc#L75)**

1. `playbgm MUS_ENCOUNTER_ROCKET, 0`
2. Texte · `Grunt2Intro`<br>Trying to horn in on our treasure?<br>Don't bet on it!
3. **Combat** · `TRAINER_TEAM_ROCKET_GRUNT_44` · Rattata 35, Raticate 35, Sandshrew 35, Sandslash 35
4. Défaite · `Grunt2Defeat`<br>Wait!<br>But how?
5. Texte · `Grunt2PostBattle`<br>Develop amnesia conveniently and<br>forget everything you heard!
6. `goto_if_defeated TRAINER_TEAM_ROCKET_GRUNT_43, DefeatedBothGrunts`

**[RocketPasswordScene](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/MtEmber_Exterior/scripts.inc#L84)**

1. Texte · `PunchedThroughAtLast`<br>Whew, punched through at last.<br>Let's go treasure hunting!
2. Texte · `WhatsPasswordAgain`<br>Any treasure we find, we haul back<br>to the WAREHOUSE, understood?<br><br>…Oh, and what're the passwords?<br>At the ROCKET WAREHOUSE, I mean.
3. `playse SE_PIN`
4. **MT_EMBER_GRUNT2** · ?
5. Attendre la fin des mouvements
6. `waitbuttonpress`
7. Texte · `FirstPasswordGoldeen`<br>What, you forgot the password?<br>There're actually two.<br><br>The first one's “GOLDEEN need<br>log.”<br><br>And the second one is…
8. **MT_EMBER_GRUNT1** · pivot ↓
9. Attendre la fin des mouvements
10. `playse SE_PIN`
11. **MT_EMBER_GRUNT1** · !
12. Attendre la fin des mouvements
13. **MT_EMBER_GRUNT1** · pause 16 ×3
14. Attendre la fin des mouvements
15. **MT_EMBER_GRUNT2** · pivot ↓
16. Attendre la fin des mouvements
17. Appeler · `RocketsFaceDown`
18. Texte · `SnoopsBeenListeningIn`<br>Hey!<br>This snoop's been listening in!
19. État · `VAR_MAP_SCENE_MT_EMBER_EXTERIOR, 2`

**[Logan](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/MtEmber_Exterior/scripts.inc#L110)**

1. **Combat** · `TRAINER_PKMN_RANGER_LOGAN` · Exeggcute 37, Exeggutor 40
2. Avant combat · `LoganIntro`<br>An active volcano is one that's<br>erupting, or about to.
3. Défaite · `LoganDefeat`<br>Whew… That was hot!<br>Sweat's erupting from me!
4. Texte · `LoganPostBattle`<br>They say there're over 1,500<br>active volcanoes in the world.<br><br>Just thinking about them makes me<br>feel all hot and gooey inside!

**[Beth](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/MtEmber_Exterior/scripts.inc#L115)**

1. **Combat** · `TRAINER_PKMN_RANGER_BETH` · Bellsprout 38, Gloom 38, Gloom 38
2. Avant combat · `BethIntro`<br>Do you know how caves form inside<br>volcanoes?
3. Défaite · `BethDefeat`<br>Atchah!<br>You're shockingly good!
4. Texte · `BethPostBattle`<br>When lava at the surface of magma<br>hardens, and the magma inside flows<br>↳ out, caverns are left behind.

**[Jocelyn](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/MtEmber_Exterior/scripts.inc#L120)**

1. **Combat** · `TRAINER_CRUSH_GIRL_JOCELYN` · Hitmonchan 38, Hitmonchan 38
2. Avant combat · `JocelynIntro`<br>I've been in training so I can mend<br>my broken heart…<br><br>It toughened me up physically at<br>least! Hi-yah!
3. Défaite · `JocelynDefeat`<br>I think I tried to overdo it…
4. Texte · `JocelynPostBattle`<br>The way you battle, it reminds me<br>of the guy who dumped me…

**[ExplosionTutor](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/move_tutors.inc#L79)**

1. Se tourner vers le joueur
2. `goto_if_set FLAG_TUTOR_EXPLOSION, EventScript_ExplosionTaught`
3. `msgbox Text_ExplosionTeach, MSGBOX_YESNO`
4. Texte · `ExplosionTeach`<br>Can you imagine?<br>If this volcano were to erupt?<br><br>The explosion would be the end of<br>us. How terrifying is that?<br><br>While we're terrified, would you<br>like me to teach EXPLOSION?
5. `goto_if_eq VAR_RESULT, NO, EventScript_ExplosionDeclined`
6. Appeler · `EventScript_CanOnlyBeLearnedOnce`
7. `goto_if_eq VAR_RESULT, NO, EventScript_ExplosionDeclined`
8. Texte · `ExplosionWhichMon`<br>You're terribly brave!<br><br>Which POKéMON should I teach<br>EXPLOSION?
9. État · `VAR_0x8005, MOVETUTOR_EXPLOSION`
10. Appeler · `EventScript_ChooseMoveTutorMon`
11. `goto_if_eq VAR_RESULT, FALSE, EventScript_ExplosionDeclined`
12. Activer · `FLAG_TUTOR_EXPLOSION`
13. Rejoindre · `EventScript_ExplosionTaught`

**[ItemUltraBall](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/item_ball_scripts.inc#L601)**

1. `finditem ITEM_ULTRA_BALL`

**[ItemFireStone](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/item_ball_scripts.inc#L605)**

1. `finditem ITEM_FIRE_STONE`

**[ItemDireHit](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/item_ball_scripts.inc#L609)**

1. `finditem ITEM_DIRE_HIT`

**Textes locaux sans appel direct dans les blocs ci-dessus**

- `ExplosionDeclined`<br>Yeah, you're right.<br>It is too terrifying.
- `ExplosionTaught`<br>Using EXPLOSION while on this<br>volcano…<br><br>What a terrifying thrill!
- `ExplosionTeachJP`<br>こ　この　かざんが<br>もし　だいばくはつ　したら<br>↳ お　おれら　ひとたまりも<br>↳ ないなあ　‥ブルブル！<br><br>こ　こわい　ついでに<br>だいばくはつ　でも　おぼえてみる？
- `ExplosionDeclinedJP`<br>や　やっぱ　こわいもんな<br>ブルブル
- `ExplosionWhichMonJP`<br>つ　つよきだね！<br>じゃあ　どの　ポケモンに　する？
- `ExplosionTaughtJP`<br>かざんで　だいばくはつを‥<br>す　すごい　スリル！

## MtEmber_RubyPath_B3F

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/MtEmber_RubyPath_B3F/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/MtEmber_RubyPath_B3F/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 10, 4 | `PUSHABLE_BOULDER` | `LOOK_AROUND` | `StrengthBoulder` | `0` |
| 26, 12 | `PUSHABLE_BOULDER` | `LOOK_AROUND` | `StrengthBoulder` | `0` |
| 28, 8 | `PUSHABLE_BOULDER` | `LOOK_AROUND` | `StrengthBoulder` | `0` |
| 7, 2 | `ROCK_SMASH_ROCK` | `LOOK_AROUND` | `RockSmash` | `FLAG_TEMP_12` |
| 4, 3 | `ROCK_SMASH_ROCK` | `LOOK_AROUND` | `RockSmash` | `FLAG_TEMP_13` |
| 6, 6 | `ROCK_SMASH_ROCK` | `LOOK_AROUND` | `RockSmash` | `FLAG_TEMP_14` |
| 7, 6 | `ROCK_SMASH_ROCK` | `LOOK_AROUND` | `RockSmash` | `FLAG_TEMP_15` |
| 4, 5 | `ROCK_SMASH_ROCK` | `LOOK_AROUND` | `RockSmash` | `FLAG_TEMP_16` |
| 5, 2 | `ROCK_SMASH_ROCK` | `LOOK_AROUND` | `RockSmash` | `FLAG_TEMP_17` |
| 15, 13 | `PUSHABLE_BOULDER` | `LOOK_AROUND` | `StrengthBoulder` | `0` |

**[MtEmber_RubyPath_B5F_EventScript_Ruby](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/MtEmber_RubyPath_B3F/scripts.inc#L5)**

1. Se tourner vers le joueur
2. Activer · `FLAG_GOT_RUBY`
3. Retirer · `RUBY`
4. Don · `FoundARuby, ITEM_RUBY, 1, MUS_OBTAIN_KEY_ITEM`
5. Texte · `FoundARuby`<br>{PLAYER} found a RUBY!

## MtEmber_RubyPath_B5F

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/MtEmber_RubyPath_B5F/map.json) · [Prise du Rubis](#mtember_rubypath_b3f)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 7, 7 | `RUBY` | `FACE_DOWN` | `Ruby` | `FLAG_HIDE_RUBY` |
| 7, 2 | `sign` | `—` | `BrailleMessage` | `—` |

**[BrailleMessage](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/MtEmber_RubyPath_B5F/scripts.inc#L4)**

1. État · `VAR_0x8005, 130`
2. `braillemessage_wait Braille_Text_Everything`
3. Texte · `Braille_Text_Everything`<br>EVERYTHING
4. `braillemessage_wait Braille_Text_HasMeaning1`
5. Texte · `Braille_Text_HasMeaning1`<br>HAS MEANING
6. `braillemessage_wait Braille_Text_Existence`
7. Texte · `Braille_Text_Existence`<br>EXISTENCE
8. `braillemessage_wait Braille_Text_HasMeaning2`
9. Texte · `Braille_Text_HasMeaning2`<br>HAS MEANING
10. `braillemessage_wait Braille_Text_BeingAlive`
11. Texte · `Braille_Text_BeingAlive`<br>BEING ALIVE
12. `braillemessage_wait Braille_Text_HasMeaning3`
13. Texte · `Braille_Text_HasMeaning3`<br>HAS MEANING
14. `braillemessage_wait Braille_Text_HaveDreams`
15. Texte · `Braille_Text_HaveDreams`<br>HAVE DREAMS
16. `braillemessage Braille_Text_UsePower`
17. Texte · `Braille_Text_UsePower`<br>USE POWER.
18. `waitbuttonpress`

## FourIsland

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 16, 13 | `FOUR_ISLAND_DAYCARE_MAN` | `FACE_DOWN` | `DaycareMan` | `0` |
| 12, 9 | `DODUO` | `LOOK_AROUND` | `0x0` | `0` |
| 13, 7 | `NIDORAN_F` | `FACE_RIGHT` | `0x0` | `0` |
| 14, 7 | `NIDORAN_M` | `FACE_LEFT` | `0x0` | `0` |
| 17, 9 | `PSYDUCK` | `LOOK_AROUND` | `0x0` | `0` |
| 26, 19 | `OLD_WOMAN` | `FACE_LEFT` | `OldWoman` | `0` |
| 5, 11 | `ROCK_SMASH_ROCK` | `LOOK_AROUND` | `RockSmash` | `FLAG_TEMP_12` |
| 5, 6 | `ITEM_BALL` | `FACE_DOWN` | `ItemStarPiece` | `FLAG_HIDE_FOUR_ISLAND_STAR_PIECE` |
| 32, 19 | `ITEM_BALL` | `FACE_DOWN` | `ItemStardust` | `FLAG_HIDE_FOUR_ISLAND_STARDUST` |
| 8, 25 | `FOUR_ISLAND_RIVAL` | `FACE_LEFT` | `0x0` | `FLAG_HIDE_FOUR_ISLAND_RIVAL` |
| 36, 13 | `FAT_MAN` | `FACE_DOWN` | `FatMan` | `0` |
| 31, 21 | `LITTLE_GIRL` | `FACE_RIGHT` | `LittleGirl` | `0` |
| 13, 19 | `sign` | `—` | `IslandSign` | `—` |
| 31, 23 | `sign` | `—` | `LoreleisHouseSign` | `—` |

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland/scripts.inc#L1)**

1. `map_script MAP_SCRIPT_ON_TRANSITION, FourIsland_OnTransition`
2. `map_script MAP_SCRIPT_ON_FRAME_TABLE, FourIsland_OnFrame`

**[OnTransition](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland/scripts.inc#L6)**

1. `setworldmapflag FLAG_WORLD_MAP_FOUR_ISLAND`
2. `call_if_eq VAR_MAP_SCENE_FOUR_ISLAND, 0, ShowRival`
3. Appeler · `TrySetDayCareManPos`

**[ShowRival](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland/scripts.inc#L12)**

1. Désactiver · `FLAG_HIDE_FOUR_ISLAND_RIVAL`

**[TrySetDayCareManPos](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland/scripts.inc#L16)**

1. `goto_if_unset FLAG_PENDING_DAYCARE_EGG, EndSetDayCareManPos`
2. Placer · `FOUR_ISLAND_DAYCARE_MAN, 16, 14`
3. Suite directe → `EndSetDayCareManPos`

**[EndSetDayCareManPos](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland/scripts.inc#L19)**

1. Fin du bloc.

**[OnFrame](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland/scripts.inc#L22)**

1. `map_script_2 VAR_MAP_SCENE_FOUR_ISLAND, 0, RivalScene`

**[RivalScene](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland/scripts.inc#L26)**

1. **FOUR_ISLAND_RIVAL** · pivot ↓
2. Attendre la fin des mouvements
3. `playbgm MUS_ENCOUNTER_RIVAL, 0`
4. **FOUR_ISLAND_RIVAL** · !
5. Attendre la fin des mouvements
6. **FOUR_ISLAND_RIVAL** · pause 16 ×3
7. Attendre la fin des mouvements
8. Pause · `25`
9. **FOUR_ISLAND_RIVAL** · → ×2 · ↓ ×2
10. Attendre la fin des mouvements
11. Texte · `RivalAlreadyGotEggBeSmellingYa`<br>{RIVAL}: Hey!<br>{PLAYER}!<br><br>What are you doing here in the<br>SEVII ISLANDS?<br><br>You should quit copying me,<br>you know?<br><br>Anyways, I already got my POKéMON<br>EGG, so I'm done with this island.<br><br>Heh, I bet you don't even know<br>about POKéMON EGGS.<br><br>You'll never fill your NATIONAL<br>POKéDEX that way.<br><br>By the way, I saw someone we both<br>know on this island.<br><br>Why don't you go look around if<br>it makes you curious?<br><br>Me, I don't have the time to<br>waste.<br><br>Be smelling ya!
12. Fermer la boîte
13. **PLAYER** · ← · pivot →
14. **FOUR_ISLAND_RIVAL** · pause 16 · pause 4 · ↓
15. Attendre la fin des mouvements
16. `fadedefaultbgm`
17. `playse SE_EXIT`
18. Pause · `35`
19. Retirer · `FOUR_ISLAND_RIVAL`
20. État · `VAR_MAP_SCENE_FOUR_ISLAND, 1`

**[DaycareMan](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland/scripts.inc#L70)**

1. `goto_if_questlog EventScript_ReleaseEnd`
2. `special QuestLog_CutRecording`
3. Se tourner vers le joueur
4. `special GetDaycareMonNicknames`
5. `specialvar VAR_RESULT, GetDaycareState`
6. `goto_if_eq VAR_RESULT, DAYCARE_EGG_WAITING, DaycareEggWaiting`
7. `goto_if_eq VAR_RESULT, DAYCARE_ONE_MON, CheckOnOneMon`
8. `goto_if_eq VAR_RESULT, DAYCARE_TWO_MONS, CheckOnTwoMons`
9. Texte · `DayCare_Text_ImDaycareManSpeakToMyWife`<br>I'm the DAY-CARE MAN.<br><br>I help take care of the precious<br>POKéMON of TRAINERS.<br><br>If you'd like me to raise your<br>POKéMON, have a word with my wife.

**[DaycareEggWaiting](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland/scripts.inc#L84)**

1. `msgbox DayCare_Text_DoYouWantEgg, MSGBOX_YESNO`
2. Texte · `DayCare_Text_DoYouWantEgg`<br>Ah, it's you!<br><br>We were raising your POKéMON, and<br>my goodness, were we surprised!<br><br>Your POKéMON had an EGG!<br><br>We don't know how it got there,<br>but your POKéMON had it.<br><br>You do want it, yes?
3. `goto_if_eq VAR_RESULT, YES, DaycareAcceptEgg`
4. `msgbox DayCare_Text_IWillKeepDoYouWantIt, MSGBOX_YESNO`
5. Texte · `DayCare_Text_IWillKeepDoYouWantIt`<br>I really will keep it.<br>You do want this, yes?
6. `goto_if_eq VAR_RESULT, YES, DaycareAcceptEgg`
7. Texte · `DayCare_Text_IllKeepIt`<br>Well then, I'll keep it.<br>Thanks!
8. Désactiver · `FLAG_PENDING_DAYCARE_EGG`
9. `special RejectEggFromDayCare`

**[DaycareAcceptEgg](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland/scripts.inc#L95)**

1. `specialvar VAR_RESULT, CalculatePlayerPartyCount`
2. `goto_if_ne VAR_RESULT, PARTY_SIZE, DaycareReceivedEgg`
3. Texte · `DayCare_Text_YouHaveNoRoomForIt`<br>You have no room for it…<br>Come back when you've made room.

**[DaycareReceivedEgg](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland/scripts.inc#L102)**

1. Texte · `DayCare_Text_ReceivedEgg`<br>{PLAYER} received the EGG from<br>the DAY-CARE MAN.
2. Appeler · `EventScript_RestorePrevTextColor`
3. `playfanfare MUS_LEVEL_UP`
4. `waitbuttonpress`
5. Texte · `DayCare_Text_TakeGoodCareOfIt`<br>Take good care of it.
6. `special GiveEggFromDaycare`
7. Désactiver · `FLAG_PENDING_DAYCARE_EGG`

**[CheckOnOneMon](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland/scripts.inc#L115)**

1. `special GetDaycareMonNicknames`
2. Texte · `DayCare_Text_YourMonIsDoingFine`<br>Ah, it's you! Good to see you.<br>Your {STR_VAR_1}'s doing fine.

**[CheckOnTwoMons](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland/scripts.inc#L121)**

1. `special GetDaycareMonNicknames`
2. Texte · `DayCare_Text_YourMonsAreDoingFine`<br>Ah, it's you! Your {STR_VAR_1} and<br>{STR_VAR_2} are doing fine.
3. `special SetDaycareCompatibilityString`
4. `special ShowFieldMessageStringVar4`
5. `waitbuttonpress`

**[OldWoman](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland/scripts.inc#L131)**

1. Se tourner vers le joueur
2. `goto_if_set FLAG_SYS_CAN_LINK_WITH_RS, OldWomanLoreleiLeft`
3. Texte · `LoreleiHasReturned`<br>LORELEI has returned.<br><br>Did she find the city life too<br>stressful, I wonder?

**[OldWomanLoreleiLeft](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland/scripts.inc#L139)**

1. `famechecker FAMECHECKER_LORELEI, 5`
2. Texte · `LoreleiMetLaprasAsChild`<br>LORELEI has gone back.<br><br>The LAPRAS she has, I imagine it<br>to be the one she met as a child.<br><br>I believe it was in ICEFALL CAVE<br>that she caught it.<br><br>Perhaps that POKéMON has been with<br>her ever since.

**[LittleGirl](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland/scripts.inc#L145)**

1. Se tourner vers le joueur
2. `famechecker FAMECHECKER_LORELEI, 4`
3. Texte · `LoreleiHasLotsOfStuffedDolls`<br>Oh, you found me!<br>Please don't tell LORELEI.<br><br>Did you know that LORELEI has lots<br>and lots of stuffed dolls?<br><br>Every time she comes back to<br>FOUR ISLAND, her collection grows!

**[FatMan](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland/scripts.inc#L153)**

1. Texte · `MadeSlushieUsingIcefallCaveIce`<br>Ooh, chilly!<br><br>I made a slushie using ice I<br>shaved inside ICEFALL CAVE.<br><br>It's chilly and tasty!

**[IslandSign](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland/scripts.inc#L157)**

1. Texte · `IslandSign`<br>FOUR ISLAND<br>The Warm, Blue, Floe Island

**[LoreleisHouseSign](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland/scripts.inc#L161)**

1. Texte · `LoreleisHouse`<br>LORELEI'S HOUSE

**[ItemStarPiece](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/item_ball_scripts.inc#L521)**

1. `finditem ITEM_STAR_PIECE`

**[ItemStardust](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/item_ball_scripts.inc#L525)**

1. `finditem ITEM_STARDUST`

## FourIsland_IcefallCave_1F

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_IcefallCave_1F/map.json)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 11, 7 | `ITEM_BALL` | `FACE_DOWN` | `ItemUltraBall` | `FLAG_HIDE_FOUR_ISLAND_ICEFALL_CAVE_1F_ULTRA_BALL` |
| 12, 16 | `ITEM_BALL` | `FACE_DOWN` | `ItemHM07` | `FLAG_HIDE_FOUR_ISLAND_ICEFALL_CAVE_1F_HM07` |

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_IcefallCave_1F/scripts.inc#L1)**

1. `map_script MAP_SCRIPT_ON_RESUME, FourIsland_IcefallCave_1F_OnResume`
2. `map_script MAP_SCRIPT_ON_LOAD, FourIsland_IcefallCave_1F_OnLoad`
3. `map_script MAP_SCRIPT_ON_FRAME_TABLE, FourIsland_IcefallCave_1F_OnFrame`

**[OnResume](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_IcefallCave_1F/scripts.inc#L7)**

1. `setstepcallback STEP_CB_ICE`

**[OnLoad](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_IcefallCave_1F/scripts.inc#L11)**

1. `special SetIcefallCaveCrackedIceMetatiles`

**[OnFrame](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_IcefallCave_1F/scripts.inc#L15)**

1. `map_script_2 VAR_TEMP_1, 1, FallDownHole`

**[FallDownHole](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_IcefallCave_1F/scripts.inc#L19)**

1. Pause · `20`
2. **PLAYER** · masquer
3. Attendre la fin des mouvements
4. `playse SE_FALL`
5. Pause · `60`
6. `warphole MAP_FOUR_ISLAND_ICEFALL_CAVE_B1F`

**[ItemUltraBall](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/item_ball_scripts.inc#L613)**

1. `finditem ITEM_ULTRA_BALL`

**[ItemHM07](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/item_ball_scripts.inc#L617)**

1. `finditem ITEM_HM07`

## FourIsland_IcefallCave_Back

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_IcefallCave_Back/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_IcefallCave_Back/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 11, 14 | `ICEFALL_ROCKET1` | `FACE_DOWN` | `0x0` | `FLAG_HIDE_ICEFALL_CAVE_ROCKETS` |
| 13, 14 | `ICEFALL_ROCKET2` | `FACE_DOWN` | `0x0` | `FLAG_HIDE_ICEFALL_CAVE_ROCKETS` |
| 12, 16 | `ICEFALL_LORELEI` | `FACE_UP` | `Lorelei` | `FLAG_HIDE_ICEFALL_CAVE_LORELEI` |
| 10, 15 | `ICEFALL_ROCKET3` | `FACE_DOWN` | `0x0` | `FLAG_HIDE_ICEFALL_CAVE_ROCKETS` |
| 11, 18 | `trigger` | `—` | `LoreleiRocketsScene` | `VAR_MAP_SCENE_ICEFALL_CAVE_BACK = 0` |
| 12, 18 | `trigger` | `—` | `LoreleiRocketsScene` | `VAR_MAP_SCENE_ICEFALL_CAVE_BACK = 0` |
| 13, 18 | `trigger` | `—` | `LoreleiRocketsScene` | `VAR_MAP_SCENE_ICEFALL_CAVE_BACK = 0` |

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_IcefallCave_Back/scripts.inc#L1)**

1. `map_script MAP_SCRIPT_ON_TRANSITION, FourIsland_IcefallCave_Back_OnTransition`

**[OnTransition](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_IcefallCave_Back/scripts.inc#L5)**

1. `call_if_eq VAR_MAP_SCENE_ICEFALL_CAVE_BACK, 1, HideLorelei`

**[HideLorelei](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_IcefallCave_Back/scripts.inc#L9)**

1. Activer · `FLAG_HIDE_ICEFALL_CAVE_LORELEI`

**[LoreleiRocketsScene](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_IcefallCave_Back/scripts.inc#L13)**

1. Texte · `LoreleiKeepHandsOffMons`<br>LORELEI: Keep your filthy hands<br>off the POKéMON in the cave!<br><br>Do as I say, or you'll have me to<br>answer to!
2. **ICEFALL_ROCKET1** · sur place ↓
3. Attendre la fin des mouvements
4. Texte · `ShutItLadyLeaveUsBe`<br>Aww, shut it, lady, and leave<br>us be.<br><br>Don't let your glasses get all<br>steamed up!
5. Fermer la boîte
6. `playse SE_PIN`
7. **ICEFALL_LORELEI** · !
8. Attendre la fin des mouvements
9. **ICEFALL_LORELEI** · pivot ↓
10. Attendre la fin des mouvements
11. **ICEFALL_LORELEI** · pause 16 ×3
12. Attendre la fin des mouvements
13. Texte · `LoreleiPlayerHelpMeKickPoachersOut`<br>LORELEI: {PLAYER}?!<br>What are you doing here?<br><br>No, we can catch up later.<br>Right now, I need your help.<br><br>Help me kick these poachers out<br>before they do anything else.<br><br>They've been catching POKéMON<br>here, then selling them off!<br><br>Are you ready?<br>You take that one, please!
14. Fermer la boîte
15. **ICEFALL_LORELEI** · pivot →
16. Attendre la fin des mouvements
17. Pause · `18`
18. **ICEFALL_LORELEI** · pivot ↓
19. Attendre la fin des mouvements
20. Pause · `35`
21. **ICEFALL_ROCKET3** · pause 16 · pause 8 · pivot →
22. **ICEFALL_LORELEI** · ← · ↑
23. **PLAYER** · ↑ ×2 · → · ↑
24. Attendre la fin des mouvements
25. **ICEFALL_ROCKET2** · sur place ↓
26. Attendre la fin des mouvements
27. `playbgm MUS_ENCOUNTER_ROCKET, 0`
28. Texte · `GruntIntro`<br>W-what?!<br><br>Who says we can't do what we want<br>with the POKéMON we catch?
29. État · `VAR_LAST_TALKED, ICEFALL_ROCKET3`
30. **Combat** · `TRAINER_TEAM_ROCKET_GRUNT_45` · Zubat 38, Zubat 38, Golbat 38
31. Défaite · `GruntDefeat`<br>We didn't plan on this!
32. **ICEFALL_LORELEI** · sur place ↑
33. Attendre la fin des mouvements
34. Texte · `LoreleiWhereHaveYouTakenMons`<br>LORELEI: Humph.<br>So despicably weak.<br><br>You!<br>Tell me!<br><br>Where have you taken the captured<br>POKéMON?<br><br>I'm smashing your ring once and<br>for all!
35. Texte · `NotTellingYouThat`<br>N-no way!<br>I'm not telling you that!
36. Texte · `LoreleiWellDeepFreezeYou`<br>LORELEI: If you won't confess,<br>we'll deep-freeze you.<br><br>My LAPRAS is furious for what<br>you've done to its friends.<br><br>Go, LAPRAS!<br>ICE BEAM…
37. `playmoncry SPECIES_LAPRAS, CRY_MODE_ENCOUNTER`
38. `waitbuttonpress`
39. **ICEFALL_ROCKET1** · sur place rapide ↓
40. Attendre la fin des mouvements
41. Texte · `OkayRocketWareHouseFiveIsland`<br>Wawaah! Okay!<br>I'll talk!<br><br>The POKéMON are in the ROCKET<br>WAREHOUSE on FIVE ISLAND.<br><br>There! I said it!<br>We'll be going now!<br><br>…But I doubt you'll ever make it<br>into the ROCKET WAREHOUSE!<br><br>Heheheheh!
42. Fermer la boîte
43. **ICEFALL_LORELEI** · pause 8 · pivot → · pause 16 ×2 · pivot ↓
44. **PLAYER** · pause 16 · pivot ← · pause 16 ×2 · pivot ↓
45. **ICEFALL_ROCKET1** · → · ↓ · rapide ↓ ×7
46. **ICEFALL_ROCKET2** · pause 16 · ← · ↓ · rapide ↓ ×7
47. **ICEFALL_ROCKET3** · pause 16 · ↓ · pause 16 · ↓ · rapide → ×2 · rapide ↓ ×5
48. Attendre la fin des mouvements
49. Retirer · `ICEFALL_ROCKET1`
50. Retirer · `ICEFALL_ROCKET2`
51. Retirer · `ICEFALL_ROCKET3`
52. Pause · `50`
53. **ICEFALL_LORELEI** · →
54. Attendre la fin des mouvements
55. **PLAYER** · pivot ←
56. Attendre la fin des mouvements
57. Texte · `ThankYouThisIsAwful`<br>{PLAYER}, thank you.<br>But this is awful…<br><br>I was born and raised here on<br>these islands.<br><br>I had no idea that those horrible<br>criminals were loose here…
58. Activer · `FLAG_HIDE_RUIN_VALLEY_SCIENTIST`
59. Désactiver · `FLAG_HIDE_LORELEI_IN_HER_HOUSE`
60. État · `VAR_MAP_SCENE_ICEFALL_CAVE_BACK, 1`

**[Lorelei](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_IcefallCave_Back/scripts.inc#L189)**

1. Texte · `ThankYouThisIsAwful`<br>{PLAYER}, thank you.<br>But this is awful…<br><br>I was born and raised here on<br>these islands.<br><br>I had no idea that those horrible<br>criminals were loose here…

## FourIsland_LoreleisHouse

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_LoreleisHouse/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_LoreleisHouse/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 7, 4 | `LORELEI` | `FACE_LEFT` | `Lorelei` | `FLAG_HIDE_LORELEI_IN_HER_HOUSE` |
| 0, 2 | `WIGGLYTUFF` | `FACE_DOWN` | `Doll` | `0` |
| 10, 3 | `SEEL` | `FACE_DOWN` | `Doll` | `0` |
| 9, 3 | `PIKACHU` | `FACE_DOWN` | `Doll` | `0` |
| 7, 2 | `SLOWPOKE` | `FACE_DOWN` | `Doll` | `0` |
| 6, 2 | `SLOWBRO` | `FACE_DOWN` | `Doll` | `0` |
| 6, 4 | `PSYDUCK` | `FACE_DOWN` | `Doll` | `0` |
| 9, 4 | `MEOWTH` | `FACE_DOWN` | `Doll` | `FLAG_HIDE_LORELEI_HOUSE_MEOWTH_DOLL` |
| 10, 4 | `CHANSEY` | `FACE_DOWN` | `Doll` | `FLAG_HIDE_LORELEI_HOUSE_CHANSEY_DOLL` |
| 0, 3 | `JIGGLYPUFF` | `FACE_DOWN` | `Doll` | `FLAG_HIDE_LORELEI_HOUSE_JIGGLYPUFF_DOLL` |
| 0, 5 | `NIDORAN_F` | `FACE_DOWN` | `Doll` | `FLAG_HIDE_LORELEIS_HOUSE_NIDORAN_F_DOLL` |
| 1, 5 | `NIDORAN_M` | `FACE_DOWN` | `Doll` | `FLAG_HIDE_LORELEIS_HOUSE_NIDORAN_M_DOLL` |
| 9, 0 | `PIDGEOT` | `FACE_DOWN` | `Doll` | `FLAG_HIDE_LORELEIS_HOUSE_PIDGEOT_DOLL` |
| 10, 0 | `FEAROW` | `FACE_DOWN` | `Doll` | `FLAG_HIDE_LORELEIS_HOUSE_FEAROW_DOLL` |
| 9, 6 | `LAPRAS_DOLL` | `FACE_DOWN` | `Doll` | `FLAG_HIDE_LORELEIS_HOUSE_LAPRAS_DOLL` |

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_LoreleisHouse/scripts.inc#L1)**

1. `map_script MAP_SCRIPT_ON_TRANSITION, FourIsland_LoreleisHouse_OnTransition`

**[OnTransition](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_LoreleisHouse/scripts.inc#L5)**

1. `special UpdateLoreleiDollCollection`

**[Lorelei](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_LoreleisHouse/scripts.inc#L9)**

1. Se tourner vers le joueur
2. `goto_if_set FLAG_TALKED_TO_LORELEI_AFTER_WAREHOUSE, Lorelei3`
3. `goto_if_set FLAG_DEFEATED_ROCKETS_IN_WAREHOUSE, Lorelei2`
4. Texte · `IfAnythingWereToHappenToIsland`<br>LORELEI: There's something weighing<br>heavily on my mind.<br><br>If anything were to happen on<br>the island where I was born…<br><br>I wouldn't know about it if I were<br>in the POKéMON LEAGUE.<br><br>I wonder if that would make me<br>irresponsible to my home…

**[Lorelei2](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_LoreleisHouse/scripts.inc#L18)**

1. Activer · `FLAG_TALKED_TO_LORELEI_AFTER_WAREHOUSE`
2. Texte · `IllReturnToLeagueInShortWhile`<br>LORELEI: So, you managed to solve<br>all the problems here?<br><br>That's wonderful.<br><br>That means there isn't any reason<br>for me to be here all the time.<br><br>Thank you…<br><br>I'll return to the POKéMON LEAGUE<br>in a short while.

**[Lorelei3](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_LoreleisHouse/scripts.inc#L24)**

1. Texte · `WillDoWhatICanHereAndNow`<br>I don't know what will happen in<br>the future, but…<br><br>I will do what I can here and now.<br>That's all I can do.

**[Doll](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_LoreleisHouse/scripts.inc#L29)**

1. Texte · `StuffedMonDollsGalore`<br>Stuffed POKéMON dolls galore!

## SixIsland_PokemonCenter_1F

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_PokemonCenter_1F/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_PokemonCenter_1F/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 7, 2 | `SIX_ISLAND_NURSE` | `FACE_DOWN` | `Nurse` | `0` |
| 5, 5 | `SIX_ISLAND_RIVAL` | `FACE_LEFT` | `0x0` | `FLAG_HIDE_SIX_ISLAND_POKECENTER_RIVAL` |
| 13, 3 | `HIKER` | `FACE_UP` | `Hiker` | `0` |
| 12, 5 | `OLD_MAN_2` | `FACE_DOWN` | `OldMan` | `0` |

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_PokemonCenter_1F/scripts.inc#L1)**

1. `map_script MAP_SCRIPT_ON_TRANSITION, SixIsland_PokemonCenter_1F_OnTransition`
2. `map_script MAP_SCRIPT_ON_RESUME, CableClub_OnResume`
3. `map_script MAP_SCRIPT_ON_FRAME_TABLE, SixIsland_PokemonCenter_1F_OnFrame`

**[OnTransition](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_PokemonCenter_1F/scripts.inc#L7)**

1. `setrespawn HEAL_LOCATION_SIX_ISLAND`
2. `call_if_eq VAR_MAP_SCENE_SIX_ISLAND_POKEMON_CENTER_1F, 0, ShowRival`

**[ShowRival](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_PokemonCenter_1F/scripts.inc#L12)**

1. Désactiver · `FLAG_HIDE_SIX_ISLAND_POKECENTER_RIVAL`

**[OnFrame](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_PokemonCenter_1F/scripts.inc#L16)**

1. `map_script_2 VAR_MAP_SCENE_SIX_ISLAND_POKEMON_CENTER_1F, 0, RivalScene`

**[RivalScene](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_PokemonCenter_1F/scripts.inc#L20)**

1. **SIX_ISLAND_RIVAL** · pivot ↓
2. Attendre la fin des mouvements
3. `playbgm MUS_ENCOUNTER_RIVAL, 0`
4. **SIX_ISLAND_RIVAL** · !
5. Attendre la fin des mouvements
6. **SIX_ISLAND_RIVAL** · pause 16 ×3
7. Attendre la fin des mouvements
8. Pause · `25`
9. **SIX_ISLAND_RIVAL** · → ×2 · ↓ ×2
10. Attendre la fin des mouvements
11. Texte · `RivalImpossibleToGetAllMonsAroundHere`<br>{RIVAL}: Hey, {PLAYER}!<br>How's your POKéDEX filling up?<br><br>It looks like it's impossible to get<br>all the POKéMON by hanging around<br>↳ just these parts.<br><br>Maybe there are POKéMON we don't<br>know about somewhere far away…<br><br>… … …  … … …  … … …<br><br>Well, if I can't do it, there's no<br>way for you to get it done.<br><br>I'm not going to get all desperate<br>over this.<br><br>I'll keep collecting POKéMON at my<br>own pace while I train them.<br><br>That's what I'll do.<br>So there's no point staying here.<br>↳ I may as well leave for home.<br><br>That's that, then!<br>Smell ya later!
12. Fermer la boîte
13. **PLAYER** · ← · pivot →
14. **SIX_ISLAND_RIVAL** · pause 16 · pause 4 · ↓
15. Attendre la fin des mouvements
16. `fadedefaultbgm`
17. `playse SE_EXIT`
18. Pause · `35`
19. Retirer · `SIX_ISLAND_RIVAL`
20. État · `VAR_MAP_SCENE_SIX_ISLAND_POKEMON_CENTER_1F, 1`
21. État · `VAR_MAP_SCENE_FOUR_ISLAND, 1`

**[Nurse](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_PokemonCenter_1F/scripts.inc#L65)**

1. Se tourner vers le joueur
2. Appeler · `EventScript_PkmnCenterNurse`

**[Hiker](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_PokemonCenter_1F/scripts.inc#L72)**

1. Texte · `SomethingHiddenOnThisIsland`<br>For ten years, I've searched for<br>RUINS.<br><br>No, make that twenty years.<br><br>I get this feeling that there's<br>something hidden on this island.

**[OldMan](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_PokemonCenter_1F/scripts.inc#L76)**

1. Texte · `SomeMonsEvolveByTradingWithHeldItem`<br>You know of POKéMON that evolve<br>only upon trading, yes?<br><br>But did you know that there are<br>still others?<br><br>Some POKéMON evolve only when<br>traded while holding specific items.

## SixIsland_RuinValley

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_RuinValley/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_RuinValley/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 24, 25 | `RUIN_VALLEY_SCIENTIST` | `FACE_UP` | `Scientist` | `FLAG_HIDE_RUIN_VALLEY_SCIENTIST` |
| 32, 11 | `HIKER` | `FACE_DOWN_AND_LEFT` | `Stanly` | `0` |
| 33, 16 | `HIKER` | `FACE_LEFT_AND_RIGHT` | `Foster` | `0` |
| 31, 24 | `HIKER` | `FACE_LEFT` | `Larry` | `0` |
| 14, 10 | `HIKER` | `FACE_DOWN` | `Daryl` | `0` |
| 21, 29 | `POKE_MANIAC` | `WANDER_AROUND (2, 3)` | `Hector` | `0` |
| 17, 10 | `PUSHABLE_BOULDER` | `LOOK_AROUND` | `StrengthBoulder` | `0` |
| 17, 12 | `PUSHABLE_BOULDER` | `LOOK_AROUND` | `StrengthBoulder` | `0` |
| 18, 11 | `PUSHABLE_BOULDER` | `LOOK_AROUND` | `StrengthBoulder` | `0` |
| 6, 33 | `PUSHABLE_BOULDER` | `LOOK_AROUND` | `StrengthBoulder` | `0` |
| 6, 34 | `PUSHABLE_BOULDER` | `LOOK_AROUND` | `StrengthBoulder` | `0` |
| 41, 32 | `PUSHABLE_BOULDER` | `LOOK_AROUND` | `StrengthBoulder` | `0` |
| 41, 33 | `PUSHABLE_BOULDER` | `LOOK_AROUND` | `StrengthBoulder` | `0` |
| 42, 33 | `PUSHABLE_BOULDER` | `LOOK_AROUND` | `StrengthBoulder` | `0` |
| 5, 33 | `ITEM_BALL` | `FACE_DOWN` | `ItemHPUp` | `FLAG_HIDE_SIX_ISLAND_RUIN_VALLEY_HP_UP` |
| 19, 11 | `ITEM_BALL` | `FACE_DOWN` | `ItemFullRestore` | `FLAG_HIDE_SIX_ISLAND_RUIN_VALLEY_FULL_RESTORE` |
| 43, 32 | `ITEM_BALL` | `FACE_DOWN` | `ItemSunStone` | `FLAG_HIDE_SIX_ISLAND_RUIN_VALLEY_SUN_STONE` |
| 24, 24 | `sign` | `—` | `DottedHoleDoor` | `—` |

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_RuinValley/scripts.inc#L1)**

1. `map_script MAP_SCRIPT_ON_LOAD, SixIsland_RuinValley_OnLoad`

**[OnLoad](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_RuinValley/scripts.inc#L5)**

1. `call_if_set FLAG_USED_CUT_ON_RUIN_VALLEY_BRAILLE, OpenDottedHoleDoor`

**[OpenDottedHoleDoor](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_RuinValley/scripts.inc#L9)**

1. `setmetatile 24, 24, METATILE_SeviiIslands67_DottedHoleDoor_Open, 0`

**[Scientist](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_RuinValley/scripts.inc#L13)**

1. Texte · `CantFigureOutHowToGetInside`<br>I can't figure out how I'm supposed<br>to get inside.
2. **RUIN_VALLEY_SCIENTIST** · face au joueur
3. Attendre la fin des mouvements
4. Texte · `IFoundThisPlace`<br>Let me tell you, I found this<br>place.<br><br>Don't look so envious, will you?
5. **RUIN_VALLEY_SCIENTIST** · orientation initiale
6. Attendre la fin des mouvements

**[DottedHoleDoor](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_RuinValley/scripts.inc#L24)**

1. `goto_if_set FLAG_USED_CUT_ON_RUIN_VALLEY_BRAILLE, DottedHoleDoorOpen`
2. `msgbox CheckDoorMoreThoroughly, MSGBOX_YESNO`
3. Texte · `CheckDoorMoreThoroughly`<br>The door doesn't budge at all.<br>Check it more thoroughly?
4. `goto_if_eq VAR_RESULT, NO, IgnoreDottedHoleDoor`
5. Texte · `SeveralDotsOnTheDoor`<br>On closer inspection, there are<br>several dots on the door…
6. `braillemessage Braille_Text_Cut`
7. Texte · `Braille_Text_Cut`<br>CUT
8. `waitbuttonpress`

**[DottedHoleDoorOpen](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_RuinValley/scripts.inc#L35)**

1. Texte · `DoorIsOpen`<br>The door is open.

**[IgnoreDottedHoleDoor](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_RuinValley/scripts.inc#L40)**

1. Texte · `LeftDoorAlone`<br>{PLAYER} left the door alone.

**[Stanly](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2509)**

1. **Combat** · `TRAINER_RUIN_MANIAC_STANLY` · Graveler 48, Onix 48, Graveler 48
2. Avant combat · `StanlyIntro`<br>There appear to be many secrets<br>still unsolved in this world.
3. Défaite · `StanlyDefeat`<br>Hmm…
4. `specialvar VAR_RESULT, ShouldTryRematchBattle`
5. `goto_if_eq VAR_RESULT, TRUE, StanlyRematch`
6. Texte · `StanlyPostBattle`<br>I suggest to you that you, too,<br>give a thought to the secrets and<br>↳ mysteries of our world once a day.

**[StanlyRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2516)**

1. **Combat** · `TRAINER_RUIN_MANIAC_STANLY` · Graveler 48, Onix 48, Graveler 48
2. Avant combat · `StanlyRematchIntro`<br>There appear to be many secrets<br>still unsolved in this world.
3. Défaite · `StanlyDefeat`<br>Hmm…
4. Texte · `StanlyPostBattle`<br>I suggest to you that you, too,<br>give a thought to the secrets and<br>↳ mysteries of our world once a day.

**[Foster](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2521)**

1. **Combat** · `TRAINER_RUIN_MANIAC_FOSTER` · Golem 50
2. Avant combat · `FosterIntro`<br>I'm curious, what compelled you to<br>come here?
3. Défaite · `FosterDefeat`<br>It's been so long since I battled,<br>my instincts are off.
4. `specialvar VAR_RESULT, ShouldTryRematchBattle`
5. `goto_if_eq VAR_RESULT, TRUE, FosterRematch`
6. Texte · `FosterPostBattle`<br>There are several ruins on the<br>SEVII ISLANDS.<br><br>The majority of them date back<br>a long way.

**[FosterRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2528)**

1. **Combat** · `TRAINER_RUIN_MANIAC_FOSTER` · Golem 50
2. Avant combat · `FosterRematchIntro`<br>Hi, didn't we meet before?<br>What compelled you to come back?
3. Défaite · `FosterDefeat`<br>It's been so long since I battled,<br>my instincts are off.
4. Texte · `FosterPostBattle`<br>There are several ruins on the<br>SEVII ISLANDS.<br><br>The majority of them date back<br>a long way.

**[Larry](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2533)**

1. **Combat** · `TRAINER_RUIN_MANIAC_LARRY` · Machoke 49, Machoke 49
2. Avant combat · `LarryIntro`<br>It's been said that there are<br>mysterious stones on this island.<br><br>I suspect it has something to do<br>with the ruins here.
3. Défaite · `LarryDefeat`<br>Oh, interesting.
4. `specialvar VAR_RESULT, ShouldTryRematchBattle`
5. `goto_if_eq VAR_RESULT, TRUE, LarryRematch`
6. Texte · `LarryPostBattle`<br>Those ruins over there…<br><br>I haven't had any luck in finding<br>how I can get inside.

**[LarryRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2540)**

1. **Combat** · `TRAINER_RUIN_MANIAC_LARRY` · Machoke 49, Machoke 49
2. Avant combat · `LarryRematchIntro`<br>It's been said that there are<br>mysterious stones on this island.<br><br>Have you discovered anything since<br>we last met?
3. Défaite · `LarryDefeat`<br>Oh, interesting.
4. Texte · `LarryPostBattle`<br>Those ruins over there…<br><br>I haven't had any luck in finding<br>how I can get inside.

**[Daryl](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2545)**

1. **Combat** · `TRAINER_HIKER_DARYL` · Sudowoodo 50
2. Avant combat · `DarylIntro`<br>A battle with you, so high up!
3. Défaite · `DarylDefeat`<br>Oh, the heartbreak of losing so<br>easily to you!
4. `specialvar VAR_RESULT, ShouldTryRematchBattle`
5. `goto_if_eq VAR_RESULT, TRUE, DarylRematch`
6. Texte · `DarylPostBattle`<br>Experience the joy of climbing!

**[DarylRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2552)**

1. **Combat** · `TRAINER_HIKER_DARYL` · Sudowoodo 50
2. Avant combat · `DarylRematchIntro`<br>A rematch with you, so high up!
3. Défaite · `DarylDefeat`<br>Oh, the heartbreak of losing so<br>easily to you!
4. Texte · `DarylPostBattle`<br>Experience the joy of climbing!

**[Hector](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2557)**

1. **Combat** · `TRAINER_POKEMANIAC_HECTOR` · Rhyhorn 49, Kangaskhan 49
2. Avant combat · `HectorIntro`<br>I'm pretty familiar with the land<br>around these parts.
3. Défaite · `HectorDefeat`<br>You don't need to be so pushy.<br>I'll be happy to tell you.
4. `specialvar VAR_RESULT, ShouldTryRematchBattle`
5. `goto_if_eq VAR_RESULT, TRUE, HectorRematch`
6. Texte · `HectorPostBattle`<br>The door to the ruins…<br>It has these strange patterns<br>↳ engraved on the outside.<br><br>I don't know what they mean,<br>though.

**[HectorRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2564)**

1. **Combat** · `TRAINER_POKEMANIAC_HECTOR` · Rhyhorn 49, Kangaskhan 49
2. Avant combat · `HectorRematchIntro`<br>I'm pretty familiar with the land<br>around these parts.
3. Défaite · `HectorDefeat`<br>You don't need to be so pushy.<br>I'll be happy to tell you.
4. Texte · `HectorPostBattle`<br>The door to the ruins…<br>It has these strange patterns<br>↳ engraved on the outside.<br><br>I don't know what they mean,<br>though.

**[ItemFullRestore](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/item_ball_scripts.inc#L565)**

1. `finditem ITEM_FULL_RESTORE`

**[ItemHPUp](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/item_ball_scripts.inc#L569)**

1. `finditem ITEM_HP_UP`

**[ItemSunStone](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/item_ball_scripts.inc#L573)**

1. `finditem ITEM_SUN_STONE`

## SixIsland_DottedHole_1F

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_DottedHole_1F/map.json)

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_DottedHole_1F/scripts.inc#L1)**

1. `map_script MAP_SCRIPT_ON_TRANSITION, SixIsland_DottedHole_1F_OnTransition`

**[OnTransition](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_DottedHole_1F/scripts.inc#L5)**

1. `setworldmapflag FLAG_WORLD_MAP_SIX_ISLAND_DOTTED_HOLE_1F`

**[SixIsland_DottedHole_B1F_EventScript_BrailleUp](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_DottedHole_1F/scripts.inc#L9)**

1. `braillemessage Braille_Text_Up`
2. Texte · `Braille_Text_Up`<br>UP
3. `waitbuttonpress`

**[SixIsland_DottedHole_B4F_EventScript_BrailleDown](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_DottedHole_1F/scripts.inc#L16)**

1. `braillemessage Braille_Text_Down`
2. Texte · `Braille_Text_Down`<br>DOWN
3. `waitbuttonpress`

**[SixIsland_DottedHole_B3F_EventScript_BrailleRight](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_DottedHole_1F/scripts.inc#L23)**

1. `braillemessage Braille_Text_Right`
2. Texte · `Braille_Text_Right`<br>RIGHT
3. `waitbuttonpress`

**[SixIsland_DottedHole_B2F_EventScript_BrailleLeft](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_DottedHole_1F/scripts.inc#L30)**

1. `braillemessage Braille_Text_Left`
2. Texte · `Braille_Text_Left`<br>LEFT
3. `waitbuttonpress`

## SixIsland_DottedHole_B1F

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_DottedHole_B1F/map.json) · [Inscriptions](#sixisland_dottedhole_1f)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 6, 5 | `sign` | `—` | `BrailleUp` | `—` |

## SixIsland_DottedHole_B2F

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_DottedHole_B2F/map.json) · [Inscriptions](#sixisland_dottedhole_1f)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 6, 5 | `sign` | `—` | `BrailleLeft` | `—` |

## SixIsland_DottedHole_B3F

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_DottedHole_B3F/map.json) · [Inscriptions](#sixisland_dottedhole_1f)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 6, 5 | `sign` | `—` | `BrailleRight` | `—` |

## SixIsland_DottedHole_B4F

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_DottedHole_B4F/map.json) · [Inscriptions](#sixisland_dottedhole_1f)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 6, 5 | `sign` | `—` | `BrailleDown` | `—` |

## SixIsland_DottedHole_SapphireRoom

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_DottedHole_SapphireRoom/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_DottedHole_SapphireRoom/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 7, 7 | `SAPPHIRE` | `FACE_DOWN` | `Sapphire` | `FLAG_HIDE_SAPPHIRE` |
| 5, 9 | `DOTTED_HOLE_THIEF` | `FACE_DOWN` | `0x0` | `FLAG_HIDE_DOTTED_HOLE_SCIENTIST` |
| 7, 2 | `sign` | `—` | `BrailleMessage` | `—` |

**[Sapphire](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_DottedHole_SapphireRoom/scripts.inc#L4)**

1. Se tourner vers le joueur
2. `playfanfare MUS_OBTAIN_KEY_ITEM`
3. Texte · `FoundSapphire`<br>{PLAYER} found a SAPPHIRE!
4. Fermer la boîte
5. Placer · `DOTTED_HOLE_THIEF, 5, 0`
6. Faire apparaître · `DOTTED_HOLE_THIEF`
7. `playse SE_FALL`
8. **DOTTED_HOLE_THIEF** · regard ↓ · disable_anim · slide_↓ ×9 · restore_anim
9. Attendre la fin des mouvements
10. `playse SE_M_STRENGTH`
11. `call_if_eq VAR_FACING, DIR_NORTH, PlayerFaceThiefLeft`
12. `call_if_eq VAR_FACING, DIR_SOUTH, PlayerFaceThiefLeft`
13. `call_if_eq VAR_FACING, DIR_EAST, PlayerFaceThiefDown`
14. `call_if_eq VAR_FACING, DIR_WEST, PlayerFaceThiefDown`
15. État · `VAR_0x8004, 3`
16. État · `VAR_0x8005, 0`
17. État · `VAR_0x8006, 12`
18. État · `VAR_0x8007, 3`
19. `special ShakeScreen`
20. Pause · `60`
21. `call_if_eq VAR_FACING, DIR_NORTH, ThiefLookAtSapphireNorth`
22. `call_if_eq VAR_FACING, DIR_SOUTH, ThiefLookAtSapphireSouth`
23. `call_if_eq VAR_FACING, DIR_EAST, ThiefLookAtSapphireEast`
24. `call_if_eq VAR_FACING, DIR_WEST, ThiefLookAtSapphireWest`
25. Texte · `IWasRightInTailingYou`<br>Fufu… Fufufufu…<br>I guessed right.<br><br>I was right in tailing you!
26. Fermer la boîte
27. `call_if_eq VAR_FACING, DIR_NORTH, ThiefGetSapphireNorth`
28. `call_if_eq VAR_FACING, DIR_SOUTH, ThiefGetSapphireSouth`
29. `call_if_eq VAR_FACING, DIR_EAST, ThiefGetSapphireEast`
30. `call_if_eq VAR_FACING, DIR_WEST, ThiefGetSapphireWest`
31. Retirer · `SAPPHIRE`
32. `call_if_eq VAR_FACING, DIR_NORTH, PlayerFaceThiefLeft2`
33. `call_if_eq VAR_FACING, DIR_SOUTH, PlayerFaceThiefLeft2`
34. `call_if_eq VAR_FACING, DIR_EAST, PlayerFaceThiefDown2`
35. `call_if_eq VAR_FACING, DIR_WEST, PlayerFaceThiefDown2`
36. Texte · `SellToTeamRocketTellPassword`<br>I knew that there was a SAPPHIRE<br>here, so it belongs to me!<br><br>I'll sell it to TEAM ROCKET for<br>serious money.<br><br>…D-don't glare at me like that!<br><br>If you want it back, why don't you<br>go get it after I sell it?<br><br>I'll even tell you one of the<br>passwords to TEAM ROCKET's<br>↳ WAREHOUSE.<br><br>The WAREHOUSE password I know is<br>“Yes, nah, CHANSEY.”<br><br>I'm done.<br>Don't think badly of me!
37. Fermer la boîte
38. `call_if_eq VAR_FACING, DIR_NORTH, ThiefExitNorth`
39. `call_if_eq VAR_FACING, DIR_SOUTH, ThiefExitSouth`
40. `call_if_eq VAR_FACING, DIR_EAST, ThiefExitEast`
41. `call_if_eq VAR_FACING, DIR_WEST, ThiefExitWest`
42. `playse SE_EXIT`
43. Pause · `35`
44. Retirer · `DOTTED_HOLE_THIEF`
45. Activer · `FLAG_LEARNED_YES_NAH_CHANSEY`

**[PlayerFaceThiefLeft2](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_DottedHole_SapphireRoom/scripts.inc#L59)**

1. **PLAYER** · pivot ←
2. Attendre la fin des mouvements

**[PlayerFaceThiefDown2](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_DottedHole_SapphireRoom/scripts.inc#L64)**

1. **PLAYER** · pivot ↓
2. Attendre la fin des mouvements

**[PlayerFaceThiefLeft](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_DottedHole_SapphireRoom/scripts.inc#L69)**

1. **PLAYER** · pivot ←
2. Attendre la fin des mouvements

**[PlayerFaceThiefDown](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_DottedHole_SapphireRoom/scripts.inc#L74)**

1. **PLAYER** · pivot ↓
2. Attendre la fin des mouvements

**[ThiefLookAtSapphireNorth](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_DottedHole_SapphireRoom/scripts.inc#L79)**

1. **DOTTED_HOLE_THIEF** · ↑ ×2 · pivot →
2. Attendre la fin des mouvements

**[ThiefLookAtSapphireSouth](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_DottedHole_SapphireRoom/scripts.inc#L84)**

1. **DOTTED_HOLE_THIEF** · ↑ ×2 · pivot →
2. Attendre la fin des mouvements

**[ThiefLookAtSapphireEast](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_DottedHole_SapphireRoom/scripts.inc#L89)**

1. **DOTTED_HOLE_THIEF** · → ×2 · pivot ↑
2. Attendre la fin des mouvements

**[ThiefLookAtSapphireWest](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_DottedHole_SapphireRoom/scripts.inc#L94)**

1. **DOTTED_HOLE_THIEF** · → ×2 · pivot ↑
2. Attendre la fin des mouvements

**[ThiefGetSapphireNorth](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_DottedHole_SapphireRoom/scripts.inc#L99)**

1. **DOTTED_HOLE_THIEF** · →
2. Attendre la fin des mouvements
3. **PLAYER** · pivot ↑
4. Attendre la fin des mouvements

**[ThiefGetSapphireSouth](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_DottedHole_SapphireRoom/scripts.inc#L106)**

1. **DOTTED_HOLE_THIEF** · →
2. Attendre la fin des mouvements
3. **PLAYER** · pivot ↓
4. Attendre la fin des mouvements

**[ThiefGetSapphireEast](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_DottedHole_SapphireRoom/scripts.inc#L113)**

1. **DOTTED_HOLE_THIEF** · ↑
2. Attendre la fin des mouvements
3. **PLAYER** · pivot →
4. Attendre la fin des mouvements

**[ThiefGetSapphireWest](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_DottedHole_SapphireRoom/scripts.inc#L120)**

1. **DOTTED_HOLE_THIEF** · ↑
2. Attendre la fin des mouvements
3. **PLAYER** · pivot ←
4. Attendre la fin des mouvements

**[ThiefExitNorth](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_DottedHole_SapphireRoom/scripts.inc#L127)**

1. **PLAYER** · pause 16 · pivot →
2. **DOTTED_HOLE_THIEF** · rapide ↑ · rapide → ×3 · rapide ↓ · rapide → ×2
3. Attendre la fin des mouvements

**[ThiefExitSouth](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_DottedHole_SapphireRoom/scripts.inc#L133)**

1. **PLAYER** · pause 16 · pivot →
2. **DOTTED_HOLE_THIEF** · rapide ↓ · rapide → ×3 · rapide ↑ · rapide → ×2
3. Attendre la fin des mouvements

**[ThiefExitEast](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_DottedHole_SapphireRoom/scripts.inc#L139)**

1. **PLAYER** · pause 16 · pivot →
2. **DOTTED_HOLE_THIEF** · rapide → ×4 · rapide ↑
3. Attendre la fin des mouvements

**[ThiefExitWest](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_DottedHole_SapphireRoom/scripts.inc#L145)**

1. **PLAYER** · pause 16 · pivot →
2. **DOTTED_HOLE_THIEF** · rapide → ×4 · rapide ↑
3. Attendre la fin des mouvements

**[BrailleMessage](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_DottedHole_SapphireRoom/scripts.inc#L219)**

1. État · `VAR_0x8005, 130`
2. `braillemessage_wait Braille_Text_LetTheTwo`
3. Texte · `Braille_Text_LetTheTwo`<br>LET THE TWO
4. `braillemessage_wait Braille_Text_Glittering`
5. Texte · `Braille_Text_Glittering`<br>GLITTERING
6. `braillemessage_wait Braille_Text_Stones`
7. Texte · `Braille_Text_Stones`<br>STONES
8. `braillemessage_wait Braille_Text_OneInRed`
9. Texte · `Braille_Text_OneInRed`<br>ONE IN RED
10. `braillemessage_wait Braille_Text_OneInBlue`
11. Texte · `Braille_Text_OneInBlue`<br>ONE IN BLUE
12. `braillemessage_wait Braille_Text_ConnectThe`
13. Texte · `Braille_Text_ConnectThe`<br>CONNECT THE
14. `braillemessage_wait Braille_Text_Past`
15. Texte · `Braille_Text_Past`<br>PAST.
16. `braillemessage_wait Braille_Text_TwoFriends`
17. Texte · `Braille_Text_TwoFriends`<br>TWO FRIENDS
18. `braillemessage_wait Braille_Text_Sharing`
19. Texte · `Braille_Text_Sharing`<br>SHARING
20. `braillemessage_wait Braille_Text_PowerOpen`
21. Texte · `Braille_Text_PowerOpen`<br>POWER OPEN
22. `braillemessage_wait Braille_Text_AWindowTo`
23. Texte · `Braille_Text_AWindowTo`<br>A WINDOW TO
24. `braillemessage_wait Braille_Text_ANewWorld`
25. Texte · `Braille_Text_ANewWorld`<br>A NEW WORLD
26. `braillemessage_wait Braille_Text_ThatGlows`
27. Texte · `Braille_Text_ThatGlows`<br>THAT GLOWS.
28. `braillemessage_wait Braille_Text_TheNext`
29. Texte · `Braille_Text_TheNext`<br>THE NEXT
30. `braillemessage_wait Braille_Text_WorldWaits`
31. Texte · `Braille_Text_WorldWaits`<br>WORLD WAITS
32. `braillemessage Braille_Text_ForYou`
33. Texte · `Braille_Text_ForYou`<br>FOR YOU.
34. `waitbuttonpress`

## FiveIsland_Meadow

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_Meadow/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_Meadow/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 18, 18 | `ROCKET_F` | `WANDER_AROUND (1, 1)` | `Rocket3` | `FLAG_HIDE_FIVE_ISLAND_ROCKETS` |
| 17, 5 | `ROCKET_M` | `FACE_DOWN_AND_LEFT` | `Rocket1` | `FLAG_HIDE_FIVE_ISLAND_ROCKETS` |
| 11, 27 | `ROCKET_M` | `FACE_RIGHT` | `Rocket2` | `FLAG_HIDE_FIVE_ISLAND_ROCKETS` |
| 8, 9 | `FIVE_ISLAND_MEADOW_BORDER_TREE` | `LOOK_AROUND` | `CutTree` | `FLAG_TEMP_12` |
| 19, 12 | `CUT_TREE` | `LOOK_AROUND` | `CutTree` | `FLAG_TEMP_13` |
| 12, 11 | `ITEM_BALL` | `FACE_DOWN` | `ItemMaxPotion` | `FLAG_HIDE_FIVE_ISLAND_MEADOW_MAX_POTION` |
| 3, 22 | `ITEM_BALL` | `FACE_DOWN` | `ItemPPUp` | `FLAG_HIDE_FIVE_ISLAND_MEADOW_PP_UP` |
| 12, 21 | `sign` | `—` | `WarehouseDoor` | `—` |

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_Meadow/scripts.inc#L1)**

1. `map_script MAP_SCRIPT_ON_LOAD, FiveIsland_Meadow_OnLoad`

**[OnLoad](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_Meadow/scripts.inc#L5)**

1. `call_if_set FLAG_UNLOCKED_ROCKET_WAREHOUSE, SetWarehouseDoorUnlocked`

**[WarehouseDoor](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_Meadow/scripts.inc#L9)**

1. `goto_if_set FLAG_UNLOCKED_ROCKET_WAREHOUSE, WarehouseDoorAlreadyOpen`
2. `goto_if_set FLAG_LEARNED_YES_NAH_CHANSEY, OpenWarehouseDoor`
3. Texte · `EnteredPasswordAnotherNeeded`<br>{PLAYER} entered a password.<br><br>“GOLDEEN need log.”<br><br>… …  … …  … …<br><br>Another password is needed to<br>open the door…

**[OpenWarehouseDoor](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_Meadow/scripts.inc#L17)**

1. Activer · `FLAG_UNLOCKED_ROCKET_WAREHOUSE`
2. Texte · `EnteredPasswordDoorOpened`<br>{PLAYER} entered two passwords.<br><br>“GOLDEEN need log.”<br>“Yes, nah, CHANSEY.”<br><br>… …  … …  … …<br><br>The WAREHOUSE's door opened!
3. Pause · `60`
4. Appeler · `SetWarehouseDoorUnlocked`
5. `special DrawWholeMapView`
6. `playse SE_PIN`

**[WarehouseDoorAlreadyOpen](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_Meadow/scripts.inc#L29)**

1. Texte · `WarehouseDoorAlreadyOpen`<br>The WAREHOUSE's door is already<br>open.

**[SetWarehouseDoorUnlocked](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_Meadow/scripts.inc#L34)**

1. `setmetatile 12, 21, METATILE_SeviiIslands45_RocketWarehouseDoor_Unlocked, 1`

**[Rocket1](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_Meadow/scripts.inc#L38)**

1. **Combat** · `TRAINER_TEAM_ROCKET_GRUNT_49` · Rattata 48, Grimer 48, Muk 48
2. Avant combat · `Rocket1Intro`<br>This area's strictly off-limits!<br>Out, out!
3. Défaite · `Rocket1Defeat`<br>Is this for real?
4. Texte · `Rocket1PostBattle`<br>You don't have any business here!<br>Go home!

**[Rocket2](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_Meadow/scripts.inc#L43)**

1. **Combat** · `TRAINER_TEAM_ROCKET_GRUNT_50` · Koffing 49, Weezing 49
2. Avant combat · `Rocket2Intro`<br>There's nothing past here except<br>our WAREHOUSE.<br><br>So what brings you here?
3. Défaite · `Rocket2Defeat`<br>That wasn't supposed to happen…
4. Texte · `Rocket2PostBattle`<br>You're wanting to know what's inside<br>this WAREHOUSE?<br><br>It's better you didn't know.<br>For your own sake, I mean.

**[Rocket3](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_Meadow/scripts.inc#L48)**

1. **Combat** · `TRAINER_TEAM_ROCKET_GRUNT_51` · Ekans 48, Gloom 48, Gloom 48
2. Avant combat · `Rocket3Intro`<br>You'd be wasting time even if you<br>were to get by me.
3. Défaite · `Rocket3Defeat`<br>Oh, that makes me furious!
4. Texte · `Rocket3PostBattle`<br>You won't be able to get in without<br>the passwords anyway.

**[ItemMaxPotion](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/item_ball_scripts.inc#L541)**

1. `finditem ITEM_MAX_POTION`

**[ItemPPUp](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/item_ball_scripts.inc#L545)**

1. `finditem ITEM_PP_UP`

**Textes locaux sans appel direct dans les blocs ci-dessus**

- `DoorNeedsTwoPasswords`<br>とびらを　あけるには<br>パスワードが　2つ　いるようだ

## FiveIsland_RocketWarehouse

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_RocketWarehouse/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_RocketWarehouse/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 15, 11 | `WAREHOUSE_GRUNT2` | `FACE_DOWN_AND_LEFT` | `Grunt2` | `FLAG_HIDE_FIVE_ISLAND_ROCKETS` |
| 17, 15 | `WAREHOUSE_GRUNT3` | `FACE_RIGHT` | `Grunt3` | `FLAG_HIDE_FIVE_ISLAND_ROCKETS` |
| 27, 16 | `WAREHOUSE_ADMIN1` | `FACE_LEFT` | `Admin1` | `FLAG_HIDE_FIVE_ISLAND_ROCKETS` |
| 25, 11 | `WAREHOUSE_ADMIN2` | `FACE_RIGHT` | `Admin2` | `FLAG_HIDE_FIVE_ISLAND_ROCKETS` |
| 6, 6 | `ROCKET_F` | `FACE_UP_AND_RIGHT` | `Grunt1` | `FLAG_HIDE_FIVE_ISLAND_ROCKETS` |
| 27, 4 | `SCIENTIST` | `FACE_LEFT` | `Gideon` | `0` |
| 8, 25 | `ITEM_BALL` | `FACE_DOWN` | `ItemBigPearl` | `FLAG_HIDE_FIVE_ISLAND_ROCKET_WAREHOUSE_BIG_PEARL` |
| 17, 3 | `ITEM_BALL` | `FACE_DOWN` | `ItemTM36` | `FLAG_HIDE_FIVE_ISLAND_ROCKET_WAREHOUSE_TM36` |
| 1, 16 | `ITEM_BALL` | `FACE_DOWN` | `ItemPearl` | `FLAG_HIDE_FIVE_ISLAND_ROCKET_WAREHOUSE_PEARL` |
| 4, 5 | `ITEM_BALL` | `FACE_DOWN` | `ItemUpGrade` | `FLAG_HIDE_FIVE_ISLAND_ROCKET_WAREHOUSE_UP_GRADE` |
| 22, 11 | `trigger` | `—` | `Admin2Trigger` | `VAR_MAP_SCENE_ROCKET_WAREHOUSE = 0` |
| 23, 11 | `trigger` | `—` | `Admin2Trigger` | `VAR_MAP_SCENE_ROCKET_WAREHOUSE = 0` |
| 24, 11 | `trigger` | `—` | `Admin2Trigger` | `VAR_MAP_SCENE_ROCKET_WAREHOUSE = 0` |
| 11, 2 | `sign` | `—` | `Cage` | `—` |
| 26, 11 | `sign` | `—` | `Computer` | `—` |
| 12, 2 | `sign` | `—` | `Cage` | `—` |
| 10, 2 | `sign` | `—` | `Cage` | `—` |
| 9, 2 | `sign` | `—` | `Cage` | `—` |
| 8, 2 | `sign` | `—` | `Cage` | `—` |
| 7, 2 | `sign` | `—` | `Cage` | `—` |
| 11, 5 | `sign` | `—` | `Cage` | `—` |
| 10, 5 | `sign` | `—` | `Cage` | `—` |
| 11, 4 | `sign` | `—` | `Cage` | `—` |
| 10, 4 | `sign` | `—` | `Cage` | `—` |
| 8, 4 | `sign` | `—` | `Cage` | `—` |
| 7, 4 | `sign` | `—` | `Cage` | `—` |
| 8, 5 | `sign` | `—` | `Cage` | `—` |
| 7, 5 | `sign` | `—` | `Cage` | `—` |
| 5, 3 | `sign` | `—` | `Cage` | `—` |
| 4, 3 | `sign` | `—` | `Cage` | `—` |
| 5, 4 | `sign` | `—` | `Cage` | `—` |
| 4, 4 | `sign` | `—` | `Cage` | `—` |
| 3, 4 | `sign` | `—` | `Cage` | `—` |
| 2, 4 | `sign` | `—` | `Cage` | `—` |
| 2, 5 | `sign` | `—` | `Cage` | `—` |
| 3, 5 | `sign` | `—` | `Cage` | `—` |

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_RocketWarehouse/scripts.inc#L4)**

1. `map_script MAP_SCRIPT_ON_LOAD, FiveIsland_RocketWarehouse_OnLoad`
2. `map_script MAP_SCRIPT_ON_TRANSITION, FiveIsland_RocketWarehouse_OnTransition`

**[OnTransition](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_RocketWarehouse/scripts.inc#L9)**

1. `setworldmapflag FLAG_WORLD_MAP_FIVE_ISLAND_ROCKET_WAREHOUSE`

**[OnLoad](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_RocketWarehouse/scripts.inc#L13)**

1. `call_if_defeated TRAINER_TEAM_ROCKET_ADMIN, SetArrowsForReEntry`

**[SetArrowsForReEntry](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_RocketWarehouse/scripts.inc#L17)**

1. `setmetatile 26, 20, METATILE_SilphCo_Arrow_Up, 0`
2. `setmetatile 27, 20, METATILE_SilphCo_Arrow_Up, 0`

**[Cage](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_RocketWarehouse/scripts.inc#L22)**

1. `goto_if_set FLAG_DEFEATED_ROCKETS_IN_WAREHOUSE, CageUnlocked`
2. Texte · `ManyMonsLockedInPen`<br>There are many POKéMON locked<br>away in the pen…

**[CageUnlocked](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_RocketWarehouse/scripts.inc#L29)**

1. Texte · `PenUnlockedMonsFled`<br>The pen door is unlocked.<br>The POKéMON appear to have fled.

**[Computer](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_RocketWarehouse/scripts.inc#L34)**

1. Texte · `ReportWithGraphsAndText`<br>A report with graphs and text is on<br>the PC monitor.<br><br>“The Influence of Magnetic Waves<br>on POKéMON Evolution”…<br><br>… … … … … …<br><br>It's too difficult to understand…

**[Admin2Trigger](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_RocketWarehouse/scripts.inc#L38)**

1. **WAREHOUSE_ADMIN2** · pivot ←
2. Attendre la fin des mouvements
3. État · `VAR_MAP_SCENE_ROCKET_WAREHOUSE, 1`

**[Gideon](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_RocketWarehouse/scripts.inc#L46)**

1. **Combat** · `TRAINER_SCIENTIST_GIDEON` · Voltorb 46, Electrode 46, Magnemite 46, Magneton 46, Porygon 46
2. Avant combat · `GideonIntro`<br>I almost managed to sell the<br>SAPPHIRE for huge money…<br><br>Then, you just had to come along<br>and blow the whole deal apart!<br><br>Fufu… Fufufufu…<br>There's no forgiveness for you!
3. Défaite · `GideonDefeat`<br>Gah! Darn!<br>Darn! Darn!
4. Victoire → `DefeatedGideon`
5. `goto_if_set FLAG_SYS_CAN_LINK_WITH_RS, MentionGiovannisKid`
6. Texte · `GetLostLeaveMeBe`<br>What do you want now?<br>Go on, get lost, leave me be.

**[MentionGiovannisKid](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_RocketWarehouse/scripts.inc#L52)**

1. `famechecker FAMECHECKER_GIOVANNI, 5`
2. Texte · `GiovannisKidHasRedHair`<br>What, you again?<br><br>You… You're not GIOVANNI's kid,<br>are you?<br><br>No, that can't be right!<br>GIOVANNI's kid has red hair.<br><br>You don't have any reasons for<br>bugging me. Leave me alone!

**[DefeatedGideon](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_RocketWarehouse/scripts.inc#L57)**

1. Texte · `GideonPostBattle`<br>If I can't sell it, it's worthless!<br>Go ahead, take it!
2. Activer · `FLAG_RECOVERED_SAPPHIRE`
3. Don · `ITEM_SAPPHIRE`

**[Grunt2](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_RocketWarehouse/scripts.inc#L64)**

1. **Combat** · `TRAINER_TEAM_ROCKET_GRUNT_47` · Machop 48, Machop 48, Machoke 48
2. Avant combat · `Grunt2Intro`<br>Did you come here knowing it's<br>TEAM ROCKET's WAREHOUSE?
3. Défaite · `Grunt2Defeat`<br>What do you think you're doing?!
4. Texte · `Grunt2PostBattle`<br>TEAM ROCKET broke up?<br>What planet are you from?

**[Grunt3](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_RocketWarehouse/scripts.inc#L69)**

1. **Combat** · `TRAINER_TEAM_ROCKET_GRUNT_48` · Hypno 49, Hypno 49
2. Avant combat · `Grunt3Intro`<br>I got word about you from the<br>others.<br><br>But there's no way a kid like you'd<br>know our BOSS GIOVANNI!
3. Défaite · `Grunt3Defeat`<br>Don't…you…dare…laugh…
4. Texte · `Grunt3PostBattle`<br>Don't mess in the doings of adults,<br>you jumped-up pip-squeak!

**[Admin2](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_RocketWarehouse/scripts.inc#L74)**

1. **Combat** · `TRAINER_TEAM_ROCKET_ADMIN_2` · Golbat 53, Weezing 54, Houndoom 55
2. Avant combat · `Admin2Intro`<br>That's quite enough of you <br>playing the hero, kid.<br><br>Spreading lies about how TEAM<br>ROCKET has disbanded…<br><br>It's such an obvious attempt to<br>cause confusion in our ranks.<br><br>Fortunately, we're not so ignorant<br>to fall for the lies of a child!<br><br>And now, I'll show you how scary<br>an angry adult can be!
3. Défaite · `Admin2Defeat`<br>Urgh…<br>You were too strong…<br><br>…<br>Th-that's GIOVANNI's BADGE!<br><br>So it's true?<br>TEAM ROCKET really has disbanded?
4. Victoire → `DefeatedAdmin2`
5. Texte · `Admin2PostBattle`<br>We will abandon this WAREHOUSE…<br><br>But don't think this is over.<br>I won't let this be the end.<br><br>I will find GIOVANNI.<br>And I will resurrect TEAM ROCKET!<br>↳ I will…<br><br>Until then, farewell!

**[DefeatedAdmin2](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_RocketWarehouse/scripts.inc#L79)**

1. `getplayerxy PLAYER_X_POS, PLAYER_Y_POS`
2. `call_if_le PLAYER_X_POS, 24, PlayerFaceAdmin2`
3. Texte · `Admin2PostBattle`<br>We will abandon this WAREHOUSE…<br><br>But don't think this is over.<br>I won't let this be the end.<br><br>I will find GIOVANNI.<br>And I will resurrect TEAM ROCKET!<br>↳ I will…<br><br>Until then, farewell!
4. Fermer la boîte
5. `fadescreen FADE_TO_BLACK`
6. Retirer · `WAREHOUSE_GRUNT2`
7. Retirer · `WAREHOUSE_GRUNT3`
8. Retirer · `WAREHOUSE_ADMIN2`
9. Retirer · `WAREHOUSE_ADMIN1`
10. Activer · `FLAG_HIDE_FIVE_ISLAND_ROCKETS`
11. `fadescreen FADE_FROM_BLACK`
12. État · `VAR_MAP_SCENE_ROCKET_WAREHOUSE, 1`
13. Activer · `FLAG_DEFEATED_ROCKETS_IN_WAREHOUSE`

**[PlayerFaceAdmin2](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_RocketWarehouse/scripts.inc#L96)**

1. **PLAYER** · pivot →
2. Attendre la fin des mouvements

**[Grunt1](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_RocketWarehouse/scripts.inc#L101)**

1. **Combat** · `TRAINER_TEAM_ROCKET_GRUNT_42` · Houndour 49, Houndour 49
2. Avant combat · `Grunt1Intro`<br>Oh, now your POKéMON look strong.<br>You're willing to sell them?<br><br>Oh?<br>You wanted to battle?
3. Défaite · `Grunt1Defeat`<br>Oh, but…<br>Too much!
4. Texte · `Grunt1PostBattle`<br>We can give you a great price.<br>Sell us your POKéMON!

**[Admin1](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_RocketWarehouse/scripts.inc#L106)**

1. **Combat** · `TRAINER_TEAM_ROCKET_ADMIN` · Muk 52, Arbok 53, Vileplume 54
2. Avant combat · `Admin1Intro`<br>I don't know or care if what I'm<br>doing is right or wrong…<br><br>I just put my faith in GIOVANNI<br>and do as I am told.
3. Défaite · `Admin1Defeat`<br>I…<br>I'm shattered…
4. Victoire → `DefeatedAdmin1`
5. Texte · `MadeItSoYouCanComeBackThrough`<br>I've made it so you can come back<br>in through there.<br><br>Why don't you go get rested and<br>refreshed for what lies ahead?<br><br>The ADMIN after me outranks me<br>thoroughly as a TRAINER.<br><br>You'd better steel yourself for one<br>harsh challenge.

**[DefeatedAdmin1](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_RocketWarehouse/scripts.inc#L111)**

1. `getplayerxy PLAYER_X_POS, PLAYER_Y_POS`
2. `specialvar VAR_RESULT, GetPlayerFacingDirection`
3. `call_if_eq VAR_RESULT, DIR_NORTH, PlayerFaceAdmin1`
4. Texte · `Admin1PostBattle`<br>You're doing things according to<br>your beliefs and morals.<br><br>I understand now…
5. Fermer la boîte
6. `call_if_le PLAYER_X_POS, 24, AdminWalkToSwitchFar`
7. `call_if_eq PLAYER_X_POS, 25, AdminWalkToSwitch`
8. `call_if_eq PLAYER_X_POS, 26, AdminFaceSwitch`
9. `call_if_eq PLAYER_X_POS, 27, AdminFaceSwitch`
10. `playse SE_PIN`
11. Appeler · `SetArrowsForReEntry`
12. `special DrawWholeMapView`
13. `call_if_le PLAYER_X_POS, 24, AdminFacePlayerLeft`
14. `call_if_eq PLAYER_X_POS, 25, AdminFacePlayerLeft`
15. `call_if_eq PLAYER_X_POS, 26, AdminFacePlayerLeft`
16. `call_if_eq PLAYER_X_POS, 27, AdminFacePlayerDown`
17. Texte · `MadeItSoYouCanComeBackThrough`<br>I've made it so you can come back<br>in through there.<br><br>Why don't you go get rested and<br>refreshed for what lies ahead?<br><br>The ADMIN after me outranks me<br>thoroughly as a TRAINER.<br><br>You'd better steel yourself for one<br>harsh challenge.

**[PlayerFaceAdmin1](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_RocketWarehouse/scripts.inc#L133)**

1. `goto_if_eq PLAYER_X_POS, 27, EventScript_Return`
2. **PLAYER** · pivot →
3. Attendre la fin des mouvements

**[AdminWalkToSwitchFar](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_RocketWarehouse/scripts.inc#L139)**

1. **WAREHOUSE_ADMIN1** · → ×2 · pivot ↑
2. Attendre la fin des mouvements

**[AdminWalkToSwitch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_RocketWarehouse/scripts.inc#L144)**

1. **WAREHOUSE_ADMIN1** · → · pivot ↑
2. Attendre la fin des mouvements

**[AdminFaceSwitch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_RocketWarehouse/scripts.inc#L149)**

1. **WAREHOUSE_ADMIN1** · pivot ↑
2. Attendre la fin des mouvements

**[AdminFacePlayerLeft](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_RocketWarehouse/scripts.inc#L154)**

1. **WAREHOUSE_ADMIN1** · pivot ←
2. Attendre la fin des mouvements

**[AdminFacePlayerDown](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_RocketWarehouse/scripts.inc#L159)**

1. **WAREHOUSE_ADMIN1** · pivot ↓
2. Attendre la fin des mouvements

**[ItemBigPearl](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/item_ball_scripts.inc#L629)**

1. `finditem ITEM_BIG_PEARL`

**[ItemTM36](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/item_ball_scripts.inc#L633)**

1. `finditem ITEM_TM36`

**[ItemPearl](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/item_ball_scripts.inc#L637)**

1. `finditem ITEM_PEARL`

**[ItemUpGrade](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/item_ball_scripts.inc#L641)**

1. `finditem ITEM_UP_GRADE`

## OneIsland_TreasureBeach

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_TreasureBeach/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_TreasureBeach/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 8, 11 | `SWIMMER_F_WATER` | `WANDER_AROUND (2, 1)` | `Amara` | `0` |
| 13, 20 | `BOY` | `WANDER_AROUND (1, 1)` | `Boy` | `0` |

**[Boy](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_TreasureBeach/scripts.inc#L4)**

1. Texte · `GoodThingsWashUpOnBeach`<br>Good things get washed up by the<br>ocean current onto this beach.<br><br>That's why I often come here for<br>some beachcombing.

**[Amara](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2125)**

1. **Combat** · `TRAINER_SWIMMER_FEMALE_AMARA` · Seel 36, Seel 36, Dewgong 36
2. Avant combat · `AmaraIntro`<br>Lying back, rocked by the waves…<br>It's exquisite.
3. Défaite · `AmaraDefeat`<br>I lost…<br>It feels awful.
4. `specialvar VAR_RESULT, ShouldTryRematchBattle`
5. `goto_if_eq VAR_RESULT, TRUE, AmaraRematch`
6. Texte · `AmaraPostBattle`<br>The sea is pleasantly warm in these<br>parts.

**[AmaraRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2132)**

1. **Combat** · `TRAINER_SWIMMER_FEMALE_AMARA` · Seel 36, Seel 36, Dewgong 36
2. Avant combat · `AmaraRematchIntro`<br>Lying back, rocked by the waves…<br>I don't notice time slipping by…
3. Défaite · `AmaraDefeat`<br>I lost…<br>It feels awful.
4. Texte · `AmaraPostBattle`<br>The sea is pleasantly warm in these<br>parts.

## OneIsland_House1

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_House1/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_House1/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 4, 5 | `OLD_MAN_1` | `FACE_RIGHT` | `OldMan` | `0` |
| 7, 5 | `OLD_WOMAN` | `FACE_LEFT` | `OldWoman` | `0` |

**[OldMan](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_House1/scripts.inc#L4)**

1. Texte · `GazeUponVolcanoOnSunnyDays`<br>On sunny days, I step out and gaze<br>upon the volcano.<br><br>That's my daily routine.

**[OldWoman](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_House1/scripts.inc#L8)**

1. Texte · `LastTimeMtEmberErupted`<br>Let me think… When was the last<br>time MT. EMBER erupted?

## OneIsland_KindleRoad

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_KindleRoad/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_KindleRoad/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 11, 32 | `SWIMMER_F_WATER` | `FACE_LEFT_AND_RIGHT` | `Maria` | `0` |
| 17, 132 | `SWIMMER_F_LAND` | `FACE_DOWN` | `Abigail` | `0` |
| 7, 39 | `SWIMMER_M_WATER` | `WALK_SEQUENCE_RIGHT_DOWN_LEFT_UP (6, 3)` | `Finn` | `0` |
| 19, 79 | `SWIMMER_M_LAND` | `FACE_DOWN` | `Garrett` | `0` |
| 15, 25 | `FISHER` | `FACE_LEFT` | `Tommy` | `0` |
| 9, 53 | `CRUSH_GIRL` | `WALK_DOWN_AND_UP (1, 7)` | `Sharon` | `0` |
| 18, 105 | `CRUSH_GIRL` | `WALK_SEQUENCE_DOWN_LEFT_UP_RIGHT (1, 4)` | `Tanya` | `0` |
| 16, 64 | `BLACK_BELT` | `WALK_LEFT_AND_RIGHT (2, 1)` | `Shea` | `0` |
| 11, 64 | `BLACK_BELT` | `WALK_RIGHT_AND_LEFT (2, 1)` | `Hugh` | `0` |
| 11, 89 | `CAMPER` | `FACE_LEFT_AND_RIGHT` | `Bryce` | `0` |
| 9, 108 | `PICNICKER` | `LOOK_AROUND` | `Claire` | `0` |
| 8, 68 | `BLACK_BELT` | `FACE_DOWN` | `Mik` | `0` |
| 9, 68 | `CRUSH_GIRL` | `FACE_DOWN` | `Kia` | `0` |
| 8, 104 | `ROCK_SMASH_ROCK` | `LOOK_AROUND` | `RockSmash` | `FLAG_TEMP_13` |
| 11, 95 | `ROCK_SMASH_ROCK` | `LOOK_AROUND` | `RockSmash` | `FLAG_TEMP_15` |
| 12, 96 | `ROCK_SMASH_ROCK` | `LOOK_AROUND` | `RockSmash` | `FLAG_TEMP_16` |
| 10, 95 | `ROCK_SMASH_ROCK` | `LOOK_AROUND` | `RockSmash` | `FLAG_TEMP_17` |
| 9, 105 | `ROCK_SMASH_ROCK` | `LOOK_AROUND` | `RockSmash` | `FLAG_TEMP_18` |
| 15, 75 | `ROCK_SMASH_ROCK` | `LOOK_AROUND` | `RockSmash` | `FLAG_TEMP_19` |
| 9, 84 | `ROCK_SMASH_ROCK` | `LOOK_AROUND` | `RockSmash` | `FLAG_TEMP_1A` |
| 15, 74 | `ROCK_SMASH_ROCK` | `LOOK_AROUND` | `RockSmash` | `FLAG_TEMP_1B` |
| 15, 73 | `ROCK_SMASH_ROCK` | `LOOK_AROUND` | `RockSmash` | `FLAG_TEMP_1C` |
| 18, 111 | `ROCK_SMASH_ROCK` | `LOOK_AROUND` | `RockSmash` | `FLAG_TEMP_1D` |
| 10, 86 | `ROCK_SMASH_ROCK` | `LOOK_AROUND` | `RockSmash` | `FLAG_TEMP_1E` |
| 9, 110 | `ROCK_SMASH_ROCK` | `LOOK_AROUND` | `RockSmash` | `FLAG_TEMP_1F` |
| 18, 112 | `ROCK_SMASH_ROCK` | `LOOK_AROUND` | `RockSmash` | `FLAG_TEMP_11` |
| 15, 70 | `ITEM_BALL` | `FACE_DOWN` | `ItemEther` | `FLAG_HIDE_ONE_ISLAND_KINDLE_ROAD_ETHER` |
| 17, 103 | `ITEM_BALL` | `FACE_DOWN` | `ItemMaxRepel` | `FLAG_HIDE_ONE_ISLAND_KINDLE_ROAD_MAX_REPEL` |
| 18, 114 | `ITEM_BALL` | `FACE_DOWN` | `ItemCarbos` | `FLAG_HIDE_ONE_ISLAND_KINDLE_ROAD_CARBOS` |
| 13, 59 | `sign` | `—` | `EmberSpaSign` | `—` |
| 8, 115 | `sign` | `—` | `RouteSign` | `—` |

**[RouteSign](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_KindleRoad/scripts.inc#L4)**

1. Texte · `RouteSign`<br>This is KINDLE ROAD.<br><br>Go straight for MT. EMBER.

**[EmberSpaSign](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_KindleRoad/scripts.inc#L8)**

1. Texte · `EmberSpaSign`<br>Light the Fire in Your Heart!<br>EMBER SPA

**[Maria](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L1969)**

1. **Combat** · `TRAINER_SWIMMER_FEMALE_MARIA` · Seadra 37, Seadra 37
2. Avant combat · `MariaIntro`<br>The weather's gorgeous!<br>Perfect for a battle!
3. Défaite · `MariaDefeat`<br>Aiyeeeeh!
4. `specialvar VAR_RESULT, ShouldTryRematchBattle`
5. `goto_if_eq VAR_RESULT, TRUE, MariaRematch`
6. Texte · `MariaPostBattle`<br>Please don't splash my face!<br>You'll ruin the makeup.

**[MariaRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L1976)**

1. **Combat** · `TRAINER_SWIMMER_FEMALE_MARIA` · Seadra 37, Seadra 37
2. Avant combat · `MariaRematchIntro`<br>The weather's gorgeous!<br>I'll try not to spoil it.
3. Défaite · `MariaDefeat`<br>Aiyeeeeh!
4. Texte · `MariaPostBattle`<br>Please don't splash my face!<br>You'll ruin the makeup.

**[Abigail](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L1981)**

1. **Combat** · `TRAINER_SWIMMER_FEMALE_ABIGAIL` · Psyduck 35, Psyduck 36, Golduck 37
2. Avant combat · `AbigailIntro`<br>I'm beginning to get a sunburn…
3. Défaite · `AbigailDefeat`<br>Oh, you're so awful.
4. `specialvar VAR_RESULT, ShouldTryRematchBattle`
5. `goto_if_eq VAR_RESULT, TRUE, AbigailRematch`
6. Texte · `AbigailPostBattle`<br>I like that cap you have.<br>Maybe I should wear one, too…

**[AbigailRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L1988)**

1. **Combat** · `TRAINER_SWIMMER_FEMALE_ABIGAIL` · Psyduck 35, Psyduck 36, Golduck 37
2. Avant combat · `AbigailRematchIntro`<br>My sunburn is starting to hurt…
3. Défaite · `AbigailDefeat`<br>Oh, you're so awful.
4. Texte · `AbigailPostBattle`<br>I like that cap you have.<br>Maybe I should wear one, too…

**[Finn](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L1993)**

1. **Combat** · `TRAINER_SWIMMER_MALE_FINN` · Starmie 38
2. Avant combat · `FinnIntro`<br>Seen from here, MT. EMBER towers<br>into the sky.
3. Défaite · `FinnDefeat`<br>Well, aren't you tough?
4. `specialvar VAR_RESULT, ShouldTryRematchBattle`
5. `goto_if_eq VAR_RESULT, TRUE, FinnRematch`
6. Texte · `FinnPostBattle`<br>The sky is immense around these<br>parts.

**[FinnRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2000)**

1. **Combat** · `TRAINER_SWIMMER_MALE_FINN` · Starmie 38
2. Avant combat · `FinnRematchIntro`<br>The fire bird's mountain casts<br>a huge shadow…
3. Défaite · `FinnDefeat`<br>Well, aren't you tough?
4. Texte · `FinnPostBattle`<br>The sky is immense around these<br>parts.

**[Garrett](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2005)**

1. **Combat** · `TRAINER_SWIMMER_MALE_GARRETT` · Shellder 35, Cloyster 35, Wartortle 38
2. Avant combat · `GarrettIntro`<br>I took a break from swimming,<br>only to have you challenge me?
3. Défaite · `GarrettDefeat`<br>Hey, what the…<br>You're good, you!
4. `specialvar VAR_RESULT, ShouldTryRematchBattle`
5. `goto_if_eq VAR_RESULT, TRUE, GarrettRematch`
6. Texte · `GarrettPostBattle`<br>Instead of using SURF all the time,<br>you should swim some.

**[GarrettRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2012)**

1. **Combat** · `TRAINER_SWIMMER_MALE_GARRETT` · Shellder 35, Cloyster 35, Wartortle 38
2. Avant combat · `GarrettRematchIntro`<br>I have this strong feeling that<br>I can win this time!
3. Défaite · `GarrettDefeat`<br>Hey, what the…<br>You're good, you!
4. Texte · `GarrettPostBattle`<br>Instead of using SURF all the time,<br>you should swim some.

**[Tommy](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2017)**

1. **Combat** · `TRAINER_FISHERMAN_TOMMY` · Goldeen 33, Goldeen 33, Seaking 35, Seaking 35, Seaking 35
2. Avant combat · `TommyIntro`<br>Wait! Wait a second!<br>I think I've hooked a big one!
3. Défaite · `TommyDefeat`<br>I've lost it all again…
4. `specialvar VAR_RESULT, ShouldTryRematchBattle`
5. `goto_if_eq VAR_RESULT, TRUE, TommyRematch`
6. Texte · `TommyPostBattle`<br>Not only did I lose, the big one<br>got away from me, too!

**[TommyRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2024)**

1. **Combat** · `TRAINER_FISHERMAN_TOMMY` · Goldeen 33, Goldeen 33, Seaking 35, Seaking 35, Seaking 35
2. Avant combat · `TommyRematchIntro`<br>Wait! Wait a second!<br>I'm sure I've hooked a big one!
3. Défaite · `TommyDefeat`<br>I've lost it all again…
4. Texte · `TommyPostBattle`<br>Not only did I lose, the big one<br>got away from me, too!

**[Sharon](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2029)**

1. **Combat** · `TRAINER_CRUSH_GIRL_SHARON` · Mankey 37, Primeape 37
2. Avant combat · `SharonIntro`<br>Could you help me out with my<br>training?
3. Défaite · `SharonDefeat`<br>You were a cut above me.
4. `specialvar VAR_RESULT, ShouldTryRematchBattle`
5. `goto_if_eq VAR_RESULT, TRUE, SharonRematch`
6. Texte · `SharonPostBattle`<br>It's clear that you're skilled.<br>I like you!

**[SharonRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2036)**

1. **Combat** · `TRAINER_CRUSH_GIRL_SHARON` · Mankey 37, Primeape 37
2. Avant combat · `SharonRematchIntro`<br>You'll help me out with my<br>training again?
3. Défaite · `SharonDefeat`<br>You were a cut above me.
4. Texte · `SharonPostBattle`<br>It's clear that you're skilled.<br>I like you!

**[Tanya](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2041)**

1. **Combat** · `TRAINER_CRUSH_GIRL_TANYA` · Hitmonlee 38, Hitmonchan 38
2. Avant combat · `TanyaIntro`<br>There isn't a day in which we don't<br>train!
3. Défaite · `TanyaDefeat`<br>I'm such a fool!
4. `specialvar VAR_RESULT, ShouldTryRematchBattle`
5. `goto_if_eq VAR_RESULT, TRUE, TanyaRematch`
6. Texte · `TanyaPostBattle`<br>I'll train even harder from now on!

**[TanyaRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2048)**

1. **Combat** · `TRAINER_CRUSH_GIRL_TANYA` · Hitmonlee 38, Hitmonchan 38
2. Avant combat · `TanyaRematchIntro`<br>We haven't missed a single day of<br>training yet!
3. Défaite · `TanyaDefeat`<br>I'm such a fool!
4. Texte · `TanyaPostBattle`<br>I'll train even harder from now on!

**[Shea](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2053)**

1. **Combat** · `TRAINER_BLACK_BELT_SHEA` · Machop 38, Machoke 38
2. Avant combat · `SheaIntro`<br>Every morning, before breakfast,<br>I swim around this island.
3. Défaite · `SheaDefeat`<br>Gasp…<br>Gasp…
4. `specialvar VAR_RESULT, ShouldTryRematchBattle`
5. `goto_if_eq VAR_RESULT, TRUE, SheaRematch`
6. Texte · `SheaPostBattle`<br>I lost because I'm pooped from all<br>the running I did…

**[SheaRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2060)**

1. **Combat** · `TRAINER_BLACK_BELT_SHEA` · Machop 38, Machoke 38
2. Avant combat · `SheaRematchIntro`<br>Every morning, before breakfast,<br>I swim around this island…<br>↳ Three times!
3. Défaite · `SheaDefeat`<br>Gasp…<br>Gasp…
4. Texte · `SheaPostBattle`<br>I lost because I'm pooped from all<br>the running I did…

**[Hugh](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2065)**

1. **Combat** · `TRAINER_BLACK_BELT_HUGH` · Machop 37, Machoke 37
2. Avant combat · `HughIntro`<br>Dress appropriately for battle!<br>Lose that frivolous outfit!
3. Défaite · `HughDefeat`<br>Why me?!
4. `specialvar VAR_RESULT, ShouldTryRematchBattle`
5. `goto_if_eq VAR_RESULT, TRUE, HughRematch`
6. Texte · `HughPostBattle`<br>Even martial artists are becoming<br>fashion conscious these days…

**[HughRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2072)**

1. **Combat** · `TRAINER_BLACK_BELT_HUGH` · Machop 37, Machoke 37
2. Avant combat · `HughRematchIntro`<br>Dress appropriately for battle!<br>Lose that frivolous outfit, I said!
3. Défaite · `HughDefeat`<br>Why me?!
4. Texte · `HughPostBattle`<br>Even martial artists are becoming<br>fashion conscious these days…

**[Bryce](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2077)**

1. **Combat** · `TRAINER_CAMPER_BRYCE` · Nidorino 36, Raticate 36, Sandslash 36
2. Avant combat · `BryceIntro`<br>You know, everything tastes great<br>when you're out in the wild.
3. Défaite · `BryceDefeat`<br>Awww, blown!
4. `specialvar VAR_RESULT, ShouldTryRematchBattle`
5. `goto_if_eq VAR_RESULT, TRUE, BryceRematch`
6. Texte · `BrycePostBattle`<br>The water in volcanic regions is<br>delicious.

**[BryceRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2084)**

1. **Combat** · `TRAINER_CAMPER_BRYCE` · Nidorino 36, Raticate 36, Sandslash 36
2. Avant combat · `BryceRematchIntro`<br>You know, everything tastes great<br>when you're out in the wild.
3. Défaite · `BryceDefeat`<br>Awww, blown!
4. Texte · `BrycePostBattle`<br>The water in volcanic regions is<br>delicious.

**[Claire](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2089)**

1. **Combat** · `TRAINER_PICNICKER_CLAIRE` · Meowth 35, Meowth 35, Pikachu 35, Clefairy 35
2. Avant combat · `ClaireIntro`<br>My lunch filled us up, so will you<br>battle us for some exercise?
3. Défaite · `ClaireDefeat`<br>That made me all sweaty.
4. `specialvar VAR_RESULT, ShouldTryRematchBattle`
5. `goto_if_eq VAR_RESULT, TRUE, ClaireRematch`
6. Texte · `ClairePostBattle`<br>What should I do?<br>I feel famished again.

**[ClaireRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2096)**

1. **Combat** · `TRAINER_PICNICKER_CLAIRE` · Meowth 35, Meowth 35, Pikachu 35, Clefairy 35
2. Avant combat · `ClaireRematchIntro`<br>I ate too much again, so will you<br>battle us for some exercise?
3. Défaite · `ClaireDefeat`<br>That made me all sweaty.
4. Texte · `ClairePostBattle`<br>What should I do?<br>I feel famished again.

**[Kia](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2101)**

1. **Combat** · `TRAINER_CRUSH_KIN_MIK_KIA` · Machoke 39, Primeape 39
2. Avant combat · `KiaIntro`<br>KIA: My big brother and I make<br>an awesome combination!
3. Défaite · `KiaDefeat`<br>KIA: Huh?!<br>I can't believe it!
4. Défaite · `KiaNotEnoughMons`<br>KIA: If you want to battle with<br>us, you have to bring at least two<br>↳ POKéMON with you.
5. `specialvar VAR_RESULT, ShouldTryRematchBattle`
6. `goto_if_eq VAR_RESULT, TRUE, KiaRematch`
7. Texte · `KiaPostBattle`<br>KIA: How could there be anyone<br>better than my big brother?

**[KiaRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2108)**

1. **Combat** · `TRAINER_CRUSH_KIN_MIK_KIA` · Machoke 39, Primeape 39
2. Avant combat · `KiaRematchIntro`<br>KIA: My big brother and I make<br>an awesome combination!<br><br>We won't lose this time!
3. Défaite · `KiaDefeat`<br>KIA: Huh?!<br>I can't believe it!
4. Défaite · `KiaNotEnoughMons`<br>KIA: If you want to battle with<br>us, you have to bring at least two<br>↳ POKéMON with you.
5. Texte · `KiaPostBattle`<br>KIA: How could there be anyone<br>better than my big brother?

**[Mik](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2113)**

1. **Combat** · `TRAINER_CRUSH_KIN_MIK_KIA` · Machoke 39, Primeape 39
2. Avant combat · `MikIntro`<br>MIK: Together with KIA, I'm afraid<br>of nothing!
3. Défaite · `MikDefeat`<br>MIK: Whoa!<br>That's too much!
4. Défaite · `MikNotEnoughMons`<br>MIK: Hey, do you want to battle<br>with us two?<br><br>Bring two or more POKéMON with<br>you, then.
5. `specialvar VAR_RESULT, ShouldTryRematchBattle`
6. `goto_if_eq VAR_RESULT, TRUE, MikRematch`
7. Texte · `MikPostBattle`<br>MIK: How could my combination<br>with KIA fail?

**[MikRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2120)**

1. **Combat** · `TRAINER_CRUSH_KIN_MIK_KIA` · Machoke 39, Primeape 39
2. Avant combat · `MikRematchIntro`<br>MIK: Together with KIA, we're<br>afraid of nothing!<br><br>We'll prove it to you this time!
3. Défaite · `MikDefeat`<br>MIK: Whoa!<br>That's too much!
4. Défaite · `MikNotEnoughMons`<br>MIK: Hey, do you want to battle<br>with us two?<br><br>Bring two or more POKéMON with<br>you, then.
5. Texte · `MikPostBattle`<br>MIK: How could my combination<br>with KIA fail?

**[ItemEther](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/item_ball_scripts.inc#L529)**

1. `finditem ITEM_ETHER`

**[ItemMaxRepel](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/item_ball_scripts.inc#L533)**

1. `finditem ITEM_MAX_REPEL`

**[ItemCarbos](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/item_ball_scripts.inc#L537)**

1. `finditem ITEM_CARBOS`

## OneIsland_House2

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_House2/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_House2/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 9, 4 | `LASS` | `LOOK_AROUND` | `Lass` | `0` |

**[Lass](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_House2/scripts.inc#L4)**

1. Texte · `IWantToStayHereForever`<br>Young people all want to go off to<br>big cities.<br><br>But I want to stay here forever!

## OneIsland_KindleRoad_EmberSpa

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_KindleRoad_EmberSpa/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_KindleRoad_EmberSpa/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 11, 13 | `OLD_MAN_1` | `FACE_DOWN` | `OldMan` | `0` |
| 15, 11 | `BALDING_MAN` | `FACE_DOWN_AND_RIGHT` | `BaldingMan1` | `0` |
| 6, 8 | `BLACK_BELT` | `WANDER_LEFT_AND_RIGHT (2, 1)` | `BlackBelt` | `FLAG_HIDE_POSTGAME_GOSSIPERS` |
| 20, 7 | `OLD_WOMAN` | `FACE_DOWN` | `OldWoman` | `0` |
| 10, 5 | `OLD_MAN_1` | `FACE_DOWN` | `RockSmashMan` | `0` |
| 11, 20 | `BALDING_MAN` | `WANDER_LEFT_AND_RIGHT (1, 1)` | `BaldingMan2` | `0` |
| 13, 13 | `trigger` | `—` | `SpaHeal` | `VAR_TEMP_1 = 0` |

**[OldMan](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_KindleRoad_EmberSpa/scripts.inc#L4)**

1. Texte · `WaterWarmsMeToCore`<br>Hm!<br>Haaaaaaaaaaah!<br><br>Aaaah! This is heavenly!<br>The water warms me to my core!<br><br>You should jump in, too.<br><br>Go to the middle, relax, and get<br>good and warm!

**[BaldingMan1](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_KindleRoad_EmberSpa/scripts.inc#L8)**

1. Texte · `EnjoyBowlOfChowder`<br>My favorite part of bathing comes<br>up right after this.<br><br>I enjoy a bowl of chowder to<br>warm me from the inside, too!

**[BaldingMan2](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_KindleRoad_EmberSpa/scripts.inc#L12)**

1. Texte · `HotSpringIsTherapeutic`<br>Soaking in a hot spring pool is<br>therapeutic, people say.

**[OldWoman](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_KindleRoad_EmberSpa/scripts.inc#L16)**

1. Texte · `SeeHowSmoothMySkinIs`<br>Have a look at my face.<br>See how smooth my skin is?<br><br>The hot spring's water keeps my<br>skin younger than my age.

**[BlackBelt](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_KindleRoad_EmberSpa/scripts.inc#L20)**

1. Se tourner vers le joueur
2. `famechecker FAMECHECKER_BRUNO, 3`
3. Texte · `BrunoVisitsSpaOnOccasion`<br>After an honest day of training,<br>nothing beats a relaxing soak in<br>↳ the hot spring pool.<br><br>BRUNO, who's a senior ahead of me,<br>visits the SPA on occasion.<br><br>He comes to rehab injuries, both<br>his own and his POKéMON's.

**[RockSmashMan](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_KindleRoad_EmberSpa/scripts.inc#L28)**

1. Se tourner vers le joueur
2. `goto_if_set FLAG_GOT_HM06, AlreadyGotHM06`
3. Texte · `UsedThisToMakeEmberSpa`<br>Hot springs go hand-in-hand with<br>volcanoes.<br><br>The EMBER SPA here, well,<br>I made it years ago.<br><br>I hewed the pool right out of a<br>gigantic boulder by hand.<br><br>I was using this at the time.<br>I suppose I can part with it.
4. Don · `ITEM_HM06`
5. Activer · `FLAG_GOT_HM06`
6. Texte · `ExplainHM06`<br>That shatters boulders as if they<br>were made of crackers.

**[AlreadyGotHM06](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_KindleRoad_EmberSpa/scripts.inc#L39)**

1. Texte · `ExplainHM06`<br>That shatters boulders as if they<br>were made of crackers.

**[SpaHeal](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_KindleRoad_EmberSpa/scripts.inc#L44)**

1. `fadescreen FADE_TO_WHITE`
2. `special HealPlayerParty`
3. `fadescreen FADE_FROM_WHITE`
4. Texte · `WaterExquisiteFullyRefreshed`<br>The water is perfectly warm.<br>It feels exquisite…<br><br>{PLAYER} and the POKéMON were<br>fully refreshed!
5. État · `VAR_TEMP_1, 1`

## OneIsland_PokemonCenter_2F

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_PokemonCenter_2F/map.json)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 6, 2 | `CABLE_CLUB_RECEPTIONIST` | `FACE_DOWN` | `Common_EventScript_UnionRoomAttendant` | `0` |
| 2, 2 | `CABLE_CLUB_RECEPTIONIST` | `FACE_DOWN` | `Common_EventScript_WirelessClubAttendant` | `0` |
| 10, 2 | `CABLE_CLUB_RECEPTIONIST` | `FACE_DOWN` | `Common_EventScript_DirectCornerAttendant` | `0` |
| 1, 2 | `MG_DELIVERYMAN` | `FACE_DOWN` | `CableClub_EventScript_MysteryGiftMan` | `FLAG_HIDE_MG_DELIVERYMEN` |

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_PokemonCenter_2F/scripts.inc#L1)**

1. `map_script MAP_SCRIPT_ON_FRAME_TABLE, CableClub_OnFrame`
2. `map_script MAP_SCRIPT_ON_WARP_INTO_MAP_TABLE, CableClub_OnWarp`
3. `map_script MAP_SCRIPT_ON_LOAD, CableClub_OnLoad`
4. `map_script MAP_SCRIPT_ON_TRANSITION, CableClub_OnTransition`

**[Colosseum](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_PokemonCenter_2F/scripts.inc#L9)**

1. Appeler · `CableClub_EventScript_Colosseum`

**[TradeCenter](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_PokemonCenter_2F/scripts.inc#L13)**

1. Appeler · `CableClub_EventScript_TradeCenter`

**[RecordCorner](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/OneIsland_PokemonCenter_2F/scripts.inc#L17)**

1. Appeler · `CableClub_EventScript_RecordCorner`

## MtEmber_RubyPath_B2F_Stairs

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/MtEmber_RubyPath_B2F_Stairs/map.json)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 4, 3 | `ROCK_SMASH_ROCK` | `LOOK_AROUND` | `RockSmash` | `FLAG_TEMP_12` |
| 6, 2 | `ROCK_SMASH_ROCK` | `LOOK_AROUND` | `RockSmash` | `FLAG_TEMP_13` |

## MtEmber_RubyPath_B1F_Stairs

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/MtEmber_RubyPath_B1F_Stairs/map.json)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 4, 2 | `ROCK_SMASH_ROCK` | `LOOK_AROUND` | `RockSmash` | `FLAG_TEMP_12` |

## MtEmber_Summit

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/MtEmber_Summit/map.json)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 9, 6 | `MOLTRES` | `FACE_DOWN` | `Moltres` | `FLAG_HIDE_MOLTRES` |
| 10, 12 | `PUSHABLE_BOULDER` | `LOOK_AROUND` | `StrengthBoulder` | `0` |
| 9, 12 | `PUSHABLE_BOULDER` | `LOOK_AROUND` | `StrengthBoulder` | `0` |
| 8, 11 | `PUSHABLE_BOULDER` | `LOOK_AROUND` | `StrengthBoulder` | `0` |
| 8, 10 | `PUSHABLE_BOULDER` | `LOOK_AROUND` | `StrengthBoulder` | `0` |

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/MtEmber_Summit/scripts.inc#L1)**

1. `map_script MAP_SCRIPT_ON_TRANSITION, MtEmber_Summit_OnTransition`
2. `map_script MAP_SCRIPT_ON_RESUME, MtEmber_Summit_OnResume`

**[OnResume](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/MtEmber_Summit/scripts.inc#L6)**

1. `call_if_set FLAG_SYS_SPECIAL_WILD_BATTLE, TryRemoveMoltres`

**[TryRemoveMoltres](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/MtEmber_Summit/scripts.inc#L10)**

1. `specialvar VAR_RESULT, GetBattleOutcome`
2. `goto_if_ne VAR_RESULT, B_OUTCOME_CAUGHT, EventScript_Return`
3. Retirer · `VAR_LAST_TALKED`

**[OnTransition](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/MtEmber_Summit/scripts.inc#L16)**

1. `call_if_unset FLAG_FOUGHT_MOLTRES, ShowMoltres`

**[ShowMoltres](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/MtEmber_Summit/scripts.inc#L20)**

1. Désactiver · `FLAG_HIDE_MOLTRES`

**[Moltres](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/MtEmber_Summit/scripts.inc#L24)**

1. `goto_if_questlog EventScript_ReleaseEnd`
2. `special QuestLog_CutRecording`
3. Se tourner vers le joueur
4. Rencontre · `SPECIES_MOLTRES, 50`
5. `playmoncry SPECIES_MOLTRES, CRY_MODE_ENCOUNTER`
6. `message Text_Gyaoo`
7. Pause · `10`
8. `playbgm MUS_ENCOUNTER_GYM_LEADER, 0`
9. `waitbuttonpress`
10. Activer · `FLAG_SYS_SPECIAL_WILD_BATTLE`
11. `special StartLegendaryBattle`
12. Désactiver · `FLAG_SYS_SPECIAL_WILD_BATTLE`
13. `specialvar VAR_RESULT, GetBattleOutcome`
14. `goto_if_eq VAR_RESULT, B_OUTCOME_WON, DefeatedMoltres`
15. `goto_if_eq VAR_RESULT, B_OUTCOME_RAN, RanFromMoltres`
16. `goto_if_eq VAR_RESULT, B_OUTCOME_PLAYER_TELEPORTED, RanFromMoltres`
17. Activer · `FLAG_FOUGHT_MOLTRES`

**[DefeatedMoltres](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/MtEmber_Summit/scripts.inc#L50)**

1. Activer · `FLAG_FOUGHT_MOLTRES`
2. Rejoindre · `EventScript_RemoveStaticMon`

**[RanFromMoltres](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/MtEmber_Summit/scripts.inc#L55)**

1. État · `VAR_0x8004, SPECIES_MOLTRES`
2. Rejoindre · `EventScript_MonFlewAway`

## MtEmber_RubyPath_1F

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/MtEmber_RubyPath_1F/map.json)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 18, 11 | `ROCK_SMASH_ROCK` | `LOOK_AROUND` | `RockSmash` | `FLAG_TEMP_12` |
| 23, 16 | `ROCK_SMASH_ROCK` | `LOOK_AROUND` | `RockSmash` | `FLAG_TEMP_13` |
| 20, 12 | `ROCK_SMASH_ROCK` | `LOOK_AROUND` | `RockSmash` | `FLAG_TEMP_14` |
| 19, 7 | `ROCK_SMASH_ROCK` | `LOOK_AROUND` | `RockSmash` | `FLAG_TEMP_15` |
| 21, 15 | `ROCK_SMASH_ROCK` | `LOOK_AROUND` | `RockSmash` | `FLAG_TEMP_16` |

## MtEmber_RubyPath_B1F

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/MtEmber_RubyPath_B1F/map.json)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 1, 8 | `ROCK_SMASH_ROCK` | `LOOK_AROUND` | `RockSmash` | `FLAG_TEMP_12` |
| 1, 11 | `ROCK_SMASH_ROCK` | `LOOK_AROUND` | `RockSmash` | `FLAG_TEMP_13` |
| 3, 12 | `ROCK_SMASH_ROCK` | `LOOK_AROUND` | `RockSmash` | `FLAG_TEMP_14` |
| 5, 14 | `ROCK_SMASH_ROCK` | `LOOK_AROUND` | `RockSmash` | `FLAG_TEMP_15` |

## MtEmber_RubyPath_B2F

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/MtEmber_RubyPath_B2F/map.json)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 9, 3 | `PUSHABLE_BOULDER` | `LOOK_AROUND` | `StrengthBoulder` | `0` |
| 12, 5 | `PUSHABLE_BOULDER` | `LOOK_AROUND` | `StrengthBoulder` | `0` |
| 12, 2 | `PUSHABLE_BOULDER` | `LOOK_AROUND` | `StrengthBoulder` | `0` |
| 4, 8 | `ROCK_SMASH_ROCK` | `LOOK_AROUND` | `RockSmash` | `FLAG_TEMP_12` |
| 1, 8 | `ROCK_SMASH_ROCK` | `LOOK_AROUND` | `RockSmash` | `FLAG_TEMP_13` |
| 4, 5 | `ROCK_SMASH_ROCK` | `LOOK_AROUND` | `RockSmash` | `FLAG_TEMP_14` |
| 5, 5 | `ROCK_SMASH_ROCK` | `LOOK_AROUND` | `RockSmash` | `FLAG_TEMP_15` |

## MtEmber_SummitPath_2F

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/MtEmber_SummitPath_2F/map.json)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 40, 7 | `ROCK_SMASH_ROCK` | `LOOK_AROUND` | `RockSmash` | `FLAG_TEMP_12` |
| 33, 5 | `ROCK_SMASH_ROCK` | `LOOK_AROUND` | `RockSmash` | `FLAG_TEMP_13` |
| 15, 19 | `ROCK_SMASH_ROCK` | `LOOK_AROUND` | `RockSmash` | `FLAG_TEMP_14` |
| 13, 23 | `ROCK_SMASH_ROCK` | `LOOK_AROUND` | `RockSmash` | `FLAG_TEMP_15` |
| 13, 21 | `ROCK_SMASH_ROCK` | `LOOK_AROUND` | `RockSmash` | `FLAG_TEMP_16` |
| 7, 38 | `ROCK_SMASH_ROCK` | `LOOK_AROUND` | `RockSmash` | `FLAG_TEMP_17` |
| 9, 35 | `ROCK_SMASH_ROCK` | `LOOK_AROUND` | `RockSmash` | `FLAG_TEMP_18` |
| 7, 34 | `ROCK_SMASH_ROCK` | `LOOK_AROUND` | `RockSmash` | `FLAG_TEMP_19` |
| 15, 26 | `ROCK_SMASH_ROCK` | `LOOK_AROUND` | `RockSmash` | `FLAG_TEMP_1A` |

## MtEmber_RubyPath_B4F

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/MtEmber_RubyPath_B4F/map.json)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 3, 7 | `sign` | `—` | `BrailleABC` | `—` |
| 4, 7 | `sign` | `—` | `BrailleABC` | `—` |
| 5, 7 | `sign` | `—` | `BrailleABC` | `—` |
| 4, 9 | `sign` | `—` | `BrailleGHI` | `—` |
| 3, 9 | `sign` | `—` | `BrailleGHI` | `—` |
| 5, 9 | `sign` | `—` | `BrailleGHI` | `—` |
| 3, 11 | `sign` | `—` | `BrailleMNO` | `—` |
| 4, 11 | `sign` | `—` | `BrailleMNO` | `—` |
| 5, 11 | `sign` | `—` | `BrailleMNO` | `—` |
| 3, 13 | `sign` | `—` | `BrailleTUV` | `—` |
| 4, 13 | `sign` | `—` | `BrailleTUV` | `—` |
| 5, 13 | `sign` | `—` | `BrailleTUV` | `—` |
| 7, 7 | `sign` | `—` | `BrailleDEF` | `—` |
| 8, 7 | `sign` | `—` | `BrailleDEF` | `—` |
| 9, 7 | `sign` | `—` | `BrailleDEF` | `—` |
| 7, 9 | `sign` | `—` | `BrailleJKL` | `—` |
| 8, 9 | `sign` | `—` | `BrailleJKL` | `—` |
| 9, 9 | `sign` | `—` | `BrailleJKL` | `—` |
| 7, 11 | `sign` | `—` | `BraillePQRS` | `—` |
| 11, 7 | `sign` | `—` | `BraillePeriod` | `—` |
| 11, 9 | `sign` | `—` | `BrailleComma` | `—` |
| 8, 11 | `sign` | `—` | `BraillePQRS` | `—` |
| 9, 11 | `sign` | `—` | `BraillePQRS` | `—` |
| 7, 13 | `sign` | `—` | `BrailleWXYZ` | `—` |
| 9, 13 | `sign` | `—` | `BrailleWXYZ` | `—` |
| 8, 13 | `sign` | `—` | `BrailleWXYZ` | `—` |

**[BrailleABC](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/MtEmber_RubyPath_B4F/scripts.inc#L4)**

1. `braillemessage Braille_Text_ABC`
2. Texte · `Braille_Text_ABC`<br>ABC
3. `waitbuttonpress`

**[BrailleGHI](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/MtEmber_RubyPath_B4F/scripts.inc#L11)**

1. `braillemessage Braille_Text_GHI`
2. Texte · `Braille_Text_GHI`<br>GHI
3. `waitbuttonpress`

**[BrailleMNO](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/MtEmber_RubyPath_B4F/scripts.inc#L18)**

1. `braillemessage Braille_Text_MNO`
2. Texte · `Braille_Text_MNO`<br>MNO
3. `waitbuttonpress`

**[BrailleTUV](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/MtEmber_RubyPath_B4F/scripts.inc#L25)**

1. `braillemessage Braille_Text_TUV`
2. Texte · `Braille_Text_TUV`<br>TUV
3. `waitbuttonpress`

**[BrailleDEF](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/MtEmber_RubyPath_B4F/scripts.inc#L32)**

1. `braillemessage Braille_Text_DEF`
2. Texte · `Braille_Text_DEF`<br>DEF
3. `waitbuttonpress`

**[BrailleJKL](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/MtEmber_RubyPath_B4F/scripts.inc#L39)**

1. `braillemessage Braille_Text_JKL`
2. Texte · `Braille_Text_JKL`<br>JKL
3. `waitbuttonpress`

**[BraillePQRS](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/MtEmber_RubyPath_B4F/scripts.inc#L46)**

1. `braillemessage Braille_Text_PQRS`
2. Texte · `Braille_Text_PQRS`<br>PQRS
3. `waitbuttonpress`

**[BrailleWXYZ](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/MtEmber_RubyPath_B4F/scripts.inc#L53)**

1. `braillemessage Braille_Text_WXYZ`
2. Texte · `Braille_Text_WXYZ`<br>WXYZ
3. `waitbuttonpress`

**[BraillePeriod](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/MtEmber_RubyPath_B4F/scripts.inc#L60)**

1. `braillemessage Braille_Text_Period`
2. Texte · `Braille_Text_Period`<br>.
3. `waitbuttonpress`

**[BrailleComma](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/MtEmber_RubyPath_B4F/scripts.inc#L67)**

1. `braillemessage Braille_Text_Comma`
2. Texte · `Braille_Text_Comma`<br>,
3. `waitbuttonpress`

## TwoIsland_PokemonCenter_2F

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland_PokemonCenter_2F/map.json)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 6, 2 | `CABLE_CLUB_RECEPTIONIST` | `FACE_DOWN` | `Common_EventScript_UnionRoomAttendant` | `0` |
| 2, 2 | `CABLE_CLUB_RECEPTIONIST` | `FACE_DOWN` | `Common_EventScript_WirelessClubAttendant` | `0` |
| 10, 2 | `CABLE_CLUB_RECEPTIONIST` | `FACE_DOWN` | `Common_EventScript_DirectCornerAttendant` | `0` |
| 1, 2 | `MG_DELIVERYMAN` | `FACE_DOWN` | `CableClub_EventScript_MysteryGiftMan` | `FLAG_HIDE_MG_DELIVERYMEN` |

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland_PokemonCenter_2F/scripts.inc#L1)**

1. `map_script MAP_SCRIPT_ON_FRAME_TABLE, CableClub_OnFrame`
2. `map_script MAP_SCRIPT_ON_WARP_INTO_MAP_TABLE, CableClub_OnWarp`
3. `map_script MAP_SCRIPT_ON_LOAD, CableClub_OnLoad`
4. `map_script MAP_SCRIPT_ON_TRANSITION, CableClub_OnTransition`

**[Colosseum](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland_PokemonCenter_2F/scripts.inc#L9)**

1. Appeler · `CableClub_EventScript_Colosseum`

**[TradeCenter](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland_PokemonCenter_2F/scripts.inc#L13)**

1. Appeler · `CableClub_EventScript_TradeCenter`

**[RecordCorner](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland_PokemonCenter_2F/scripts.inc#L17)**

1. Appeler · `CableClub_EventScript_RecordCorner`

## TwoIsland_PokemonCenter_1F

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland_PokemonCenter_1F/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland_PokemonCenter_1F/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 7, 2 | `TWO_ISLAND_NURSE` | `FACE_DOWN` | `Nurse` | `0` |
| 11, 5 | `GBA_KID` | `FACE_DOWN` | `GBAKid` | `0` |
| 4, 4 | `BUG_CATCHER` | `WANDER_LEFT_AND_RIGHT (1, 1)` | `BugCatcher` | `0` |

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland_PokemonCenter_1F/scripts.inc#L1)**

1. `map_script MAP_SCRIPT_ON_TRANSITION, TwoIsland_PokemonCenter_1F_OnTransition`
2. `map_script MAP_SCRIPT_ON_RESUME, CableClub_OnResume`

**[OnTransition](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland_PokemonCenter_1F/scripts.inc#L6)**

1. `setrespawn HEAL_LOCATION_TWO_ISLAND`

**[Nurse](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland_PokemonCenter_1F/scripts.inc#L10)**

1. Se tourner vers le joueur
2. Appeler · `EventScript_PkmnCenterNurse`

**[GBAKid](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland_PokemonCenter_1F/scripts.inc#L17)**

1. Texte · `HaveYouVisitedGameCorner`<br>Have you visited the GAME CORNER<br>already?<br><br>It's no good to go alone.<br>You have to take a friend along.

**[BugCatcher](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland_PokemonCenter_1F/scripts.inc#L21)**

1. Texte · `OldLadyLivesOutOnCape`<br>Not many people live on<br>TWO ISLAND.<br><br>There is this old lady who lives<br>out on the cape.<br><br>She's been there since I don't know<br>when.

## TwoIsland_House

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland_House/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland_House/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 7, 5 | `FAT_MAN` | `FACE_DOWN` | `MoveManiac` | `0` |

**[MoveManiac](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland_House/scripts.inc#L9)**

1. `goto_if_questlog EventScript_ReleaseEnd`
2. `special QuestLog_CutRecording`
3. Se tourner vers le joueur
4. Désactiver · `HAS_BIG_MUSHROOM`
5. Désactiver · `HAS_TINY_MUSHROOMS`
6. Désactiver · `HAS_BOTH_MUSHROOMS`
7. `goto_if_set CHECKED_MUSHROOMS, CheckPlayerHasMushrooms`
8. Texte · `TeachMonMoveForMushroom`<br>I'm the POKéMON MOVE MANIAC.<br><br>I know every single move that<br>POKéMON learn growing up.<br><br>I'm also a mushroom maniac.<br><br>Bring me two TINYMUSHROOMS,<br>or one BIG MUSHROOM.<br><br>If you do that for me, I'll teach<br>a move to one POKéMON.
9. Activer · `CHECKED_MUSHROOMS`
10. Rejoindre · `CheckPlayerHasMushrooms`

**[CheckPlayerHasMushrooms](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland_House/scripts.inc#L23)**

1. `checkitem ITEM_BIG_MUSHROOM`
2. `call_if_eq VAR_RESULT, TRUE, SetHasBigMushroom`
3. `checkitem ITEM_TINY_MUSHROOM, 2`
4. `call_if_eq VAR_RESULT, TRUE, SetHasTinyMushrooms`
5. `goto_if_set HAS_BIG_MUSHROOM, CheckAlsoHasTinyMushrooms`
6. `goto_if_set HAS_TINY_MUSHROOMS, CheckAlsoHasBigMushroom`
7. Rejoindre · `EndTutorMove`

**[CheckAlsoHasTinyMushrooms](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland_House/scripts.inc#L33)**

1. `call_if_set HAS_TINY_MUSHROOMS, SetHasBothMushrooms`
2. Rejoindre · `AskTutorMon`

**[CheckAlsoHasBigMushroom](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland_House/scripts.inc#L38)**

1. `call_if_set HAS_BIG_MUSHROOM, SetHasBothMushrooms`
2. Rejoindre · `AskTutorMon`

**[AskTutorMon](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland_House/scripts.inc#L43)**

1. `msgbox WantMeToTeachMove, MSGBOX_YESNO`
2. Texte · `WantMeToTeachMove`<br>Sniff, sniff…<br>Hm! You smell of MUSHROOMS!<br><br>Do you want me to teach a move<br>to a POKéMON of yours?
3. `goto_if_eq VAR_RESULT, NO, EndTutorMove`
4. Rejoindre · `ChooseMonToTutor`

**[ChooseMonToTutor](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland_House/scripts.inc#L49)**

1. Texte · `TutorWhichMon`<br>Which POKéMON needs tutoring?
2. `special ChooseMonForMoveRelearner`
3. `goto_if_ge VAR_0x8004, PARTY_SIZE, EndTutorMove`
4. `special IsSelectedMonEgg`
5. `goto_if_eq VAR_RESULT, TRUE, CantTutorEgg`
6. `goto_if_eq VAR_0x8005, 0, NoMoveToTutorMon`
7. Rejoindre · `ChooseMoveToTeach`

**[ChooseMoveToTeach](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland_House/scripts.inc#L60)**

1. Texte · `TeachWhichMove`<br>Which move should I teach?
2. `special TeachMoveRelearnerMove`
3. `goto_if_eq VAR_0x8004, 0, ChooseMonToTutor`
4. `goto_if_set HAS_BOTH_MUSHROOMS, ChooseMushroom`
5. `goto_if_set HAS_BIG_MUSHROOM, GiveBigMushroom`
6. `goto_if_set HAS_TINY_MUSHROOMS, GiveTinyMushrooms`

**[GiveBigMushroom](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland_House/scripts.inc#L70)**

1. Retrait · `ITEM_BIG_MUSHROOM`
2. Texte · `HandedOverOneBigMushroom`<br>{PLAYER} handed over one<br>BIG MUSHROOM in exchange.
3. Appeler · `EventScript_RestorePrevTextColor`
4. Rejoindre · `EndTutorMove`

**[GiveTinyMushrooms](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland_House/scripts.inc#L78)**

1. Retrait · `ITEM_TINY_MUSHROOM, 2`
2. Texte · `HandedOverTwoTinyMushrooms`<br>{PLAYER} handed over two<br>TINYMUSHROOMS in exchange.
3. Appeler · `EventScript_RestorePrevTextColor`
4. Rejoindre · `EndTutorMove`

**[ChooseMushroom](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland_House/scripts.inc#L86)**

1. Texte · `IllNeedMushroomOrTwo`<br>Then, I'll need a MUSHROOM or two.<br>What are you going to give me?
2. `multichoice 0, 0, MULTICHOICE_MUSHROOMS, TRUE`
3. `switch VAR_RESULT`
4. `case 0, GiveTinyMushrooms`
5. `case 1, GiveBigMushroom`

**[NoMoveToTutorMon](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland_House/scripts.inc#L95)**

1. Texte · `NoMoveICanTeachThatMon`<br>Sorry…<br><br>It doesn't appear as if I have a<br>move I can teach that POKéMON.
2. Rejoindre · `ChooseMonToTutor`

**[CantTutorEgg](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland_House/scripts.inc#L100)**

1. Texte · `CantTeachAnEgg`<br>Hunh? There isn't a single move<br>that I can teach an EGG.
2. Rejoindre · `ChooseMonToTutor`

**[EndTutorMove](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland_House/scripts.inc#L105)**

1. Texte · `NeedMushroomOrTwoToLearnMove`<br>If your POKéMON need to learn a<br>move, I need a MUSHROOM or two.

**[SetHasBigMushroom](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland_House/scripts.inc#L110)**

1. Activer · `HAS_BIG_MUSHROOM`

**[SetHasTinyMushrooms](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland_House/scripts.inc#L114)**

1. Activer · `HAS_TINY_MUSHROOMS`

**[SetHasBothMushrooms](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland_House/scripts.inc#L118)**

1. Activer · `HAS_BOTH_MUSHROOMS`

## TwoIsland_CapeBrink_House

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland_CapeBrink_House/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland_CapeBrink_House/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 4, 4 | `CAPE_BRINK_TUTOR` | `FACE_DOWN` | `StarterTutor` | `0` |

**[StarterTutor](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/move_tutors.inc#L402)**

1. `goto_if_questlog EventScript_ReleaseEnd`
2. `special QuestLog_CutRecording`
3. Se tourner vers le joueur
4. `goto_if_set FLAG_LEARNED_ALL_MOVES_AT_CAPE_BRINK, CapeBrinkTutor_EventScript_TaughtAllMoves`
5. `goto_if_set FLAG_TEMP_2, CapeBrinkTutor_EventScript_MoveJustTaught`
6. `bufferleadmonspeciesname STR_VAR_1`
7. Texte · `UltimateMoveThatMon`<br>I perfected the ultimate move of<br>its type…<br><br>But will no one take it for<br>future use?<br><br>…Hm? Hmmm!<br><br>Y-you…<br>Th-that {STR_VAR_1}…
8. `specialvar VAR_RESULT, CapeBrinkGetMoveToTeachLeadPokemon`
9. `goto_if_eq VAR_RESULT, FALSE, CapeBrinkTutor_EventScript_NoLeadStarter`
10. `copyvar VAR_0x8009, VAR_0x8005`
11. `call_if_eq VAR_FACING, DIR_NORTH, CapeBrinkTutor_EventScript_JumpInPlaceDown`
12. `call_if_eq VAR_FACING, DIR_SOUTH, CapeBrinkTutor_EventScript_JumpInPlaceUp`
13. `call_if_eq VAR_FACING, DIR_EAST, CapeBrinkTutor_EventScript_JumpInPlaceLeft`
14. `call_if_eq VAR_FACING, DIR_WEST, CapeBrinkTutor_EventScript_JumpInPlaceRight`
15. `msgbox Text_AllowMeToTeachMonUltimateMove, MSGBOX_YESNO`
16. Texte · `AllowMeToTeachMonUltimateMove`<br>Oh! This is the one!<br>This is the POKéMON!<br><br>This {STR_VAR_1} is worthy of<br>learning my ultimate move!<br><br>Will you allow it?<br><br>Will you allow your {STR_VAR_1} to<br>learn my {STR_VAR_2}?
17. `goto_if_eq VAR_RESULT, NO, CapeBrinkTutor_EventScript_DeclineMove`
18. Appeler · `EventScript_CanOnlyBeLearnedOnce`
19. `goto_if_eq VAR_RESULT, NO, CapeBrinkTutor_EventScript_DeclineMove`
20. Texte · `LetMeConferUltimateMove`<br>You will allow it?<br><br>Then, let me confer my ultimate<br>{STR_VAR_2} on your {STR_VAR_1}.<br><br>Ggggrah-awooo!
21. Fermer la boîte
22. `fadescreen FADE_TO_BLACK`
23. Rejoindre · `CapeBrinkTutor_EventScript_ChooseMon`

**[CapeBrinkTutor_EventScript_FadeTaughtMove](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/move_tutors.inc#L428)**

1. `fadescreen FADE_FROM_BLACK`
2. Rejoindre · `CapeBrinkTutor_EventScript_TaughtMove`

**[CapeBrinkTutor_EventScript_MoveJustTaught](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/move_tutors.inc#L433)**

1. Texte · `MakeBestUseOfMove`<br>I implore you to make the best<br>use of that move and gain power!

**[CapeBrinkTutor_EventScript_TaughtAllMoves](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/move_tutors.inc#L438)**

1. Texte · `FeelRejuvenated`<br>After I passed on my knowledge to<br>you, I felt so much relief.<br><br>In fact, I feel rejuvenated,<br>as if I were younger again!

**[CapeBrinkTutor_EventScript_TaughtMove](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/move_tutors.inc#L443)**

1. `copyvar VAR_0x8005, VAR_0x8009`
2. `specialvar VAR_RESULT, HasLearnedAllMovesFromCapeBrinkTutor`
3. `goto_if_eq VAR_RESULT, TRUE, CapeBrinkTutor_EventScript_LearnedAllMoves`
4. Texte · `TaughtMove`<br>Gasp, gasp, gasp…<br><br>I didn't think I could teach that<br>move while I still lived…
5. Activer · `FLAG_TEMP_2`

**[CapeBrinkTutor_EventScript_LearnedAllMoves](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/move_tutors.inc#L452)**

1. Texte · `PassedOnEverythingIKnow`<br>Gasp, gasp, gasp…<br><br>I have no regrets now.<br>I've passed on everything I know.<br><br>Now I can live out my life knowing<br>my work is done.
2. Activer · `FLAG_LEARNED_ALL_MOVES_AT_CAPE_BRINK`

**[CapeBrinkTutor_EventScript_ChooseMon](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/move_tutors.inc#L458)**

1. Appeler · `EventScript_ChooseMoveTutorMon`
2. `goto_if_eq VAR_RESULT, FALSE, CapeBrinkTutor_EventScript_DeclineMove`
3. Rejoindre · `CapeBrinkTutor_EventScript_TaughtMove`

**[CapeBrinkTutor_EventScript_JumpInPlaceDown](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/move_tutors.inc#L464)**

1. **CAPE_BRINK_TUTOR** · saut sur place ↓
2. Attendre la fin des mouvements

**[CapeBrinkTutor_EventScript_JumpInPlaceUp](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/move_tutors.inc#L469)**

1. **CAPE_BRINK_TUTOR** · saut sur place ↑
2. Attendre la fin des mouvements

**[CapeBrinkTutor_EventScript_JumpInPlaceLeft](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/move_tutors.inc#L474)**

1. **CAPE_BRINK_TUTOR** · saut sur place ←
2. Attendre la fin des mouvements

**[CapeBrinkTutor_EventScript_JumpInPlaceRight](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/move_tutors.inc#L479)**

1. **CAPE_BRINK_TUTOR** · saut sur place →
2. Attendre la fin des mouvements

**[CapeBrinkTutor_EventScript_DeclineMove](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/move_tutors.inc#L484)**

1. Texte · `YouRejectIt`<br>Gaah! You reject it?<br>No, I won't be dissuaded!

**[CapeBrinkTutor_EventScript_NoLeadStarter](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/move_tutors.inc#L489)**

1. Texte · `JustMistaken`<br>…No…<br>I was just mistaken.

## TwoIsland_Harbor

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland_Harbor/map.json)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 8, 9 | `SEAGALLOP` | `FACE_DOWN` | `0x0` | `0` |
| 8, 6 | `SAILOR` | `FACE_UP` | `Sailor` | `0` |

**[Sailor](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TwoIsland_Harbor/scripts.inc#L4)**

1. Se tourner vers le joueur
2. Texte · `WhereDoYouWantToSail`<br>Ahoy, there!<br>Where do you want to sail?
3. État · `VAR_0x8004, SEAGALLOP_TWO_ISLAND`
4. Rejoindre · `EventScript_ChooseDestFromTwoIsland`

## ThreeIsland_PokemonCenter_1F

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_PokemonCenter_1F/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_PokemonCenter_1F/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 7, 2 | `THREE_ISLAND_NURSE` | `FACE_DOWN` | `Nurse` | `0` |
| 12, 2 | `ROCKER` | `FACE_DOWN` | `Rocker` | `0` |
| 3, 4 | `LASS` | `WANDER_LEFT_AND_RIGHT (1, 1)` | `Lass` | `0` |
| 11, 5 | `SAILOR` | `FACE_DOWN` | `Sailor` | `0` |

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_PokemonCenter_1F/scripts.inc#L1)**

1. `map_script MAP_SCRIPT_ON_TRANSITION, ThreeIsland_PokemonCenter_1F_OnTransition`
2. `map_script MAP_SCRIPT_ON_RESUME, CableClub_OnResume`

**[OnTransition](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_PokemonCenter_1F/scripts.inc#L6)**

1. `setrespawn HEAL_LOCATION_THREE_ISLAND`

**[Nurse](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_PokemonCenter_1F/scripts.inc#L10)**

1. Se tourner vers le joueur
2. Appeler · `EventScript_PkmnCenterNurse`

**[Sailor](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_PokemonCenter_1F/scripts.inc#L17)**

1. Texte · `ImpossibleToSurfBetweenIslands`<br>It's impossible to SURF between the<br>islands around these parts.<br><br>The tides are too fast and<br>treacherous.

**[Lass](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_PokemonCenter_1F/scripts.inc#L21)**

1. Texte · `AlwaysBerriesInBerryForest`<br>Let's crush BERRIES!<br>…That'd be wasting BERRIES?<br><br>You can always find some BERRIES<br>on the ground in BERRY FOREST.

**[Rocker](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_PokemonCenter_1F/scripts.inc#L25)**

1. Texte · `PCNetworkCanLinkWithKanto`<br>Hey, did you hear the news?<br><br>The PC network here can now link<br>with PCs in KANTO.<br><br>I don't know how that came about,<br>but it's fantastic!

## ThreeIsland_PokemonCenter_2F

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_PokemonCenter_2F/map.json)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 6, 2 | `CABLE_CLUB_RECEPTIONIST` | `FACE_DOWN` | `Common_EventScript_UnionRoomAttendant` | `0` |
| 2, 2 | `CABLE_CLUB_RECEPTIONIST` | `FACE_DOWN` | `Common_EventScript_WirelessClubAttendant` | `0` |
| 10, 2 | `CABLE_CLUB_RECEPTIONIST` | `FACE_DOWN` | `Common_EventScript_DirectCornerAttendant` | `0` |
| 1, 2 | `MG_DELIVERYMAN` | `FACE_DOWN` | `CableClub_EventScript_MysteryGiftMan` | `FLAG_HIDE_MG_DELIVERYMEN` |

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_PokemonCenter_2F/scripts.inc#L1)**

1. `map_script MAP_SCRIPT_ON_FRAME_TABLE, CableClub_OnFrame`
2. `map_script MAP_SCRIPT_ON_WARP_INTO_MAP_TABLE, CableClub_OnWarp`
3. `map_script MAP_SCRIPT_ON_LOAD, CableClub_OnLoad`
4. `map_script MAP_SCRIPT_ON_TRANSITION, CableClub_OnTransition`

**[Colosseum](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_PokemonCenter_2F/scripts.inc#L9)**

1. Appeler · `CableClub_EventScript_Colosseum`

**[TradeCenter](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_PokemonCenter_2F/scripts.inc#L13)**

1. Appeler · `CableClub_EventScript_TradeCenter`

**[RecordCorner](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_PokemonCenter_2F/scripts.inc#L17)**

1. Appeler · `CableClub_EventScript_RecordCorner`

## ThreeIsland_House3

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_House3/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_House3/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 8, 2 | `BEAUTY` | `FACE_UP` | `Beauty` | `0` |

**[Beauty](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_House3/scripts.inc#L4)**

1. Texte · `WantedToLiveSomewhereQuiet`<br>I bought this house because I<br>wanted to live somewhere quiet.<br><br>Today, I think I'll go out fishing.

## ThreeIsland_House4

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_House4/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_House4/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 7, 4 | `BALDING_MAN` | `FACE_LEFT` | `BaldingMan` | `0` |
| 6, 3 | `LITTLE_BOY` | `WANDER_AROUND (2, 1)` | `LittleBoy` | `0` |

**[BaldingMan](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_House4/scripts.inc#L4)**

1. Texte · `GhostsInBerryForest`<br>You must never, ever go out to<br>the BERRY FOREST alone.<br><br>Why?<br>There are ghosts there.

**[LittleBoy](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_House4/scripts.inc#L8)**

1. Texte · `PapaKeepsLyingToMe`<br>Papa keeps lying to me, and won't<br>let me go out and play!

## ThreeIsland_DunsparceTunnel

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_DunsparceTunnel/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_DunsparceTunnel/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 23, 2 | `PROSPECTOR` | `FACE_DOWN` | `Prospector` | `0` |

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_DunsparceTunnel/scripts.inc#L1)**

1. `map_script MAP_SCRIPT_ON_TRANSITION, ThreeIsland_DunsparceTunnel_OnTransition`

**[OnTransition](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_DunsparceTunnel/scripts.inc#L5)**

1. `setworldmapflag FLAG_WORLD_MAP_THREE_ISLAND_DUNSPARCE_TUNNEL`
2. `specialvar VAR_RESULT, IsNationalPokedexEnabled`
3. `copyvar VAR_0x8008, VAR_RESULT`
4. `call_if_eq VAR_0x8008, TRUE, SetLayoutDugOut`
5. `call_if_eq VAR_0x8008, FALSE, MoveProspectorToWall`

**[SetLayoutDugOut](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_DunsparceTunnel/scripts.inc#L13)**

1. `setmaplayoutindex LAYOUT_THREE_ISLAND_DUNSPARCE_TUNNEL_DUG_OUT`

**[MoveProspectorToWall](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_DunsparceTunnel/scripts.inc#L17)**

1. Placer · `PROSPECTOR, 6, 3`
2. Posture · `PROSPECTOR, MOVEMENT_TYPE_FACE_RIGHT`

**[Prospector](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_DunsparceTunnel/scripts.inc#L22)**

1. Se tourner vers le joueur
2. `goto_if_set FLAG_GOT_NUGGET_FROM_DUNSPARCE_TUNNEL, ProspectorAlreadyGaveNugget`
3. `specialvar VAR_RESULT, IsNationalPokedexEnabled`
4. `goto_if_eq VAR_RESULT, TRUE, ProspectorStruckGold`
5. Texte · `ProspectingForGold`<br>Hey, there!<br>How's it going?<br><br>What am I doing here, you ask?<br>Why, I'm prospecting for gold!<br><br>When I strike it rich, I'm buying<br>a house in KANTO.
6. Fermer la boîte
7. **PROSPECTOR** · orientation initiale
8. Attendre la fin des mouvements

**[ProspectorStruckGold](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_DunsparceTunnel/scripts.inc#L35)**

1. Texte · `StruckGoldThisIsForYou`<br>Hey, there! How's it going?<br>Did you hear? I've struck gold!<br><br>You remembered that I was<br>prospecting, didn't you?<br><br>You can't begin to imagine just<br>how happy I am.<br><br>So, I'll show you!<br>This is for you!
2. Don · `ITEM_NUGGET`
3. `goto_if_eq VAR_RESULT, FALSE, NoRoomForNugget`
4. Activer · `FLAG_GOT_NUGGET_FROM_DUNSPARCE_TUNNEL`
5. Rejoindre · `ProspectorAlreadyGaveNugget`

**[NoRoomForNugget](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_DunsparceTunnel/scripts.inc#L43)**

1. Texte · `WhoopsBagCrammedFull`<br>Whoops, your BAG is crammed full!<br>I'll give this to you later.

**[ProspectorAlreadyGaveNugget](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_DunsparceTunnel/scripts.inc#L48)**

1. Texte · `ThatsANugget`<br>That's a NUGGET!<br><br>I can't give you any nuggets of<br>wisdom, so that'll have to do!

## ThreeIsland_House5

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_House5/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_House5/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 2, 5 | `LITTLE_GIRL` | `WANDER_AROUND (1, 1)` | `LittleGirl` | `0` |

**[LittleGirl](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_House5/scripts.inc#L4)**

1. Se tourner vers le joueur
2. `goto_if_set FLAG_RESCUED_LOSTELLE, LittleGirlLostelleFound`
3. Texte · `ImNotLostelle`<br>Me?<br>I'm not LOSTELLE.<br><br>She's probably gone to the<br>BERRY FOREST, I think.<br><br>She picks BERRIES there for making<br>lunch.

**[LittleGirlLostelleFound](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_House5/scripts.inc#L12)**

1. Texte · `IllGoPlayWithLostelle`<br>I think I'll go play with LOSTELLE<br>today.

## ThreeIsland_House2

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_House2/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_House2/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 4, 4 | `ROCKER` | `FACE_RIGHT` | `Rocker` | `0` |
| 7, 4 | `MAN` | `FACE_LEFT` | `Man` | `0` |

**[Man](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_House2/scripts.inc#L4)**

1. Se tourner vers le joueur
2. `famechecker FAMECHECKER_SABRINA, 1`
3. Texte · `IAdmireSabrina`<br>You know about a girl GYM LEADER<br>in SAFFRON CITY?<br><br>She uses PSYCHIC-type POKéMON,<br>right?<br><br>I admire her, I really do.<br><br>I've heard that she's one cool<br>customer and beautiful, too.

**[Rocker](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_House2/scripts.inc#L12)**

1. Texte · `CantMakeThisSpoonBend`<br>Urrrrrrrrgggghhhh…<br>Kwaaaaah!<br><br>…It's useless! I can't make this<br>spoon bend with my mind.<br><br>Maybe I really don't have any<br>psychic powers.

## ThreeIsland_Mart

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_Mart/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_Mart/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 2, 3 | `CLERK` | `FACE_RIGHT` | `Clerk` | `0` |
| 2, 7 | `PICNICKER` | `FACE_UP` | `Picnicker` | `0` |
| 7, 2 | `BUG_CATCHER` | `FACE_UP` | `BugCatcher` | `0` |
| 6, 5 | `YOUNGSTER` | `WANDER_AROUND (1, 1)` | `Youngster` | `0` |

**[Clerk](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_Mart/scripts.inc#L4)**

1. `goto_if_questlog EventScript_ReleaseEnd`
2. Se tourner vers le joueur
3. Texte · `MayIHelpYou`<br>Hi, there!<br>May I help you?
4. `pokemart ThreeIsland_Mart_Items`
5. `msgbox Text_PleaseComeAgain`

**[Items](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_Mart/scripts.inc#L16)**

1. Fin du bloc.

**[Picnicker](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_Mart/scripts.inc#L27)**

1. Texte · `TrueThatCeldadonDeptStoreBigger`<br>Is it true?<br><br>CELADON DEPT. STORE is several<br>times bigger than this shop?

**[BugCatcher](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_Mart/scripts.inc#L31)**

1. Texte · `PeopleHealWithBerriesFromForest`<br>I sometimes buy medicine here.<br><br>But a lot of people heal POKéMON<br>with BERRIES from BERRY FOREST.<br><br>After all, BERRIES are free and<br>they never run out.

**[Youngster](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_Mart/scripts.inc#L35)**

1. Texte · `BikersWereAboutToTrashMart`<br>Those BIKERS were about to trash<br>this POKéMON MART.<br><br>Am I glad they decided to leave!

## ThreeIsland_Harbor

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_Harbor/map.json)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 8, 9 | `SEAGALLOP` | `FACE_DOWN` | `0x0` | `0` |
| 8, 6 | `SAILOR` | `FACE_UP` | `Sailor` | `0` |

**[Sailor](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_Harbor/scripts.inc#L4)**

1. Se tourner vers le joueur
2. Texte · `WhereDoYouWantToSail`<br>Ahoy, there!<br>Where do you want to sail?
3. État · `VAR_0x8004, SEAGALLOP_THREE_ISLAND`
4. Rejoindre · `EventScript_ChooseDestFromIsland`

## ThreeIsland_House1

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_House1/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_House1/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 3, 4 | `LITTLE_GIRL` | `FACE_RIGHT` | `Lostelle` | `FLAG_HIDE_LOSTELLE_IN_HER_HOME` |
| 2, 1 | `sign` | `—` | `DisplayCase` | `—` |

**[Lostelle](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_House1/scripts.inc#L4)**

1. Se tourner vers le joueur
2. `special BufferBigGuyOrBigGirlString`
3. Texte · `YoureAlwaysSoCool`<br>LOSTELLE: Hi, {PLAYER}!<br>You're always so cool!<br><br>I'll make lunch for you, too, one<br>day, {PLAYER}.

**[DisplayCase](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ThreeIsland_House1/scripts.inc#L12)**

1. Texte · `RareRocksGemsDisplayed`<br>Rare rocks and gems are displayed.

## FourIsland_IcefallCave_B1F

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_IcefallCave_B1F/map.json)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 10, 14 | `ITEM_BALL` | `FACE_DOWN` | `ItemFullRestore` | `FLAG_HIDE_FOUR_ISLAND_ICEFALL_CAVE_B1F_FULL_RESTORE` |
| 21, 7 | `ITEM_BALL` | `FACE_DOWN` | `ItemNeverMeltIce` | `FLAG_HIDE_FOUR_ISLAND_ICEFALL_CAVE_B1F_NEVER_MELT_ICE` |

**[ItemFullRestore](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/item_ball_scripts.inc#L621)**

1. `finditem ITEM_FULL_RESTORE`

**[ItemNeverMeltIce](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/item_ball_scripts.inc#L625)**

1. `finditem ITEM_NEVER_MELT_ICE`

## FourIsland_PokemonDayCare

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_PokemonDayCare/map.json)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 2, 2 | `FOUR_ISLAND_DAYCARE_WOMAN` | `FACE_DOWN` | `DaycareWoman` | `0` |

**[DaycareWoman](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_PokemonDayCare/scripts.inc#L4)**

1. `goto_if_questlog EventScript_ReleaseEnd`
2. Se tourner vers le joueur
3. `specialvar VAR_RESULT, GetDaycareState`
4. `goto_if_eq VAR_RESULT, DAYCARE_EGG_WAITING, FourIsland_PokemonDayCare_EggWaiting`
5. `goto_if_eq VAR_RESULT, DAYCARE_ONE_MON, FourIsland_PokemonDayCare_OneMonInDaycare`
6. `goto_if_eq VAR_RESULT, DAYCARE_TWO_MONS, FourIsland_PokemonDayCare_TwoMonsInDaycare`
7. `msgbox DayCare_Text_WouldYouLikeUsToRaiseMon, MSGBOX_YESNO`
8. Texte · `DayCare_Text_WouldYouLikeUsToRaiseMon`<br>I'm the DAY-CARE LADY.<br><br>We can raise POKéMON for you.<br><br>Would you like us to raise one?
9. `goto_if_eq VAR_RESULT, YES, FourIsland_PokemonDayCare_GiveMonToRaise`
10. Texte · `DayCare_Text_FineThenComeAgain`<br>Oh, fine, then.<br>Come again.

**[GiveMonToRaise](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_PokemonDayCare/scripts.inc#L18)**

1. `specialvar VAR_RESULT, CountPartyNonEggMons`
2. `goto_if_eq VAR_RESULT, 1, FourIsland_PokemonDayCare_OnlyOneMonInParty`
3. Texte · `DayCare_Text_WhichMonShouldWeRaise`<br>Which POKéMON should we raise for<br>you?
4. `fadescreen FADE_TO_BLACK`
5. `special ChooseSendDaycareMon`
6. `goto_if_ge VAR_0x8004, PARTY_SIZE, FourIsland_PokemonDayCare_ComeAgain`
7. `specialvar VAR_RESULT, CountPartyAliveNonEggMons_IgnoreVar0x8004Slot`
8. `goto_if_eq VAR_RESULT, 0, FourIsland_PokemonDayCare_OnlyOneAliveMonInParty`
9. `specialvar VAR_0x8005, GetSelectedMonNicknameAndSpecies`
10. `playmoncry VAR_0x8005, CRY_MODE_NORMAL`
11. Texte · `DayCare_Text_WellRaiseYourMon`<br>Fine, we'll raise your {STR_VAR_1}<br>for a while.<br><br>Come back for it later.
12. `special StoreSelectedPokemonInDaycare`
13. `incrementgamestat GAME_STAT_USED_DAYCARE`
14. `specialvar VAR_RESULT, GetDaycareState`
15. `goto_if_eq VAR_RESULT, DAYCARE_ONE_MON, FourIsland_PokemonDayCare_CanRaiseOneMore`

**[ComeAgain](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_PokemonDayCare/scripts.inc#L40)**

1. Texte · `DayCare_Text_ComeAgain`<br>Fine.<br>Come again.

**[CanRaiseOneMore](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_PokemonDayCare/scripts.inc#L45)**

1. `msgbox DayCare_Text_WeCanRaiseOneMore, MSGBOX_YESNO`
2. Texte · `DayCare_Text_WeCanRaiseOneMore`<br>We can raise two of your POKéMON.<br><br>Would you like us to raise one<br>more POKéMON for you?
3. `goto_if_eq VAR_RESULT, YES, FourIsland_PokemonDayCare_GiveMonToRaise`
4. Rejoindre · `FourIsland_PokemonDayCare_ComeAgain`

**[OnlyOneMonInParty](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_PokemonDayCare/scripts.inc#L51)**

1. Texte · `DayCare_Text_YouHaveJustOneMon`<br>Oh? But you have just one<br>POKéMON.<br><br>Come back another time.

**[OnlyOneAliveMonInParty](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_PokemonDayCare/scripts.inc#L56)**

1. Texte · `DayCare_Text_WhatWillYouBattleWith`<br>If you leave me that POKéMON,<br>what will you battle with?<br><br>Come back another time.

**[EggWaiting](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_PokemonDayCare/scripts.inc#L61)**

1. Texte · `DayCare_Text_HusbandWasLookingForYou`<br>My husband was looking for you.

**[MonHasGrownXLevels](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_PokemonDayCare/scripts.inc#L66)**

1. Texte · `DayCare_Text_YourMonHasGrownXLevels`<br>By level, your {STR_VAR_1} has<br>grown by {STR_VAR_2}.

**[DisplayLevelsGained](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_PokemonDayCare/scripts.inc#L70)**

1. `specialvar VAR_RESULT, GetNumLevelsGainedFromDaycare`
2. `call_if_ne VAR_RESULT, 0, FourIsland_PokemonDayCare_MonHasGrownXLevels`

**[OneMonInDaycare](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_PokemonDayCare/scripts.inc#L75)**

1. Texte · `DayCare_Text_GoodToSeeYou`<br>Ah, it's you!<br>Good to see you.<br><br>Your POKéMON can only be doing<br>good!
2. État · `VAR_0x8004, 0`
3. Appeler · `FourIsland_PokemonDayCare_DisplayLevelsGained`
4. `msgbox DayCare_Text_WeCanRaiseOneMore, MSGBOX_YESNO`
5. Texte · `DayCare_Text_WeCanRaiseOneMore`<br>We can raise two of your POKéMON.<br><br>Would you like us to raise one<br>more POKéMON for you?
6. `goto_if_eq VAR_RESULT, YES, FourIsland_PokemonDayCare_GiveMonToRaise`
7. `msgbox DayCare_Text_TakeYourMonBack, MSGBOX_YESNO`
8. Texte · `DayCare_Text_TakeYourMonBack`<br>Will you take your POKéMON back?
9. `goto_if_eq VAR_RESULT, YES, FourIsland_PokemonDayCare_TryRetrieveMon`
10. Rejoindre · `FourIsland_PokemonDayCare_ComeAgain`

**[TryRetrieveMon](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_PokemonDayCare/scripts.inc#L86)**

1. `specialvar VAR_RESULT, CalculatePlayerPartyCount`
2. `goto_if_eq VAR_RESULT, PARTY_SIZE, FourIsland_PokemonDayCare_NoRoomInParty`
3. `specialvar VAR_RESULT, GetDaycareState`
4. État · `VAR_0x8004, 0`
5. `goto_if_eq VAR_RESULT, DAYCARE_ONE_MON, FourIsland_PokemonDayCare_CostPrompt`
6. `special ShowDaycareLevelMenu`
7. `copyvar VAR_0x8004, VAR_RESULT`
8. `goto_if_eq VAR_RESULT, DAYCARE_EXITED_LEVEL_MENU, FourIsland_PokemonDayCare_ComeAgain`
9. Rejoindre · `FourIsland_PokemonDayCare_CostPrompt`

**[CostPrompt](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_PokemonDayCare/scripts.inc#L99)**

1. `special GetDaycareCost`
2. `msgbox DayCare_Text_ItWillCostX, MSGBOX_YESNO`
3. Texte · `DayCare_Text_ItWillCostX`<br>If you want your {STR_VAR_1} back,<br>it will cost ¥{STR_VAR_2}.
4. `goto_if_eq VAR_RESULT, YES, FourIsland_PokemonDayCare_CheckEnoughMoney`
5. Rejoindre · `FourIsland_PokemonDayCare_ComeAgain`

**[CheckEnoughMoney](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_PokemonDayCare/scripts.inc#L106)**

1. `specialvar VAR_RESULT, IsEnoughForCostInVar0x8005`
2. `goto_if_eq VAR_RESULT, TRUE, FourIsland_PokemonDayCare_RetrieveMon`
3. Texte · `DayCare_Text_NotEnoughMoney`<br>You don't have enough money…

**[RetrieveMon](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_PokemonDayCare/scripts.inc#L113)**

1. **FOUR_ISLAND_DAYCARE_WOMAN** · pause 16 ×2 · regard → · pause 16 ×2 · regard ← · pause 16 ×2 · regard ↑ · slower_↑ · masquer · pause 16 ×5 · regard ↓ · set_visible · slower_↓
2. Attendre la fin des mouvements
3. `specialvar VAR_RESULT, TakePokemonFromDaycare`
4. `special SubtractMoneyFromVar0x8005`
5. `playse SE_RS_SHOP`
6. Texte · `DayCare_Text_HeresYourMon`<br>Perfect!<br>Here's your POKéMON.
7. `playmoncry VAR_RESULT, CRY_MODE_NORMAL`
8. Texte · `DayCare_Text_TookBackMon`<br>{PLAYER} took back {STR_VAR_1} from<br>the DAY-CARE LADY.
9. Appeler · `EventScript_RestorePrevTextColor`
10. `specialvar VAR_RESULT, GetDaycareState`
11. `goto_if_eq VAR_RESULT, DAYCARE_ONE_MON, FourIsland_PokemonDayCare_AskRetrieveOtherMon`
12. Rejoindre · `FourIsland_PokemonDayCare_ComeAgain`

**[AskRetrieveOtherMon](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_PokemonDayCare/scripts.inc#L131)**

1. `msgbox DayCare_Text_TakeOtherOneBackToo, MSGBOX_YESNO`
2. Texte · `DayCare_Text_TakeOtherOneBackToo`<br>Will you take back the other one,<br>too?
3. `goto_if_eq VAR_RESULT, YES, FourIsland_PokemonDayCare_TryRetrieveMon`
4. Rejoindre · `FourIsland_PokemonDayCare_ComeAgain`

**[NoRoomInParty](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_PokemonDayCare/scripts.inc#L137)**

1. Texte · `DayCare_Text_YourPartyIsFull`<br>Your POKéMON party is full.<br>Make room, then come see me.

**[UnusedEnd](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_PokemonDayCare/scripts.inc#L165)**

1. Fin du bloc.

**[TwoMonsInDaycare](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_PokemonDayCare/scripts.inc#L168)**

1. Texte · `DayCare_Text_GoodToSeeYou`<br>Ah, it's you!<br>Good to see you.<br><br>Your POKéMON can only be doing<br>good!
2. État · `VAR_0x8004, 0`
3. Appeler · `FourIsland_PokemonDayCare_DisplayLevelsGained`
4. État · `VAR_0x8004, 1`
5. Appeler · `FourIsland_PokemonDayCare_DisplayLevelsGained`
6. `msgbox DayCare_Text_TakeYourMonBack, MSGBOX_YESNO`
7. Texte · `DayCare_Text_TakeYourMonBack`<br>Will you take your POKéMON back?
8. `goto_if_eq VAR_RESULT, YES, FourIsland_PokemonDayCare_TryRetrieveMon`
9. Texte · `DayCare_Text_ComeAgain`<br>Fine.<br>Come again.

**[UnusedRetrieveMon](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_PokemonDayCare/scripts.inc#L181)**

1. `special ShowDaycareLevelMenu`
2. `goto_if_eq VAR_RESULT, 2, FourIsland_PokemonDayCare_ComeAgain`
3. `copyvar VAR_0x8004, VAR_RESULT`
4. `specialvar VAR_RESULT, TakePokemonFromDaycare`
5. Texte · `DayCare_Text_HeresYourMon`<br>Perfect!<br>Here's your POKéMON.
6. Texte · `DayCare_Text_ComeAgain`<br>Fine.<br>Come again.

## FourIsland_Mart

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_Mart/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_Mart/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 2, 3 | `CLERK` | `FACE_RIGHT` | `Clerk` | `0` |
| 6, 5 | `OLD_MAN_1` | `FACE_RIGHT` | `OldMan` | `0` |
| 8, 3 | `CAMPER` | `WANDER_AROUND (2, 1)` | `Camper` | `0` |

**[Clerk](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_Mart/scripts.inc#L4)**

1. `goto_if_questlog EventScript_ReleaseEnd`
2. Se tourner vers le joueur
3. Texte · `MayIHelpYou`<br>Hi, there!<br>May I help you?
4. `pokemart FourIsland_Mart_Items`
5. `msgbox Text_PleaseComeAgain`

**[Items](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_Mart/scripts.inc#L16)**

1. Fin du bloc.

**[Camper](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_Mart/scripts.inc#L29)**

1. Texte · `IcefallCaveIsFrigid`<br>The SEVII ISLANDS are in a warm<br>region overall.<br><br>But there is one exception you<br>need to know about.<br><br>The ICEFALL CAVE is frigid because<br>of the POKéMON that live in it.

**Textes locaux sans appel direct dans les blocs ci-dessus**

- `LoreleiGrewUpOnThisIsland`<br>We've had a great and powerful<br>TRAINER grow up on this island.<br><br>I bet even you'd know her.<br>It's LORELEI of the ELITE FOUR!<br><br>When LORELEI was just a tyke,<br>I taught her about POKéMON.

## FourIsland_House2

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_House2/map.json)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 4, 4 | `STICKER_MAN` | `FACE_DOWN` | `StickerMan` | `0` |

## FourIsland_IcefallCave_Entrance

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_IcefallCave_Entrance/map.json)

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_IcefallCave_Entrance/scripts.inc#L1)**

1. `map_script MAP_SCRIPT_ON_TRANSITION, FourIsland_IcefallCave_Entrance_OnTransition`

**[OnTransition](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_IcefallCave_Entrance/scripts.inc#L5)**

1. `setworldmapflag FLAG_WORLD_MAP_FOUR_ISLAND_ICEFALL_CAVE_ENTRANCE`

## FourIsland_Harbor

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_Harbor/map.json)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 8, 9 | `SEAGALLOP` | `FACE_DOWN` | `0x0` | `0` |
| 8, 6 | `SAILOR` | `FACE_UP` | `Sailor` | `0` |

**[Sailor](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_Harbor/scripts.inc#L4)**

1. Se tourner vers le joueur
2. Texte · `WhereDoYouWantToSail`<br>Ahoy, there!<br>Where do you want to sail?
3. État · `VAR_0x8004, SEAGALLOP_FOUR_ISLAND`
4. Rejoindre · `EventScript_ChooseDestFromIsland`

## FourIsland_PokemonCenter_2F

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_PokemonCenter_2F/map.json)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 6, 2 | `CABLE_CLUB_RECEPTIONIST` | `FACE_DOWN` | `Common_EventScript_UnionRoomAttendant` | `0` |
| 2, 2 | `CABLE_CLUB_RECEPTIONIST` | `FACE_DOWN` | `Common_EventScript_WirelessClubAttendant` | `0` |
| 10, 2 | `CABLE_CLUB_RECEPTIONIST` | `FACE_DOWN` | `Common_EventScript_DirectCornerAttendant` | `0` |
| 1, 2 | `MG_DELIVERYMAN` | `FACE_DOWN` | `CableClub_EventScript_MysteryGiftMan` | `FLAG_HIDE_MG_DELIVERYMEN` |

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_PokemonCenter_2F/scripts.inc#L1)**

1. `map_script MAP_SCRIPT_ON_FRAME_TABLE, CableClub_OnFrame`
2. `map_script MAP_SCRIPT_ON_WARP_INTO_MAP_TABLE, CableClub_OnWarp`
3. `map_script MAP_SCRIPT_ON_LOAD, CableClub_OnLoad`
4. `map_script MAP_SCRIPT_ON_TRANSITION, CableClub_OnTransition`

**[Colosseum](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_PokemonCenter_2F/scripts.inc#L9)**

1. Appeler · `CableClub_EventScript_Colosseum`

**[TradeCenter](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_PokemonCenter_2F/scripts.inc#L13)**

1. Appeler · `CableClub_EventScript_TradeCenter`

**[RecordCorner](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_PokemonCenter_2F/scripts.inc#L17)**

1. Appeler · `CableClub_EventScript_RecordCorner`

## FourIsland_PokemonCenter_1F

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_PokemonCenter_1F/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_PokemonCenter_1F/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 7, 2 | `FOUR_ISLAND_NURSE` | `FACE_DOWN` | `Nurse` | `0` |
| 10, 6 | `MAN` | `WANDER_AROUND (1, 1)` | `Man` | `0` |
| 5, 5 | `WOMAN_3` | `FACE_DOWN_AND_UP` | `Woman` | `0` |
| 2, 2 | `GENTLEMAN` | `FACE_UP` | `Gentleman` | `0` |
| 3, 1 | `sign` | `—` | `PokemonJournal` | `—` |
| 2, 1 | `sign` | `—` | `PokemonJournal` | `—` |

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_PokemonCenter_1F/scripts.inc#L1)**

1. `map_script MAP_SCRIPT_ON_TRANSITION, FourIsland_PokemonCenter_1F_OnTransition`
2. `map_script MAP_SCRIPT_ON_RESUME, CableClub_OnResume`

**[OnTransition](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_PokemonCenter_1F/scripts.inc#L6)**

1. `setrespawn HEAL_LOCATION_FOUR_ISLAND`

**[Nurse](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_PokemonCenter_1F/scripts.inc#L10)**

1. Se tourner vers le joueur
2. Appeler · `EventScript_PkmnCenterNurse`

**[Man](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_PokemonCenter_1F/scripts.inc#L17)**

1. Texte · `RareIceMonsInCave`<br>There's a rare kind of ICE POKéMON<br>that lives in the cave.<br><br>We get a lot of visitors hoping to<br>see that POKéMON.

**[Woman](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_PokemonCenter_1F/scripts.inc#L21)**

1. Texte · `DayCarePeopleFoundEggBefore`<br>Oh? A POKéMON EGG?<br>…I have no idea.<br><br>…Oh, wait. The DAY-CARE people<br>in town were saying something.<br><br>They said that they'd found EGGS<br>before on their property.

**[Gentleman](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_PokemonCenter_1F/scripts.inc#L25)**

1. Texte · `NewPokemonJournalHasntArrived`<br>What's this?<br><br>The new POKéMON JOURNAL hasn't<br>arrived on this island?

**Textes locaux sans appel direct dans les blocs ci-dessus**

- `BodySlamTeach`<br>Ready?<br>Boing!<br><br>We're having a BODY SLAM match<br>to see who wimps out first.<br><br>If you were to join us, you'd be<br>squashed like a bug, though…<br><br>How about I teach BODY SLAM to<br>a POKéMON of yours instead?
- `BodySlamDeclined`<br>Come again!<br>Boing!
- `BodySlamWhichMon`<br>Which POKéMON wants to learn how<br>to BODY SLAM?
- `BodySlamTaught`<br>Boioing!
- `FourIsland_House1_Text_FatMan`<br>それ　ぼよーん！<br>おまえ　おもいなあー！

## FourIsland_House1

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_House1/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_House1/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 8, 3 | `FAT_MAN` | `FACE_RIGHT` | `BodySlamTutor` | `0` |
| 9, 3 | `FAT_MAN` | `FACE_LEFT` | `FatMan` | `0` |

**[FatMan](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FourIsland_House1/scripts.inc#L4)**

1. Texte · `YoureAwfullyHeavy`<br>There! Boing!<br>You're awfully heavy!

**[BodySlamTutor](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/move_tutors.inc#L376)**

1. Se tourner vers le joueur
2. `goto_if_set FLAG_TUTOR_BODY_SLAM, EventScript_BodySlamTaught`
3. `msgbox Text_BodySlamTeach, MSGBOX_YESNO`
4. Texte · `BodySlamTeach`<br>Ready?<br>Boing!<br><br>We're having a BODY SLAM match<br>to see who wimps out first.<br><br>If you were to join us, you'd be<br>squashed like a bug, though…<br><br>How about I teach BODY SLAM to<br>a POKéMON of yours instead?
5. `goto_if_eq VAR_RESULT, NO, EventScript_BodySlamDeclined`
6. Appeler · `EventScript_CanOnlyBeLearnedOnce`
7. `goto_if_eq VAR_RESULT, NO, EventScript_BodySlamDeclined`
8. Texte · `BodySlamWhichMon`<br>Which POKéMON wants to learn how<br>to BODY SLAM?
9. État · `VAR_0x8005, MOVETUTOR_BODY_SLAM`
10. Appeler · `EventScript_ChooseMoveTutorMon`
11. `goto_if_eq VAR_RESULT, FALSE, EventScript_BodySlamDeclined`
12. Activer · `FLAG_TUTOR_BODY_SLAM`
13. Rejoindre · `EventScript_BodySlamTaught`

**Textes locaux sans appel direct dans les blocs ci-dessus**

- `JPText_BodySlamTeach`<br>そーれ　ぼよーん！<br>どっちが　さきに　へたばるか？<br>↳ のしかかり　しょうぶ　してるんだ<br><br>きみは　なかまに　はいったら<br>つぶれそうだな‥<br>↳ かわりに　きみの　ポケモンに<br>↳ のしかかり　おしえて　やろっか？
- `JPText_BodySlamDeclined`<br>また　おいで　ぼよーん！
- `JPText_BodySlamWhichMon`<br>どの　ポケモンに<br>おしえたい　かい？
- `JPText_BodySlamTaught`<br>ぼよよーん！

## FiveIsland_Harbor

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_Harbor/map.json)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 8, 9 | `SEAGALLOP` | `FACE_DOWN` | `0x0` | `0` |
| 8, 6 | `SAILOR` | `FACE_UP` | `Sailor` | `0` |

**[Sailor](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_Harbor/scripts.inc#L4)**

1. Se tourner vers le joueur
2. Texte · `WhereDoYouWantToSail`<br>Ahoy, there!<br>Where do you want to sail?
3. État · `VAR_0x8004, SEAGALLOP_FIVE_ISLAND`
4. Rejoindre · `EventScript_ChooseDestFromIsland`

## FiveIsland

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 8, 5 | `FISHER` | `FACE_LEFT` | `Fisher` | `0` |
| 16, 10 | `BUG_CATCHER` | `WANDER_AROUND (1, 1)` | `BugCatcher` | `0` |
| 32, 9 | `CUT_TREE` | `—` | `0` | `0` |
| 20, 8 | `sign` | `—` | `IslandSign` | `—` |

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland/scripts.inc#L1)**

1. `map_script MAP_SCRIPT_ON_TRANSITION, FiveIsland_OnTransition`

**[OnTransition](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland/scripts.inc#L5)**

1. `setworldmapflag FLAG_WORLD_MAP_FIVE_ISLAND`

**[IslandSign](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland/scripts.inc#L9)**

1. Texte · `IslandSign`<br>FIVE ISLAND<br>Chrono Island: Where Time Goes

**[BugCatcher](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland/scripts.inc#L13)**

1. Texte · `WeirdBuildingInMeadow`<br>Oh, this stinks. I wanted to play in<br>the MEADOW.<br><br>But they put up a weird building<br>on it, so I can't play there.

**[Fisher](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland/scripts.inc#L17)**

1. Texte · `BeenGettingBusierAroundHere`<br>It's been getting busier around<br>these parts lately.<br><br>I haven't been catching many good<br>fish lately, either.

## FiveIsland_LostCave_Entrance

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_LostCave_Entrance/map.json)

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_LostCave_Entrance/scripts.inc#L1)**

1. `map_script MAP_SCRIPT_ON_TRANSITION, FiveIsland_LostCave_Entrance_OnTransition`

**[OnTransition](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_LostCave_Entrance/scripts.inc#L5)**

1. `setworldmapflag FLAG_WORLD_MAP_FIVE_ISLAND_LOST_CAVE_ENTRANCE`

## FiveIsland_LostCave_Room14

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_LostCave_Room14/map.json)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 5, 5 | `ITEM_BALL` | `FACE_DOWN` | `ItemRareCandy` | `FLAG_HIDE_FIVE_ISLAND_LOST_CAVE_ROOM14_RARE_CANDY` |

**[ItemRareCandy](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/item_ball_scripts.inc#L661)**

1. `finditem ITEM_RARE_CANDY`

## FiveIsland_ResortGorgeous

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_ResortGorgeous/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_ResortGorgeous/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 44, 10 | `LASS` | `FACE_DOWN_AND_RIGHT` | `Daisy` | `0` |
| 33, 12 | `LASS` | `FACE_UP` | `Celina` | `0` |
| 12, 10 | `LASS` | `FACE_DOWN` | `Rayna` | `0` |
| 23, 9 | `WOMAN_2` | `WANDER_AROUND (2, 1)` | `Jacki` | `0` |
| 33, 8 | `WOMAN_2` | `FACE_DOWN` | `Gillian` | `0` |
| 33, 3 | `YOUNGSTER` | `WALK_SEQUENCE_DOWN_RIGHT_UP_LEFT (10, 1)` | `Destin` | `0` |
| 56, 7 | `SWIMMER_M_WATER` | `LOOK_AROUND` | `Toby` | `0` |
| 39, 9 | `RESORT_GORGEOUS_SELPHY` | `FACE_DOWN` | `0x0` | `FLAG_HIDE_RESORT_GORGEOUS_SELPHY` |
| 42, 9 | `sign` | `—` | `SelphysHouseSign` | `—` |

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_ResortGorgeous/scripts.inc#L1)**

1. `map_script MAP_SCRIPT_ON_WARP_INTO_MAP_TABLE, FiveIsland_ResortGorgeous_OnWarp`
2. `map_script MAP_SCRIPT_ON_FRAME_TABLE, FiveIsland_ResortGorgeous_OnFrame`

**[OnWarp](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_ResortGorgeous/scripts.inc#L6)**

1. `map_script_2 VAR_MAP_SCENE_FIVE_ISLAND_RESORT_GORGEOUS, 1, TurnPlayerNorth`

**[TurnPlayerNorth](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_ResortGorgeous/scripts.inc#L10)**

1. `turnobject PLAYER, DIR_NORTH`

**[OnFrame](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_ResortGorgeous/scripts.inc#L14)**

1. `map_script_2 VAR_MAP_SCENE_FIVE_ISLAND_RESORT_GORGEOUS, 1, SelphyReturnHomeScene`

**[SelphyReturnHomeScene](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_ResortGorgeous/scripts.inc#L18)**

1. Texte · `SelphyThanksYouMayGoNow`<br>SELPHY: Thank you.<br><br>You may go now.
2. Fermer la boîte
3. **RESORT_GORGEOUS_SELPHY** · pivot ↑
4. Attendre la fin des mouvements
5. `opendoor 39, 8`
6. Attendre la porte
7. **RESORT_GORGEOUS_SELPHY** · ↑ · masquer
8. Attendre la fin des mouvements
9. `closedoor 39, 8`
10. Attendre la porte
11. Retirer · `RESORT_GORGEOUS_SELPHY`
12. Désactiver · `FLAG_HIDE_RESORT_GORGEOUS_INSIDE_SELPHY`
13. État · `VAR_MAP_SCENE_FIVE_ISLAND_RESORT_GORGEOUS, 2`

**[SelphysHouseSign](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_ResortGorgeous/scripts.inc#L42)**

1. Texte · `SelphysHouse`<br>SELPHY'S HOUSE

**[Daisy](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2221)**

1. **Combat** · `TRAINER_PAINTER_DAISY` · Smeargle 50
2. Avant combat · `DaisyIntro`<br>With these hands, I will create<br>my victory!
3. Défaite · `DaisyDefeat`<br>The shame of this…<br>I'm red-faced…
4. `specialvar VAR_RESULT, ShouldTryRematchBattle`
5. `goto_if_eq VAR_RESULT, TRUE, DaisyRematch`
6. Texte · `DaisyPostBattle`<br>Uh-oh, my paint tubes have<br>scattered everywhere!

**[DaisyRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2228)**

1. **Combat** · `TRAINER_PAINTER_DAISY` · Smeargle 50
2. Avant combat · `DaisyRematchIntro`<br>With these hands, I will create<br>my victory today.
3. Défaite · `DaisyDefeat`<br>The shame of this…<br>I'm red-faced…
4. Texte · `DaisyPostBattle`<br>Uh-oh, my paint tubes have<br>scattered everywhere!

**[Celina](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2233)**

1. **Combat** · `TRAINER_PAINTER_CELINA` · Smeargle 50
2. Avant combat · `CelinaIntro`<br>Excuse me!<br>I'm trying to paint.<br>↳ Please keep out of my sight!
3. Défaite · `CelinaDefeat`<br>This loss…<br>I feel like I'm whiting out…
4. `specialvar VAR_RESULT, ShouldTryRematchBattle`
5. `goto_if_eq VAR_RESULT, TRUE, CelinaRematch`
6. Texte · `CelinaPostBattle`<br>GILLIAN?<br>Please tilt your head slightly…<br>↳ There! That's the look I want!

**[CelinaRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2240)**

1. **Combat** · `TRAINER_PAINTER_CELINA` · Smeargle 50
2. Avant combat · `CelinaRematchIntro`<br>Must I repeat myself?<br>I'm trying to paint.<br>↳ Please keep out of my sight!
3. Défaite · `CelinaDefeat`<br>This loss…<br>I feel like I'm whiting out…
4. Texte · `CelinaPostBattle`<br>GILLIAN?<br>Please tilt your head slightly…<br>↳ There! That's the look I want!

**[Rayna](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2245)**

1. **Combat** · `TRAINER_PAINTER_RAYNA` · Smeargle 50
2. Avant combat · `RaynaIntro`<br>Hmm…<br>The angle, it is not quite there…
3. Défaite · `RaynaDefeat`<br>Oh…<br>My feelings, they are blue…
4. `specialvar VAR_RESULT, ShouldTryRematchBattle`
5. `goto_if_eq VAR_RESULT, TRUE, RaynaRematch`
6. Texte · `RaynaPostBattle`<br>The sky and the sea…<br>They are so fickle.<br><br>Their changing expressions make<br>them difficult to capture.

**[RaynaRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2252)**

1. **Combat** · `TRAINER_PAINTER_RAYNA` · Smeargle 50
2. Avant combat · `RaynaRematchIntro`<br>I haven't made any progress…<br>I still can't get the right angle…
3. Défaite · `RaynaDefeat`<br>Oh…<br>My feelings, they are blue…
4. Texte · `RaynaPostBattle`<br>The sky and the sea…<br>They are so fickle.<br><br>Their changing expressions make<br>them difficult to capture.

**[Jacki](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2257)**

1. **Combat** · `TRAINER_LADY_JACKI` · Hoppip 48, Skiploom 50
2. Avant combat · `JackiIntro`<br>I am visiting my friend's retreat,<br>if you must know.
3. Défaite · `JackiDefeat`<br>Oh, my, so strong.
4. `specialvar VAR_RESULT, ShouldTryRematchBattle`
5. `goto_if_eq VAR_RESULT, TRUE, JackiRematch`
6. Texte · `JackiPostBattle`<br>I find it pleasurable to leisurely<br>battle in the gentle sea breeze.

**[JackiRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2264)**

1. **Combat** · `TRAINER_LADY_JACKI` · Hoppip 48, Skiploom 50
2. Avant combat · `JackiRematchIntro`<br>Oh, you will give me another<br>opportunity to match wits with you?
3. Défaite · `JackiDefeat`<br>Oh, my, so strong.
4. Texte · `JackiPostBattle`<br>I find it pleasurable to leisurely<br>battle in the gentle sea breeze.

**[Gillian](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2269)**

1. **Combat** · `TRAINER_LADY_GILLIAN` · Mareep 47, Mareep 48, Flaaffy 49
2. Avant combat · `GillianIntro`<br>I'm thinking of having a pool<br>made specially for POKéMON.
3. Défaite · `GillianDefeat`<br>Oh, my goodness gracious!
4. `specialvar VAR_RESULT, ShouldTryRematchBattle`
5. `goto_if_eq VAR_RESULT, TRUE, GillianRematch`
6. Texte · `GillianPostBattle`<br>A pool would be nice, but I must<br>say, a sun-room may be sublime.

**[GillianRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2276)**

1. **Combat** · `TRAINER_LADY_GILLIAN` · Mareep 47, Mareep 48, Flaaffy 49
2. Avant combat · `GillianRematchIntro`<br>They're almost finished making the<br>pool for my POKéMON.<br><br>You must drop in for a visit.
3. Défaite · `GillianDefeat`<br>Oh, my goodness gracious!
4. Texte · `GillianPostBattle`<br>A pool would be nice, but I must<br>say, a sun-room may be sublime.

**[Destin](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2281)**

1. **Combat** · `TRAINER_YOUNGSTER_DESTIN` · Raticate 48, Pidgeotto 48
2. Avant combat · `DestinIntro`<br>I'm a good runner.<br>I'm really fast!
3. Défaite · `DestinDefeat`<br>Oops!<br>I rushed things!
4. `specialvar VAR_RESULT, ShouldTryRematchBattle`
5. `goto_if_eq VAR_RESULT, TRUE, DestinRematch`
6. Texte · `DestinPostBattle`<br>When I run with the wind, it feels<br>like I could fly!

**[DestinRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2288)**

1. **Combat** · `TRAINER_YOUNGSTER_DESTIN` · Raticate 48, Pidgeotto 48
2. Avant combat · `DestinRematchIntro`<br>I'm a good runner.<br>I've gotten even faster!
3. Défaite · `DestinDefeat`<br>Oops!<br>I rushed things!
4. Texte · `DestinPostBattle`<br>When I run with the wind, it feels<br>like I could fly!

**[Toby](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2293)**

1. **Combat** · `TRAINER_SWIMMER_MALE_TOBY` · Poliwhirl 48, Tentacool 48, Tentacruel 48
2. Avant combat · `TobyIntro`<br>I say, this marine life here at<br>this resort agrees with me.
3. Défaite · `TobyDefeat`<br>That's a shocker!<br>You must be joking.
4. `specialvar VAR_RESULT, ShouldTryRematchBattle`
5. `goto_if_eq VAR_RESULT, TRUE, TobyRematch`
6. Texte · `TobyPostBattle`<br>Getting so serious over this…<br>How nonsensical.

**[TobyRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2300)**

1. **Combat** · `TRAINER_SWIMMER_MALE_TOBY` · Poliwhirl 48, Tentacool 48, Tentacruel 48
2. Avant combat · `TobyRematchIntro`<br>I say, friend!<br>Let us enjoy our time together!
3. Défaite · `TobyDefeat`<br>That's a shocker!<br>You must be joking.
4. Texte · `TobyPostBattle`<br>Getting so serious over this…<br>How nonsensical.

## FiveIsland_LostCave_Room13

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_LostCave_Room13/map.json)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 5, 5 | `ITEM_BALL` | `FACE_DOWN` | `ItemMaxRevive` | `FLAG_HIDE_FIVE_ISLAND_LOST_CAVE_ROOM13_MAX_REVIVE` |

**[ItemMaxRevive](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/item_ball_scripts.inc#L657)**

1. `finditem ITEM_MAX_REVIVE`

## FiveIsland_LostCave_Room12

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_LostCave_Room12/map.json)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 5, 5 | `ITEM_BALL` | `FACE_DOWN` | `ItemSeaIncense` | `FLAG_HIDE_FIVE_ISLAND_LOST_CAVE_ROOM12_SEA_INCENSE` |

**[ItemSeaIncense](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/item_ball_scripts.inc#L653)**

1. `finditem ITEM_SEA_INCENSE`

## FiveIsland_LostCave_Room4

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_LostCave_Room4/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_LostCave_Room4/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 6, 4 | `WOMAN_1` | `FACE_DOWN` | `Laura` | `0` |

**[Laura](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_LostCave_Room4/scripts.inc#L4)**

1. **Combat** · `TRAINER_PSYCHIC_LAURA` · Natu 48, Natu 48, Xatu 49
2. Avant combat · `LauraIntro`<br>I think there is a mysterious power<br>at work in this cave.
3. Défaite · `LauraDefeat`<br>If you don't go into the right<br>tunnel, you won't get ahead.
4. Texte · `LauraPostBattle`<br>Earlier, a lady went into the caves<br>ahead.

## FiveIsland_House1

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_House1/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_House1/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 10, 2 | `WOMAN_3` | `FACE_UP` | `Woman` | `0` |

**[Woman](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_House1/scripts.inc#L4)**

1. Texte · `HusbandWentOffFishing`<br>Don't worry about buying anything<br>for dinner tonight!<br><br>…That's what my husband said when<br>he went off fishing today.<br><br>I'm not sure if I can count on him<br>to live up to that promise.

**Textes locaux sans appel direct dans les blocs ci-dessus**

- `JPText_HusbandWentOffFishing`<br>こんばんの　おかずは<br>ようい　しなくて　いいぞ！<br><br>って　だんなが<br>つりに　いったん　だけど‥<br>↳ しんじて　いいのかねえ

## FiveIsland_MemorialPillar

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_MemorialPillar/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_MemorialPillar/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 8, 44 | `MEMORIAL_MAN` | `FACE_UP_AND_LEFT` | `MemorialMan` | `0` |
| 12, 6 | `ROCKER` | `FACE_UP_LEFT_AND_RIGHT` | `Milo` | `0` |
| 14, 17 | `ROCKER` | `FACE_DOWN_UP_AND_LEFT` | `Chaz` | `0` |
| 17, 31 | `ROCKER` | `WANDER_AROUND (1, 1)` | `Harold` | `0` |
| 4, 47 | `ITEM_BALL` | `FACE_DOWN` | `ItemMetalCoat` | `FLAG_HIDE_FIVE_ISLAND_MEMORIAL_PILLAR_METAL_COAT` |
| 9, 43 | `sign` | `—` | `Memorial` | `—` |

**[MemorialMan](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_MemorialPillar/scripts.inc#L4)**

1. `goto_if_set FLAG_GOT_TM42_AT_MEMORIAL_PILLAR, AlreadyGotTM42`
2. `goto_if_set FLAG_NO_ROOM_FOR_TM42_AT_MEMORIAL_PILLAR, ReturnedForTM42`
3. Texte · `ScrubScrub`<br>Scrub, scrub…
4. Fermer la boîte
5. **MEMORIAL_MAN** · face au joueur
6. Attendre la fin des mouvements
7. Pause · `45`
8. Texte · `YourMonsLookHealthy`<br>Hello…<br>Your POKéMON look healthy…
9. **MEMORIAL_MAN** · pivot ↑
10. Attendre la fin des mouvements
11. Texte · `ThisIsWhereIBuriedMyOnix`<br>This is where I buried my ONIX…<br>It was named TECTONIX…

**[AlreadyGotTM42](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_MemorialPillar/scripts.inc#L20)**

1. Texte · `ScrubScrubTectonix`<br>Scrub, scrub…<br><br>… … …<br>TECTONIX…

**[ReturnedForTM42](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_MemorialPillar/scripts.inc#L25)**

1. Texte · `StillHaveThingAsMyThanks`<br>Oh, it's you from that time…<br><br>I still have that thing I wanted<br>you to have as my thanks.
2. Don · `ITEM_TM42`
3. `goto_if_eq VAR_RESULT, FALSE, NoRoomForTM42`
4. Appeler · `ReceivedTM42`

**[Memorial](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_MemorialPillar/scripts.inc#L33)**

1. `goto_if_questlog EventScript_ReleaseEnd`
2. `special QuestLog_CutRecording`
3. `goto_if_set FLAG_GOT_TM42_AT_MEMORIAL_PILLAR, MemorialLemonadeAlreadyPlaced`
4. `goto_if_set FLAG_NO_ROOM_FOR_TM42_AT_MEMORIAL_PILLAR, MemorialLemonadeAlreadyPlaced`
5. Texte · `HereLiesTectonixLemonadeOffering`<br>“Here lies TECTONIX” is engraved<br>on a boulder.<br><br>There is a LEMONADE placed as an<br>offering in front of the grave.
6. `checkitem ITEM_LEMONADE`
7. `goto_if_eq VAR_RESULT, TRUE, AskPlaceLemonade`

**[AskPlaceLemonade](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_MemorialPillar/scripts.inc#L45)**

1. `msgbox LeaveAnotherLemonadeOffering, MSGBOX_YESNO`
2. Texte · `LeaveAnotherLemonadeOffering`<br>Would you like to leave another<br>LEMONADE as an offering?
3. `goto_if_eq VAR_RESULT, YES, PlaceLemonade`

**[PlaceLemonade](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_MemorialPillar/scripts.inc#L51)**

1. Retrait · `ITEM_LEMONADE`
2. Texte · `PlacedCanOfLemonade`<br>{PLAYER} placed a can of LEMONADE<br>in front of the grave.
3. Fermer la boîte
4. **MEMORIAL_MAN** · pivot →
5. Attendre la fin des mouvements
6. Pause · `45`
7. **PLAYER** · pivot ←
8. Attendre la fin des mouvements
9. Texte · `ThankYouPleaseTakeThis`<br>Th-thank you…<br><br>That was my TECTONIX's favorite<br>drink…<br><br>I don't even know you, but your<br>act of kindness…<br><br>It's uplifted me a little.<br><br>Can you please take this as my<br>thanks?
10. Don · `ITEM_TM42`
11. `goto_if_eq VAR_RESULT, FALSE, NoRoomForTM42`
12. Appeler · `ReceivedTM42`

**[ReceivedTM42](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_MemorialPillar/scripts.inc#L68)**

1. Texte · `BeGoodToYourMonsToo`<br>Please be good to your POKéMON,<br>too.
2. **MEMORIAL_MAN** · pivot ↑
3. Attendre la fin des mouvements
4. Activer · `FLAG_GOT_TM42_AT_MEMORIAL_PILLAR`

**[NoRoomForTM42](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_MemorialPillar/scripts.inc#L75)**

1. Activer · `FLAG_NO_ROOM_FOR_TM42_AT_MEMORIAL_PILLAR`
2. Texte · `DontHaveRoomForIt`<br>If you don't have room for it,<br>I'll hold it for you till next time.

**[MemorialLemonadeAlreadyPlaced](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_MemorialPillar/scripts.inc#L81)**

1. Texte · `HereLiesTectonix`<br>Boulders and rocks are neatly piled<br>up as a cairn.<br><br>“Here lies TECTONIX” is engraved<br>on a boulder.

**[Milo](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2317)**

1. **Combat** · `TRAINER_BIRD_KEEPER_MILO` · Pidgey 47, Pidgeotto 49
2. Avant combat · `MiloIntro`<br>I'm the eldest of the BIRD<br>BROTHERS.<br><br>The best thing about birds…<br>It has to be the beak.
3. Défaite · `MiloDefeat`<br>Oh, so sharp!
4. `specialvar VAR_RESULT, ShouldTryRematchBattle`
5. `goto_if_eq VAR_RESULT, TRUE, MiloRematch`
6. Texte · `MiloPostBattle`<br>You can fly to FOUR ISLAND from<br>here.

**[MiloRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2324)**

1. **Combat** · `TRAINER_BIRD_KEEPER_MILO` · Pidgey 47, Pidgeotto 49
2. Avant combat · `MiloRematchIntro`<br>I'm the eldest of the BIRD<br>BROTHERS. Remember me?<br><br>That's right, I'm the one who loves<br>birds for their beaks!
3. Défaite · `MiloDefeat`<br>Oh, so sharp!
4. Texte · `MiloPostBattle`<br>You can fly to FOUR ISLAND from<br>here.

**[Chaz](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2329)**

1. **Combat** · `TRAINER_BIRD_KEEPER_CHAZ` · Spearow 47, Fearow 49
2. Avant combat · `ChazIntro`<br>I'm the middle kid of the BIRD<br>BROTHERS.<br><br>The best thing about birds…<br>It has to be the wings.
3. Défaite · `ChazDefeat`<br>Flap, flap!
4. `specialvar VAR_RESULT, ShouldTryRematchBattle`
5. `goto_if_eq VAR_RESULT, TRUE, ChazRematch`
6. Texte · `ChazPostBattle`<br>There was a really somber guy<br>over that way.

**[ChazRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2336)**

1. **Combat** · `TRAINER_BIRD_KEEPER_CHAZ` · Spearow 47, Fearow 49
2. Avant combat · `ChazRematchIntro`<br>I'm the middle kid of the BIRD<br>BROTHERS.<br><br>I'm the one that loves wings.<br>Let's battle again!
3. Défaite · `ChazDefeat`<br>Flap, flap!
4. Texte · `ChazPostBattle`<br>There was a really somber guy<br>over that way.

**[Harold](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2341)**

1. **Combat** · `TRAINER_BIRD_KEEPER_HAROLD` · Hoothoot 47, Noctowl 49
2. Avant combat · `HaroldIntro`<br>I'm the youngest of the BIRD<br>BROTHERS.<br><br>The best thing about birds…<br>It has to be the down.
3. Défaite · `HaroldDefeat`<br>Down is so comfy…<br>It makes me drowsy…
4. `specialvar VAR_RESULT, ShouldTryRematchBattle`
5. `goto_if_eq VAR_RESULT, TRUE, HaroldRematch`
6. Texte · `HaroldPostBattle`<br>It fills me with happiness when<br>bird POKéMON beg playfully…

**[HaroldRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2348)**

1. **Combat** · `TRAINER_BIRD_KEEPER_HAROLD` · Hoothoot 47, Noctowl 49
2. Avant combat · `HaroldRematchIntro`<br>I'm the youngest of the BIRD<br>BROTHERS.<br><br>I love birds for their down.<br>I didn't think I'd see you again!
3. Défaite · `HaroldDefeat`<br>Down is so comfy…<br>It makes me drowsy…
4. Texte · `HaroldPostBattle`<br>It fills me with happiness when<br>bird POKéMON beg playfully…

**[ItemMetalCoat](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/item_ball_scripts.inc#L549)**

1. `finditem ITEM_METAL_COAT`

## FiveIsland_LostCave_Room10

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_LostCave_Room10/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_LostCave_Room10/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 5, 5 | `LOST_CAVE_SELPHY` | `FACE_UP` | `0x0` | `FLAG_HIDE_LOST_CAVE_SELPHY` |
| 5, 2 | `ITEM_BALL` | `FACE_DOWN` | `ItemSilkScarf` | `FLAG_HIDE_FIVE_ISLAND_LOST_CAVE_ROOM10_SILK_SCARF` |

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_LostCave_Room10/scripts.inc#L1)**

1. `map_script MAP_SCRIPT_ON_RESUME, FiveIsland_LostCave_Room10_OnResume`
2. `map_script MAP_SCRIPT_ON_FRAME_TABLE, FiveIsland_LostCave_Room10_OnFrame`

**[OnResume](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_LostCave_Room10/scripts.inc#L6)**

1. `call_if_defeated TRAINER_LADY_SELPHY, StopSelphySceneTrigger`

**[StopSelphySceneTrigger](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_LostCave_Room10/scripts.inc#L10)**

1. État · `VAR_MAP_SCENE_FIVE_ISLAND_LOST_CAVE_ROOM10, 1`

**[OnFrame](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_LostCave_Room10/scripts.inc#L14)**

1. `map_script_2 VAR_MAP_SCENE_FIVE_ISLAND_LOST_CAVE_ROOM10, 0, FindSelphyScene`

**[FindSelphyScene](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_LostCave_Room10/scripts.inc#L18)**

1. **LOST_CAVE_SELPHY** · ← · pause 16 · → · pause 16 · pivot ↑ · pause 16 · pivot ↓
2. Attendre la fin des mouvements
3. Pause · `100`
4. **LOST_CAVE_SELPHY** · ↓ ×2
5. Attendre la fin des mouvements
6. Texte · `SelphyIntro`<br>W-what do you intend to do with<br>me?
7. `goto_if_questlog SelphyQuestLog`
8. **Combat** · `TRAINER_LADY_SELPHY` · Persian 49, Persian 49
9. Défaite · `SelphyDefeat`<br>Oh… I was afraid that you meant to<br>harm me.
10. Texte · `MayIAskYouToTakeMeHome`<br>I am so glad that you happened<br>here.<br><br>I grew rather bored of walking,<br>and I am feeling fatigued.<br><br>May I ask you to take me home<br>from here?
11. Fermer la boîte
12. Appeler · `SetSelphyFound`
13. Transfert · `MAP_FIVE_ISLAND_RESORT_GORGEOUS, 39, 10`

**[SetSelphyFound](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_LostCave_Room10/scripts.inc#L37)**

1. Activer · `FLAG_HIDE_LOST_CAVE_SELPHY`
2. Désactiver · `FLAG_HIDE_RESORT_GORGEOUS_SELPHY`
3. État · `VAR_MAP_SCENE_FIVE_ISLAND_LOST_CAVE_ROOM10, 1`
4. État · `VAR_MAP_SCENE_FIVE_ISLAND_RESORT_GORGEOUS, 1`

**[SelphyQuestLog](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_LostCave_Room10/scripts.inc#L44)**

1. `settrainerflag TRAINER_LADY_SELPHY`
2. Appeler · `SetSelphyFound`

**[ItemSilkScarf](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/item_ball_scripts.inc#L645)**

1. `finditem ITEM_SILK_SCARF`

## FiveIsland_WaterLabyrinth

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_WaterLabyrinth/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_WaterLabyrinth/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 14, 11 | `GENTLEMAN` | `FACE_DOWN` | `EggGentleman` | `0` |
| 9, 7 | `WOMAN_2` | `WANDER_AROUND (1, 1)` | `Alize` | `0` |

**[EggGentleman](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_WaterLabyrinth/scripts.inc#L4)**

1. `goto_if_questlog EventScript_ReleaseEnd`
2. `special QuestLog_CutRecording`
3. Se tourner vers le joueur
4. `goto_if_set FLAG_GOT_TOGEPI_EGG, PostEggComment`
5. `goto_if_set FLAG_NO_ROOM_FOR_TOGEPI_EGG, ReturnForEgg`
6. Texte · `LetMeTakeLookAtMons`<br>You travel all over the place,<br>don't you?<br><br>You're not driving your POKéMON<br>too harshly, are you?<br><br>Let me take a look.<br>… … …   … … …
7. `specialvar VAR_RESULT, GetLeadMonFriendship`
8. `goto_if_eq VAR_RESULT, 6, LeadMonMaxFriendship`
9. Texte · `HmmISeeIsee`<br>Ah, hmm…<br>I see, I see…

**[MonDaisyComment](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_WaterLabyrinth/scripts.inc#L18)**

1. `famechecker FAMECHECKER_DAISY, 2`
2. Texte · `CuteMonRemindsMeOfDaisy`<br>Oh, hello.<br>That's a cute {STR_VAR_2}.<br><br>Seeing it reminds me of a sweet <br>little girl I met while traveling.<br><br>She was gently grooming POKéMON…<br>She was a little angel.<br><br>That little girl's name…<br>I think it was DAISY.

**[LeadMonMaxFriendship](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_WaterLabyrinth/scripts.inc#L24)**

1. Texte · `TreatMonRightHaveThis`<br>Oh, impressive.<br>You treat your POKéMON right.<br><br>I think you can be entrusted with<br>this.<br><br>Please, I'd like you to have this.
2. Rejoindre · `TryGiveEgg`

**[TryGiveEgg](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_WaterLabyrinth/scripts.inc#L29)**

1. `getpartysize`
2. `goto_if_eq VAR_RESULT, PARTY_SIZE, NoRoomForEgg`
3. Activer · `FLAG_GOT_TOGEPI_EGG`
4. Œuf · `SPECIES_TOGEPI`
5. `playfanfare MUS_LEVEL_UP`
6. Texte · `ReceivedEggFromMan`<br>{PLAYER} received an EGG<br>from the man!
7. Appeler · `EventScript_RestorePrevTextColor`
8. Rejoindre · `PostEggComment`

**[PostEggComment](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_WaterLabyrinth/scripts.inc#L45)**

1. `bufferspeciesname STR_VAR_2, SPECIES_TOGEPI`
2. État · `VAR_0x8004, SPECIES_TOGEPI`
3. `specialvar VAR_RESULT, PlayerPartyContainsSpeciesWithPlayerID`
4. `goto_if_eq VAR_RESULT, TRUE, MonDaisyComment`
5. `bufferspeciesname STR_VAR_2, SPECIES_TOGETIC`
6. État · `VAR_0x8004, SPECIES_TOGETIC`
7. `specialvar VAR_RESULT, PlayerPartyContainsSpeciesWithPlayerID`
8. `goto_if_eq VAR_RESULT, TRUE, MonDaisyComment`
9. Texte · `GladIMetSomeoneLikeYou`<br>I received that EGG while I was<br>traveling.<br><br>I'm glad I met someone like you.

**[NoRoomForEgg](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_WaterLabyrinth/scripts.inc#L58)**

1. Activer · `FLAG_NO_ROOM_FOR_TOGEPI_EGG`
2. Texte · `DontHaveSpaceInYourParty`<br>…Unfortunately, you don't have<br>space for this in your party.<br><br>You'd better come back for it<br>another time.

**[ReturnForEgg](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_WaterLabyrinth/scripts.inc#L64)**

1. Rejoindre · `TryGiveEgg`

**[Alize](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2305)**

1. **Combat** · `TRAINER_PKMN_BREEDER_ALIZE` · Pikachu 48, Clefairy 48, Marill 48
2. Avant combat · `AlizeIntro`<br>This is an excellent environment<br>for raising POKéMON.
3. Défaite · `AlizeDefeat`<br>Your POKéMON are growing up<br>admirably well!
4. `specialvar VAR_RESULT, ShouldTryRematchBattle`
5. `goto_if_eq VAR_RESULT, TRUE, AlizeRematch`
6. Texte · `AlizePostBattle`<br>You know, I think you have the<br>talent to be a good BREEDER.

**[AlizeRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2312)**

1. **Combat** · `TRAINER_PKMN_BREEDER_ALIZE` · Pikachu 48, Clefairy 48, Marill 48
2. Avant combat · `AlizeRematchIntro`<br>Oh, hello!<br><br>Are you raising your POKéMON in a<br>good environment?
3. Défaite · `AlizeDefeat`<br>Your POKéMON are growing up<br>admirably well!
4. Texte · `AlizePostBattle`<br>You know, I think you have the<br>talent to be a good BREEDER.

**Textes locaux sans appel direct dans les blocs ci-dessus**

- `YouveComeBackForTheEgg`<br>やあ<br>タマゴを　もらいに<br>↳ きて　くれたんだね

## FiveIsland_LostCave_Room11

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_LostCave_Room11/map.json)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 5, 5 | `ITEM_BALL` | `FACE_DOWN` | `ItemLaxIncense` | `FLAG_HIDE_FIVE_ISLAND_LOST_CAVE_ROOM11_LAX_INCENSE` |

**[ItemLaxIncense](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/item_ball_scripts.inc#L649)**

1. `finditem ITEM_LAX_INCENSE`

## FiveIsland_LostCave_Room1

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_LostCave_Room1/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_LostCave_Room1/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 5, 4 | `HIKER` | `WANDER_AROUND (1, 1)` | `Lawson` | `0` |

**[Lawson](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_LostCave_Room1/scripts.inc#L4)**

1. **Combat** · `TRAINER_RUIN_MANIAC_LAWSON` · Onix 47, Graveler 48, Marowak 49
2. Avant combat · `LawsonIntro`<br>Aiyeeeeeh!<br><br>I thought this was an ancient ruin.<br>But it's teeming with ghosts!
3. Défaite · `LawsonDefeat`<br>Aiyeeeeeh!<br>Mercy!
4. Texte · `LawsonPostBattle`<br>I'm trying to get out of here, but<br>I always end up at the same spot.<br><br>Maybe the number of boulders is<br>a hint…

## FiveIsland_PokemonCenter_2F

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_PokemonCenter_2F/map.json)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 6, 2 | `CABLE_CLUB_RECEPTIONIST` | `FACE_DOWN` | `Common_EventScript_UnionRoomAttendant` | `0` |
| 2, 2 | `CABLE_CLUB_RECEPTIONIST` | `FACE_DOWN` | `Common_EventScript_WirelessClubAttendant` | `0` |
| 10, 2 | `CABLE_CLUB_RECEPTIONIST` | `FACE_DOWN` | `Common_EventScript_DirectCornerAttendant` | `0` |
| 1, 2 | `MG_DELIVERYMAN` | `FACE_DOWN` | `CableClub_EventScript_MysteryGiftMan` | `FLAG_HIDE_MG_DELIVERYMEN` |

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_PokemonCenter_2F/scripts.inc#L1)**

1. `map_script MAP_SCRIPT_ON_FRAME_TABLE, CableClub_OnFrame`
2. `map_script MAP_SCRIPT_ON_WARP_INTO_MAP_TABLE, CableClub_OnWarp`
3. `map_script MAP_SCRIPT_ON_LOAD, CableClub_OnLoad`
4. `map_script MAP_SCRIPT_ON_TRANSITION, CableClub_OnTransition`

**[Colosseum](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_PokemonCenter_2F/scripts.inc#L9)**

1. Appeler · `CableClub_EventScript_Colosseum`

**[TradeCenter](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_PokemonCenter_2F/scripts.inc#L13)**

1. Appeler · `CableClub_EventScript_TradeCenter`

**[RecordCorner](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_PokemonCenter_2F/scripts.inc#L17)**

1. Appeler · `CableClub_EventScript_RecordCorner`

## FiveIsland_House2

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_House2/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_House2/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 2, 3 | `OLD_MAN_1` | `WANDER_AROUND (1, 2)` | `OldMan` | `0` |

**[OldMan](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_House2/scripts.inc#L4)**

1. Texte · `MeadowBelongedToFamily`<br>That MEADOW has belonged to our<br>family for generations.<br><br>I should have had a giant mansion<br>built on it.<br><br>It would be preferable to having<br>those thugs run wild on it!

## FiveIsland_ResortGorgeous_House

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_ResortGorgeous_House/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_ResortGorgeous_House/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 4, 4 | `RESORT_GORGEOUS_HOUSE_SELPHY` | `FACE_RIGHT` | `Selphy` | `FLAG_HIDE_RESORT_GORGEOUS_INSIDE_SELPHY` |
| 6, 2 | `RESORT_GORGEOUS_HOUSE_BUTLER` | `FACE_DOWN` | `Butler` | `FLAG_HIDE_SELPHYS_BUTLER` |
| 9, 1 | `sign` | `—` | `PokemonJournal` | `—` |
| 8, 1 | `sign` | `—` | `PokemonJournal` | `—` |

**[Selphy](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_ResortGorgeous_House/scripts.inc#L6)**

1. `goto_if_questlog EventScript_ReleaseEnd`
2. `special QuestLog_CutRecording`
3. Se tourner vers le joueur
4. `goto_if_set SHOWN_REQUESTED_MON, JustFulfilledRequest`
5. `goto_if_eq VAR_RESORT_GORGEOUS_REQUESTED_MON, 0xFFFF, RequestTookTooLong`
6. `goto_if_ne VAR_RESORT_GORGEOUS_REQUESTED_MON, SPECIES_NONE, CheckForRequestedMon`
7. Texte · `PleaseHearMyWish`<br>SELPHY: Oh?<br>Do I know you from somewhere?<br><br>Oh, but that doesn't matter.<br><br>I am exquisitely bored.<br>Please, hear my wish.
8. Rejoindre · `RequestMon`

**[RequestMon](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_ResortGorgeous_House/scripts.inc#L18)**

1. `special SampleResortGorgeousMonAndReward`
2. Texte · `WishToSeeMonPlease`<br>I wish to see a POKéMON.<br>A darling {STR_VAR_1}.<br><br>I want to see one right away.<br>Please, make my wish come true.

**[RequestTookTooLong](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_ResortGorgeous_House/scripts.inc#L24)**

1. Texte · `OhImTiredOfWaiting`<br>SELPHY: Oh, I'm tired of this.<br>I'm tired of waiting for you.<br><br>I'll forgive you this time, but<br>please don't fail me next time.
2. Rejoindre · `RequestMon`

**[CheckForRequestedMon](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_ResortGorgeous_House/scripts.inc#L29)**

1. `copyvar VAR_0x8004, VAR_RESORT_GORGEOUS_REQUESTED_MON`
2. `specialvar VAR_RESULT, DoesPlayerPartyContainSpecies`
3. `goto_if_eq VAR_RESULT, TRUE, ShowRequestedMon`
4. Rejoindre · `RequestMon`

**[ShowRequestedMon](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_ResortGorgeous_House/scripts.inc#L36)**

1. `special SampleResortGorgeousMonAndReward`
2. Texte · `MonYouCaughtForMeThankYou`<br>SELPHY: Oh, hello, there.<br><br>Oh, my gracious. That must be the<br>{STR_VAR_1} you caught for me.<br><br>Giggle…<br>I see a resemblance to you.<br><br>Thank you so kindly.<br><br>… …  … …  … …<br>Is something the matter?<br><br>You may leave.<br><br>… …  … …  … …<br>Oh, fine. I understand now.<br><br>SEBASTIAN!<br>I need you here this instant!
3. Faire apparaître · `RESORT_GORGEOUS_HOUSE_BUTLER`
4. **RESORT_GORGEOUS_HOUSE_BUTLER** · sur place ↓
5. Attendre la fin des mouvements
6. Texte · `ButlerYesMyLady`<br>Butler: Yes, my lady.
7. **RESORT_GORGEOUS_HOUSE_SELPHY** · pivot ↑
8. Attendre la fin des mouvements
9. Texte · `SelphyGiveTokenOfAppreciation`<br>SELPHY: See to it that this person<br>is given a token of appreciation.
10. Texte · `ButlerIShallDoAsYouBid`<br>Butler: I shall do as you bid,<br>my lady.
11. Fermer la boîte
12. `call_if_eq VAR_FACING, DIR_NORTH, ButlerApproachPlayerNorth`
13. `call_if_eq VAR_FACING, DIR_SOUTH, ButlerApproachPlayerSouth`
14. `call_if_eq VAR_FACING, DIR_EAST, ButlerApproachPlayerEast`
15. `call_if_eq VAR_FACING, DIR_WEST, ButlerApproachPlayerWest`
16. `copyobjectxytoperm RESORT_GORGEOUS_HOUSE_BUTLER`
17. Texte · `ButlerPleaseAcceptThisAsHerThanks`<br>Butler: I sincerely thank you for<br>pleasing Lady SELPHY.<br><br>Please accept this as her thanks…
18. Don · `VAR_RESORT_GORGEOUS_REWARD`
19. `goto_if_eq VAR_RESULT, FALSE, NoRoomForReward`
20. Activer · `SHOWN_REQUESTED_MON`
21. État · `VAR_RESORT_GORGEOUS_REQUESTED_MON, SPECIES_NONE`

**[ButlerApproachPlayerNorth](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_ResortGorgeous_House/scripts.inc#L64)**

1. **RESORT_GORGEOUS_HOUSE_SELPHY** · pivot ↓
2. **RESORT_GORGEOUS_HOUSE_BUTLER** · ← ×3 · ↓ ×3 · pivot →
3. Attendre la fin des mouvements
4. **PLAYER** · pivot ←
5. Attendre la fin des mouvements

**[ButlerApproachPlayerSouth](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_ResortGorgeous_House/scripts.inc#L72)**

1. **RESORT_GORGEOUS_HOUSE_BUTLER** · ← ×2 · pivot ↓
2. Attendre la fin des mouvements
3. **PLAYER** · pivot ↑
4. Attendre la fin des mouvements

**[ButlerApproachPlayerEast](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_ResortGorgeous_House/scripts.inc#L79)**

1. **RESORT_GORGEOUS_HOUSE_SELPHY** · pivot ←
2. **RESORT_GORGEOUS_HOUSE_BUTLER** · ← ×3 · ↓
3. Attendre la fin des mouvements
4. **PLAYER** · pivot ↑
5. Attendre la fin des mouvements

**[ButlerApproachPlayerWest](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_ResortGorgeous_House/scripts.inc#L87)**

1. **RESORT_GORGEOUS_HOUSE_BUTLER** · ↑
2. Attendre la fin des mouvements

**[NoRoomForReward](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_ResortGorgeous_House/scripts.inc#L92)**

1. Texte · `ButlerBagAppearsToBeFull`<br>Butler: Your BAG appears to be<br>unfortunately full.
2. Texte · `OhHowDisappointing`<br>Oh…<br>How disappointing.
3. Activer · `SHOWN_REQUESTED_MON`
4. État · `VAR_RESORT_GORGEOUS_REQUESTED_MON, SPECIES_NONE`

**[JustFulfilledRequest](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_ResortGorgeous_House/scripts.inc#L102)**

1. Texte · `SelphyWishYouBestOfLuck`<br>SELPHY: I wish you the best of<br>luck.

**[Butler](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_ResortGorgeous_House/scripts.inc#L141)**

1. Texte · `LadySelphySmileHasBrillianceOfSun`<br>Butler: The smile of Lady SELPHY<br>has the brilliance of the sun.<br><br>Please, I beg you to bring joy<br>to Lady SELPHY.

## FiveIsland_PokemonCenter_1F

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_PokemonCenter_1F/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_PokemonCenter_1F/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 7, 2 | `FIVE_ISLAND_NURSE` | `FACE_DOWN` | `Nurse` | `0` |
| 9, 4 | `COOLTRAINER_F` | `FACE_UP` | `CooltrainerF` | `0` |
| 4, 8 | `CHEF` | `WANDER_LEFT_AND_RIGHT (1, 1)` | `Chef` | `0` |
| 2, 1 | `0` | `INVISIBLE` | `PokemonJournal` | `FLAG_HIDE_POSTGAME_GOSSIPERS` |
| 3, 1 | `0` | `INVISIBLE` | `PokemonJournal` | `FLAG_HIDE_POSTGAME_GOSSIPERS` |

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_PokemonCenter_1F/scripts.inc#L1)**

1. `map_script MAP_SCRIPT_ON_TRANSITION, FiveIsland_PokemonCenter_1F_OnTransition`
2. `map_script MAP_SCRIPT_ON_RESUME, CableClub_OnResume`

**[OnTransition](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_PokemonCenter_1F/scripts.inc#L6)**

1. `setrespawn HEAL_LOCATION_FIVE_ISLAND`

**[Nurse](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_PokemonCenter_1F/scripts.inc#L10)**

1. Se tourner vers le joueur
2. Appeler · `EventScript_PkmnCenterNurse`

**[Chef](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_PokemonCenter_1F/scripts.inc#L17)**

1. Texte · `OnMyWayToPrepareMeal`<br>I'm on my way to prepare a meal<br>for a certain high-society person.

**[CooltrainerF](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FiveIsland_PokemonCenter_1F/scripts.inc#L21)**

1. Texte · `YoureOnQuestToCatchEveryMon`<br>You're on a quest to catch every<br>single kind of POKéMON?<br><br>…How incredible. Please tell me if<br>you catch a strong one!

## SixIsland_WaterPath_House2

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_WaterPath_House2/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_WaterPath_House2/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 7, 4 | `MAN` | `FACE_UP_AND_LEFT` | `Man` | `0` |

**[Man](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_WaterPath_House2/scripts.inc#L4)**

1. Texte · `MyNeighborMeasuredMe`<br>My height is 67.0 inches on the<br>button.<br><br>I know it is this precisely because<br>my neighbor measured me.

## SixIsland_PokemonCenter_2F

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_PokemonCenter_2F/map.json)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 6, 2 | `CABLE_CLUB_RECEPTIONIST` | `FACE_DOWN` | `Common_EventScript_UnionRoomAttendant` | `0` |
| 2, 2 | `CABLE_CLUB_RECEPTIONIST` | `FACE_DOWN` | `Common_EventScript_WirelessClubAttendant` | `0` |
| 10, 2 | `CABLE_CLUB_RECEPTIONIST` | `FACE_DOWN` | `Common_EventScript_DirectCornerAttendant` | `0` |
| 1, 2 | `MG_DELIVERYMAN` | `FACE_DOWN` | `CableClub_EventScript_MysteryGiftMan` | `FLAG_HIDE_MG_DELIVERYMEN` |

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_PokemonCenter_2F/scripts.inc#L1)**

1. `map_script MAP_SCRIPT_ON_FRAME_TABLE, CableClub_OnFrame`
2. `map_script MAP_SCRIPT_ON_WARP_INTO_MAP_TABLE, CableClub_OnWarp`
3. `map_script MAP_SCRIPT_ON_LOAD, CableClub_OnLoad`
4. `map_script MAP_SCRIPT_ON_TRANSITION, CableClub_OnTransition`

**[Colosseum](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_PokemonCenter_2F/scripts.inc#L9)**

1. Appeler · `CableClub_EventScript_Colosseum`

**[TradeCenter](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_PokemonCenter_2F/scripts.inc#L13)**

1. Appeler · `CableClub_EventScript_TradeCenter`

**[RecordCorner](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_PokemonCenter_2F/scripts.inc#L17)**

1. Appeler · `CableClub_EventScript_RecordCorner`

## SixIsland_WaterPath

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_WaterPath/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_WaterPath/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 12, 13 | `WOMAN_2` | `FACE_DOWN_UP_AND_LEFT` | `Rose` | `0` |
| 11, 52 | `ROCKER` | `FACE_UP` | `Edward` | `0` |
| 13, 35 | `SWIMMER_M_WATER` | `LOOK_AROUND` | `Samir` | `0` |
| 15, 45 | `SWIMMER_F_WATER` | `WANDER_AROUND (1, 1)` | `Denise` | `0` |
| 6, 21 | `LITTLE_GIRL` | `FACE_DOWN` | `Miu` | `0` |
| 7, 21 | `LITTLE_GIRL` | `FACE_DOWN` | `Mia` | `0` |
| 11, 76 | `HIKER` | `FACE_UP_AND_LEFT` | `Earl` | `0` |
| 17, 19 | `ITEM_BALL` | `FACE_DOWN` | `ItemElixir` | `FLAG_HIDE_SIX_ISLAND_WATER_PATH_ELIXIR` |
| 17, 87 | `ITEM_BALL` | `FACE_DOWN` | `ItemDragonScale` | `FLAG_HIDE_SIX_ISLAND_WATER_PATH_DRAGON_SCALE` |
| 8, 14 | `sign` | `—` | `HornWantedSign` | `—` |
| 12, 54 | `sign` | `—` | `RouteSign` | `—` |

**[HornWantedSign](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_WaterPath/scripts.inc#L4)**

1. Texte · `WantedUltimateHorn`<br>Wanted!<br>The Ultimate Horn!

**[RouteSign](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_WaterPath/scripts.inc#L8)**

1. Texte · `RouteSign`<br>WATER PATH<br>Leads to RUIN VALLEY

**[Rose](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2425)**

1. **Combat** · `TRAINER_AROMA_LADY_ROSE` · Sunkern 49, Sunflora 49
2. Avant combat · `RoseIntro`<br>I let a pleasant breeze lead me<br>all the way here.
3. Défaite · `RoseDefeat`<br>Giggle… You're so cute when you're<br>determined.
4. `specialvar VAR_RESULT, ShouldTryRematchBattle`
5. `goto_if_eq VAR_RESULT, TRUE, RoseRematch`
6. Texte · `RosePostBattle`<br>I want to go to the woods over<br>there, but…<br><br>There are lots of BUG POKéMON.<br>They scare me a little.

**[RoseRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2432)**

1. **Combat** · `TRAINER_AROMA_LADY_ROSE` · Sunkern 49, Sunflora 49
2. Avant combat · `RoseRematchIntro`<br>Oh, hello.<br>A pleasant breeze is blowing again.
3. Défaite · `RoseDefeat`<br>Giggle… You're so cute when you're<br>determined.
4. Texte · `RosePostBattle`<br>I want to go to the woods over<br>there, but…<br><br>There are lots of BUG POKéMON.<br>They scare me a little.

**[Edward](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2437)**

1. **Combat** · `TRAINER_JUGGLER_EDWARD` · Voltorb 46, Voltorb 46, Electrode 47, Mr_Mime 48
2. Avant combat · `EdwardIntro`<br>I'm practicing in secret so no one<br>can see me.
3. Défaite · `EdwardDefeat`<br>Nobody saw me losing, right?
4. `specialvar VAR_RESULT, ShouldTryRematchBattle`
5. `goto_if_eq VAR_RESULT, TRUE, EdwardRematch`
6. Texte · `EdwardPostBattle`<br>As a performer, I don't want people<br>to know about the effort I put in.

**[EdwardRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2444)**

1. **Combat** · `TRAINER_JUGGLER_EDWARD` · Voltorb 46, Voltorb 46, Electrode 47, Mr_Mime 48
2. Avant combat · `EdwardRematchIntro`<br>Hehehe, I'm practicing in secret<br>again.
3. Défaite · `EdwardDefeat`<br>Nobody saw me losing, right?
4. Texte · `EdwardPostBattle`<br>As a performer, I don't want people<br>to know about the effort I put in.

**[Samir](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2449)**

1. **Combat** · `TRAINER_SWIMMER_MALE_SAMIR` · Gyarados 50
2. Avant combat · `SamirIntro`<br>What, you're suggesting that you're<br>sick of seeing SWIMMERS like me?<br><br>Aww, don't be hatin'!
3. Défaite · `SamirDefeat`<br>Oh, no, no, no.
4. `specialvar VAR_RESULT, ShouldTryRematchBattle`
5. `goto_if_eq VAR_RESULT, TRUE, SamirRematch`
6. Texte · `SamirPostBattle`<br>I couldn't lift the stigma of being<br>a SWIMMER…

**[SamirRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2456)**

1. **Combat** · `TRAINER_SWIMMER_MALE_SAMIR` · Gyarados 50
2. Avant combat · `SamirRematchIntro`<br>What, you're sick of seeing<br>SWIMMERS like me?<br><br>Aww, don't be hatin'!<br>Battle with me again.
3. Défaite · `SamirDefeat`<br>Oh, no, no, no.
4. Texte · `SamirPostBattle`<br>I couldn't lift the stigma of being<br>a SWIMMER…

**[Denise](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2461)**

1. **Combat** · `TRAINER_SWIMMER_FEMALE_DENISE` · Chinchou 49, Lanturn 49
2. Avant combat · `DeniseIntro`<br>My boyfriend's always busy, so I<br>come swimming by myself.
3. Défaite · `DeniseDefeat`<br>Awww, I knew this would happen!
4. `specialvar VAR_RESULT, ShouldTryRematchBattle`
5. `goto_if_eq VAR_RESULT, TRUE, DeniseRematch`
6. Texte · `DenisePostBattle`<br>When I can't be with my boyfriend,<br>I spend time with the POKéMON he<br>↳ gave me.

**[DeniseRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2468)**

1. **Combat** · `TRAINER_SWIMMER_FEMALE_DENISE` · Chinchou 49, Lanturn 49
2. Avant combat · `DeniseRematchIntro`<br>Sigh…<br>My boyfriend's busy again…
3. Défaite · `DeniseDefeat`<br>Awww, I knew this would happen!
4. Texte · `DenisePostBattle`<br>When I can't be with my boyfriend,<br>I spend time with the POKéMON he<br>↳ gave me.

**[Miu](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2473)**

1. **Combat** · `TRAINER_TWINS_MIU_MIA` · Pikachu 50, Pikachu 50
2. Avant combat · `MiuIntro`<br>MIU: Hello, POKéMON!<br>It's time to play!
3. Défaite · `MiuDefeat`<br>MIU: Oh, no!<br>Mommy!
4. Défaite · `MiuNotEnoughMons`<br>MIU: MIA and I are TWINS.<br>We want to battle together.
5. `specialvar VAR_RESULT, ShouldTryRematchBattle`
6. `goto_if_eq VAR_RESULT, TRUE, MiuRematch`
7. Texte · `MiuPostBattle`<br>MIU: It makes me all sad inside<br>when we lose…

**[MiuRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2480)**

1. **Combat** · `TRAINER_TWINS_MIU_MIA` · Pikachu 50, Pikachu 50
2. Avant combat · `MiuRematchIntro`<br>MIU: Hello, POKéMON!<br>It's time to play again!
3. Défaite · `MiuDefeat`<br>MIU: Oh, no!<br>Mommy!
4. Défaite · `MiuNotEnoughMons`<br>MIU: MIA and I are TWINS.<br>We want to battle together.
5. Texte · `MiuPostBattle`<br>MIU: It makes me all sad inside<br>when we lose…

**[Mia](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2485)**

1. **Combat** · `TRAINER_TWINS_MIU_MIA` · Pikachu 50, Pikachu 50
2. Avant combat · `MiaIntro`<br>MIA: Hello, POKéMON!<br>It's time to battle!
3. Défaite · `MiaDefeat`<br>MIA: You're mean!<br>You're bad for winning!
4. Défaite · `MiaNotEnoughMons`<br>MIA: Oh, you only have one<br>POKéMON?<br><br>Don't you feel lonesome?
5. `specialvar VAR_RESULT, ShouldTryRematchBattle`
6. `goto_if_eq VAR_RESULT, TRUE, MiaRematch`
7. Texte · `MiaPostBattle`<br>MIA: Ohh…<br>I'm sorry, my POKéMON…

**[MiaRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2492)**

1. **Combat** · `TRAINER_TWINS_MIU_MIA` · Pikachu 50, Pikachu 50
2. Avant combat · `MiaRematchIntro`<br>MIA: Hello, POKéMON!<br>It's time to battle again!
3. Défaite · `MiaDefeat`<br>MIA: You're mean!<br>You're bad for winning!
4. Défaite · `MiaNotEnoughMons`<br>MIA: Oh, you only have one<br>POKéMON?<br><br>Don't you feel lonesome?
5. Texte · `MiaPostBattle`<br>MIA: Ohh…<br>I'm sorry, my POKéMON…

**[Earl](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2497)**

1. **Combat** · `TRAINER_HIKER_EARL` · Onix 49, Machoke 49
2. Avant combat · `EarlIntro`<br>Tell me, where are the mountains<br>around these parts?
3. Défaite · `EarlDefeat`<br>I lost my way while I was busy<br>battling!
4. `specialvar VAR_RESULT, ShouldTryRematchBattle`
5. `goto_if_eq VAR_RESULT, TRUE, EarlRematch`
6. Texte · `EarlPostBattle`<br>Aren't there any mountains around<br>these parts?

**[EarlRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2504)**

1. **Combat** · `TRAINER_HIKER_EARL` · Onix 49, Machoke 49
2. Avant combat · `EarlRematchIntro`<br>Come on, tell me, where are the<br>mountains around these parts?
3. Défaite · `EarlDefeat`<br>I lost my way while I was busy<br>battling!
4. Texte · `EarlPostBattle`<br>Aren't there any mountains around<br>these parts?

**[ItemElixir](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/item_ball_scripts.inc#L557)**

1. `finditem ITEM_ELIXIR`

**[ItemDragonScale](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/item_ball_scripts.inc#L561)**

1. `finditem ITEM_DRAGON_SCALE`

## SixIsland_GreenPath

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_GreenPath/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_GreenPath/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 11, 8 | `WOMAN_1` | `FACE_DOWN_UP_AND_RIGHT` | `Jaclyn` | `0` |
| 40, 10 | `sign` | `—` | `LeftRouteSign` | `—` |
| 69, 10 | `sign` | `—` | `RightRouteSign` | `—` |

**[RightRouteSign](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_GreenPath/scripts.inc#L4)**

1. Texte · `LeftRouteSign`<br>GREEN PATH<br>PATTERN BUSH AHEAD

**[LeftRouteSign](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_GreenPath/scripts.inc#L8)**

1. Texte · `RightRouteSign`<br>GREEN PATH<br>Think Green, Keep Nature Clean!

**[Jaclyn](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2413)**

1. **Combat** · `TRAINER_PSYCHIC_JACLYN` · Natu 48, Slowbro 48, Kadabra 49
2. Avant combat · `JaclynIntro`<br>…Huh?<br><br>I was envisioning my house, but<br>this is where I TELEPORT?
3. Défaite · `JaclynDefeat`<br>Big boo-boo!
4. `specialvar VAR_RESULT, ShouldTryRematchBattle`
5. `goto_if_eq VAR_RESULT, TRUE, JaclynRematch`
6. Texte · `JaclynPostBattle`<br>I am so scatterbrained!<br><br>I need to focus so I can TELEPORT<br>properly to my house!

**[JaclynRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2420)**

1. **Combat** · `TRAINER_PSYCHIC_JACLYN` · Natu 48, Slowbro 48, Kadabra 49
2. Avant combat · `JaclynRematchIntro`<br>…Huh?<br><br>I envision my house, but TELEPORT<br>always brings me here!
3. Défaite · `JaclynDefeat`<br>Big boo-boo!
4. Texte · `JaclynPostBattle`<br>I am so scatterbrained!<br><br>I need to focus so I can TELEPORT<br>properly to my house!

## SixIsland_OutcastIsland

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_OutcastIsland/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_OutcastIsland/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 9, 24 | `ROCKET_M` | `LOOK_AROUND` | `Rocket` | `FLAG_HIDE_FIVE_ISLAND_ROCKETS` |
| 12, 15 | `FISHER` | `FACE_UP` | `Tylor` | `0` |
| 13, 34 | `SWIMMER_M_WATER` | `LOOK_AROUND` | `Mymo` | `0` |
| 14, 61 | `SWIMMER_F_WATER` | `WALK_SEQUENCE_DOWN_LEFT_UP_RIGHT (2, 4)` | `Nicole` | `0` |
| 10, 44 | `SWIMMER_F_WATER` | `FACE_UP` | `Ava` | `0` |
| 11, 44 | `TUBER_M_WATER` | `FACE_UP` | `Geb` | `0` |
| 11, 16 | `ITEM_BALL` | `FACE_DOWN` | `ItemPPUp` | `FLAG_HIDE_SIX_ISLAND_OUTCAST_ISLAND_PP_UP` |

**[Rocket](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_OutcastIsland/scripts.inc#L4)**

1. **Combat** · `TRAINER_TEAM_ROCKET_GRUNT_46` · Muk 48, Golbat 48, Raticate 48
2. Avant combat · `RocketIntro`<br>There're no rare POKéMON around<br>these parts! Not a one!<br><br>That burns me up, man.<br>I'll take it out on you!
3. Défaite · `RocketDefeat`<br>…Huh?
4. Texte · `RocketPostBattle`<br>So listen, you haven't seen any<br>rare POKéMON, have you?

**[Tylor](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2353)**

1. **Combat** · `TRAINER_FISHERMAN_TYLOR` · Qwilfish 49, Qwilfish 49
2. Avant combat · `TylorIntro`<br>I'm having no luck at all.<br>A battle'd be a change of pace!
3. Défaite · `TylorDefeat`<br>Nope, no luck at all…
4. `specialvar VAR_RESULT, ShouldTryRematchBattle`
5. `goto_if_eq VAR_RESULT, TRUE, TylorRematch`
6. Texte · `TylorPostBattle`<br>I can't very well go home without<br>catching something, though.

**[TylorRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2360)**

1. **Combat** · `TRAINER_FISHERMAN_TYLOR` · Qwilfish 49, Qwilfish 49
2. Avant combat · `TylorRematchIntro`<br>I'm still having no luck at all.<br>A battle'd be a change of pace!
3. Défaite · `TylorDefeat`<br>Nope, no luck at all…
4. Texte · `TylorPostBattle`<br>I can't very well go home without<br>catching something, though.

**[Mymo](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2365)**

1. **Combat** · `TRAINER_SWIMMER_MALE_MYMO` · Kingler 49, Wartortle 49
2. Avant combat · `MymoIntro`<br>Gasp… Gasp…<br><br>I swam here from SIX ISLE PORT<br>in one go.
3. Défaite · `MymoDefeat`<br>Gasp…<br>Gasp…
4. `specialvar VAR_RESULT, ShouldTryRematchBattle`
5. `goto_if_eq VAR_RESULT, TRUE, MymoRematch`
6. Texte · `MymoPostBattle`<br>I'm only at the halfway point…<br>I'm beat…

**[MymoRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2372)**

1. **Combat** · `TRAINER_SWIMMER_MALE_MYMO` · Kingler 49, Wartortle 49
2. Avant combat · `MymoRematchIntro`<br>Gasp… Gasp…<br><br>I swam here from SIX ISLAND's port<br>in one go again.
3. Défaite · `MymoDefeat`<br>Gasp…<br>Gasp…
4. Texte · `MymoPostBattle`<br>I'm only at the halfway point…<br>I'm beat…

**[Nicole](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2377)**

1. **Combat** · `TRAINER_SWIMMER_FEMALE_NICOLE` · Marill 50
2. Avant combat · `NicoleIntro`<br>It's not so easy sending POKéMON<br>out while swimming, you know?
3. Défaite · `NicoleDefeat`<br>I didn't lose to you at swimming.<br>This doesn't bother me.
4. `specialvar VAR_RESULT, ShouldTryRematchBattle`
5. `goto_if_eq VAR_RESULT, TRUE, NicoleRematch`
6. Texte · `NicolePostBattle`<br>Are you headed for the island up<br>past here?<br><br>I didn't see anything interesting<br>there.

**[NicoleRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2384)**

1. **Combat** · `TRAINER_SWIMMER_FEMALE_NICOLE` · Marill 50
2. Avant combat · `NicoleRematchIntro`<br>You always come along while I'm<br>swimming.
3. Défaite · `NicoleDefeat`<br>I didn't lose to you at swimming.<br>This doesn't bother me.
4. Texte · `NicolePostBattle`<br>Are you headed for the island up<br>past here?<br><br>I didn't see anything interesting<br>there.

**[Ava](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2389)**

1. **Combat** · `TRAINER_SIS_AND_BRO_AVA_GEB` · Poliwhirl 50, Starmie 50
2. Avant combat · `AvaIntro`<br>AVA: Let's have a two-on-two<br>marine battle!
3. Défaite · `AvaDefeat`<br>AVA: Oh, you're amazing!<br>Even better, you're on your own!
4. Défaite · `AvaNotEnoughMons`<br>AVA: You're challenging us to<br>a battle?<br><br>You'll need at least two POKéMON<br>if you want to do that.
5. `specialvar VAR_RESULT, ShouldTryRematchBattle`
6. `goto_if_eq VAR_RESULT, TRUE, AvaRematch`
7. Texte · `AvaPostBattle`<br>AVA: You know, I do prefer the<br>sea over any pool.

**[AvaRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2396)**

1. **Combat** · `TRAINER_SIS_AND_BRO_AVA_GEB` · Poliwhirl 50, Starmie 50
2. Avant combat · `AvaRematchIntro`<br>AVA: Let's have another<br>two-on-two marine battle today!
3. Défaite · `AvaDefeat`<br>AVA: Oh, you're amazing!<br>Even better, you're on your own!
4. Défaite · `AvaNotEnoughMons`<br>AVA: You're challenging us to<br>a battle?<br><br>You'll need at least two POKéMON<br>if you want to do that.
5. Texte · `AvaPostBattle`<br>AVA: You know, I do prefer the<br>sea over any pool.

**[Geb](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2401)**

1. **Combat** · `TRAINER_SIS_AND_BRO_AVA_GEB` · Poliwhirl 50, Starmie 50
2. Avant combat · `GebIntro`<br>GEB: Big Sister, help!<br>Please battle with me!
3. Défaite · `GebDefeat`<br>GEB: Wow, Big Sister, this person's<br>really good!
4. Défaite · `GebNotEnoughMons`<br>GEB: Please battle against me and<br>my sister!<br><br>…Oh, you don't have two POKéMON?
5. `specialvar VAR_RESULT, ShouldTryRematchBattle`
6. `goto_if_eq VAR_RESULT, TRUE, GebRematch`
7. Texte · `GebPostBattle`<br>GEB: I'm hanging onto my sister<br>because I can't touch the bottom.

**[GebRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2408)**

1. **Combat** · `TRAINER_SIS_AND_BRO_AVA_GEB` · Poliwhirl 50, Starmie 50
2. Avant combat · `GebRematchIntro`<br>GEB: My big sister and I are way<br>tougher than before!
3. Défaite · `GebDefeat`<br>GEB: Wow, Big Sister, this person's<br>really good!
4. Défaite · `GebNotEnoughMons`<br>GEB: Please battle against me and<br>my sister!<br><br>…Oh, you don't have two POKéMON?
5. Texte · `GebPostBattle`<br>GEB: I'm hanging onto my sister<br>because I can't touch the bottom.

**[ItemPPUp](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/item_ball_scripts.inc#L553)**

1. `finditem ITEM_PP_UP`

## SixIsland_Harbor

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_Harbor/map.json)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 8, 9 | `SEAGALLOP` | `FACE_DOWN` | `0x0` | `0` |
| 8, 6 | `SAILOR` | `FACE_UP` | `Sailor` | `0` |

**[Sailor](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_Harbor/scripts.inc#L4)**

1. Se tourner vers le joueur
2. Texte · `WhereDoYouWantToSail`<br>Ahoy, there!<br>Where do you want to sail?
3. État · `VAR_0x8004, SEAGALLOP_SIX_ISLAND`
4. Rejoindre · `EventScript_ChooseDestFromIsland`

## SixIsland_WaterPath_House1

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_WaterPath_House1/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_WaterPath_House1/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 3, 4 | `BEAUTY` | `FACE_DOWN` | `Beauty` | `0` |
| 9, 1 | `sign` | `—` | `SizeRecord` | `—` |

**[Beauty](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_WaterPath_House1/scripts.inc#L4)**

1. Se tourner vers le joueur
2. `goto_if_questlog EventScript_ReleaseEnd`
3. `special QuestLog_CutRecording`
4. État · `VAR_0x8004, SPECIES_HERACROSS`
5. `specialvar VAR_RESULT, DoesPlayerPartyContainSpecies`
6. `goto_if_eq VAR_RESULT, FALSE, NoHeracrossInParty`
7. `special GetHeracrossSizeRecordInfo`
8. Texte · `MayIMeasureHeracross`<br>Eeeeek!<br>That's a HERACROSS!<br><br>Please, please, may I measure how<br>big it is?
9. `special ChoosePartyMon`
10. `copyvar VAR_RESULT, VAR_0x8004`
11. `goto_if_ge VAR_RESULT, PARTY_SIZE, DontShowMon`
12. `special CompareHeracrossSize`
13. `goto_if_eq VAR_RESULT, 1, ShownNonHeracross`
14. `goto_if_eq VAR_RESULT, 2, ShownSmallHeracross`
15. `goto_if_eq VAR_RESULT, 3, ShownBigHeracross`
16. `goto_if_eq VAR_RESULT, 4, ShownTiedHeracross`

**[NoHeracrossInParty](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_WaterPath_House1/scripts.inc#L26)**

1. Texte · `LoveItNeedItHeracross`<br>Hera, hera, HERACROSS!<br>Big and shiny, it's the bug boss!<br>↳ Love it, need it, HERACROSS!

**[DontShowMon](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_WaterPath_House1/scripts.inc#L31)**

1. Fin du bloc.

**[ShownNonHeracross](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_WaterPath_House1/scripts.inc#L35)**

1. Texte · `ThisWontDo`<br>Oh, no! This won't do!<br><br>HERACROSS looks much more macho<br>and cool, and has a lovely horn!

**[ShownSmallHeracross](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_WaterPath_House1/scripts.inc#L40)**

1. `goto_if_unset FLAG_GOT_NEST_BALL_FROM_WATER_PATH_HOUSE_1, ShownBigHeracross`
2. Texte · `ItsXInchesYInchesWasBiggest`<br>Oh, it's just {STR_VAR_2} inches.<br>The HERACROSS before was bigger.<br><br>It was {STR_VAR_3} inches, the biggest<br>HERACROSS you've brought me.

**[ShownTiedHeracross](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_WaterPath_House1/scripts.inc#L46)**

1. `goto_if_unset FLAG_GOT_NEST_BALL_FROM_WATER_PATH_HOUSE_1, ShownBigHeracross`
2. Texte · `ItsXInchesSameAsBefore`<br>Huh? This {STR_VAR_2}-inch measurement…<br>Oh, boo! It's the same as before.

**[ShownBigHeracross](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_WaterPath_House1/scripts.inc#L52)**

1. Activer · `FLAG_GOT_NEST_BALL_FROM_WATER_PATH_HOUSE_1`
2. Texte · `ItsXInchesDeserveReward`<br>Eeeek, it's {STR_VAR_2} inches!<br>I've never seen anything like this!<br>↳ You deserve a reward!
3. Don · `ITEM_NEST_BALL`
4. `goto_if_eq VAR_RESULT, FALSE, NoRoomForNestBall`
5. Texte · `WantToSeeBiggerOne`<br>I want to see a much, much bigger<br>HERACROSS than that one.<br><br>Oh, how I adore them, big<br>HERACROSS!

**[NoRoomForNestBall](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_WaterPath_House1/scripts.inc#L61)**

1. Texte · `YourBagIsFull`<br>Your BAG is full.<br>My reward won't fit.

**[SizeRecord](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_WaterPath_House1/scripts.inc#L66)**

1. `goto_if_set FLAG_GOT_NEST_BALL_FROM_WATER_PATH_HOUSE_1, SizeRecordNonEmpty`
2. Texte · `BlankChartOfSomeSort`<br>It's a blank chart of some sort.<br><br>It has spaces for writing in<br>records of some kind.

**[SizeRecordNonEmpty](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_WaterPath_House1/scripts.inc#L73)**

1. `special GetHeracrossSizeRecordInfo`
2. Texte · `BiggestHeracrossIsXInches`<br>The biggest HERACROSS that I have<br>ever seen measured so far is:<br><br>{STR_VAR_3} inches!

## SixIsland_House

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_House/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_House/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 7, 5 | `OLD_MAN_1` | `FACE_DOWN` | `OldMan` | `0` |

**[OldMan](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_House/scripts.inc#L4)**

1. Texte · `GoodPlaceForNatureAndHistory`<br>There's nothing that young people'd<br>find exciting here on this island.<br><br>But, this is a good place in terms<br>of nature and history.<br><br>Relax and enjoy your stay.

## SixIsland_PatternBush

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_PatternBush/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_PatternBush/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 48, 15 | `WOMAN_2` | `FACE_DOWN_UP_AND_RIGHT` | `Bethany` | `0` |
| 10, 5 | `WOMAN_2` | `FACE_DOWN_AND_RIGHT` | `Allison` | `0` |
| 51, 6 | `BUG_CATCHER` | `FACE_DOWN` | `Garret` | `0` |
| 12, 13 | `BUG_CATCHER` | `WANDER_AROUND (1, 2)` | `Jonah` | `0` |
| 37, 23 | `BUG_CATCHER` | `WALK_SEQUENCE_LEFT_UP_RIGHT_DOWN (2, 5)` | `Vance` | `0` |
| 32, 5 | `YOUNGSTER` | `FACE_DOWN` | `Nash` | `0` |
| 52, 20 | `YOUNGSTER` | `FACE_RIGHT` | `Cordell` | `0` |
| 8, 21 | `LASS` | `FACE_DOWN_AND_LEFT` | `Dalia` | `0` |
| 39, 6 | `LASS` | `WANDER_AROUND (1, 1)` | `Joana` | `0` |
| 3, 9 | `CAMPER` | `WANDER_UP_AND_DOWN (1, 2)` | `Riley` | `0` |
| 19, 24 | `PICNICKER` | `WALK_RIGHT_AND_LEFT (5, 1)` | `Marcy` | `0` |
| 30, 19 | `HIKER` | `FACE_UP` | `Layton` | `0` |

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_PatternBush/scripts.inc#L1)**

1. `map_script MAP_SCRIPT_ON_TRANSITION, SixIsland_PatternBush_OnTransition`

**[OnTransition](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_PatternBush/scripts.inc#L5)**

1. `setworldmapflag FLAG_WORLD_MAP_SIX_ISLAND_PATTERN_BUSH`
2. `getplayerxy VAR_TEMP_1, VAR_TEMP_2`
3. `call_if_ge VAR_TEMP_1, 50, SetEscapeRightExit`
4. `call_if_le VAR_TEMP_1, 49, SetEscapeLeftExit`

**[SetEscapeRightExit](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_PatternBush/scripts.inc#L12)**

1. `setescapewarp MAP_SIX_ISLAND_GREEN_PATH, 255, 64, 10`

**[SetEscapeLeftExit](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_PatternBush/scripts.inc#L16)**

1. `setescapewarp MAP_SIX_ISLAND_GREEN_PATH, 255, 45, 10`

**[Bethany](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_PatternBush/scripts.inc#L20)**

1. **Combat** · `TRAINER_PKMN_BREEDER_BETHANY` · Chansey 50
2. Avant combat · `BethanyIntro`<br>I'm curious, how do you raise your<br>POKéMON?
3. Défaite · `BethanyDefeat`<br>You raise your POKéMON with a<br>whole lot of love!
4. Texte · `BethanyPostBattle`<br>In the same way your mother raised<br>you full of love, you should raise<br>↳ your POKéMON.

**[Allison](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_PatternBush/scripts.inc#L25)**

1. **Combat** · `TRAINER_PKMN_BREEDER_ALLISON` · Clefairy 48, Clefairy 48, Clefable 48
2. Avant combat · `AllisonIntro`<br>I'm working to preserve the natural<br>ecology of POKéMON here.
3. Défaite · `AllisonDefeat`<br>Oh, for someone so young, you are<br>tremendous!
4. Texte · `AllisonPostBattle`<br>I'm not saying that you shouldn't<br>catch POKéMON.<br><br>I just want people to raise their<br>POKéMON responsibly.

**[Garret](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_PatternBush/scripts.inc#L30)**

1. **Combat** · `TRAINER_BUG_CATCHER_GARRET` · Heracross 49
2. Avant combat · `GarretIntro`<br>I caught a BUG POKéMON that lives<br>only around here!
3. Défaite · `GarretDefeat`<br>Heheh…<br>Isn't my POKéMON awesome?
4. Texte · `GarretPostBattle`<br>There's a girl near the BUSH who<br>measures HERACROSS for TRAINERS.

**[Jonah](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_PatternBush/scripts.inc#L35)**

1. **Combat** · `TRAINER_BUG_CATCHER_JONAH` · Yanma 45, Beedrill 45, Yanma 46, Beedrill 47
2. Avant combat · `JonahIntro`<br>You know, it just doesn't feel right<br>if I don't use BUG POKéMON.
3. Défaite · `JonahDefeat`<br>It's okay, losing is a fun part of<br>POKéMON's appeal, too.
4. Texte · `JonahPostBattle`<br>By the way, “appeal” is a weird<br>word, if you think about it.<br><br>Like, is it like an orange peel?<br>Or like a ringing bell?

**[Vance](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_PatternBush/scripts.inc#L40)**

1. **Combat** · `TRAINER_BUG_CATCHER_VANCE` · Venonat 48, Venomoth 48
2. Avant combat · `VanceIntro`<br>Yeah, yeah, yeah!<br>Look at all the BUG POKéMON!
3. Défaite · `VanceDefeat`<br>I got beat while I was still busy<br>celebrating!
4. Texte · `VancePostBattle`<br>I'm going to bring my little brother<br>here next time.

**[Nash](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_PatternBush/scripts.inc#L45)**

1. **Combat** · `TRAINER_YOUNGSTER_NASH` · Weepinbell 47, Weepinbell 47, Victreebel 49
2. Avant combat · `NashIntro`<br>Look, look! There are funny<br>patterns on the ground.
3. Défaite · `NashDefeat`<br>Super awesome!
4. Texte · `NashPostBattle`<br>The funny patterns on the ground…<br><br>They look like the patterns on my<br>grandpa's clothes.

**[Cordell](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_PatternBush/scripts.inc#L50)**

1. **Combat** · `TRAINER_YOUNGSTER_CORDELL` · Farfetchd 48, Farfetchd 48
2. Avant combat · `CordellIntro`<br>I bet you think I'm just some guy,<br>don't you, eh?
3. Défaite · `CordellDefeat`<br>I bet you think I'm weak,<br>don't you, eh?
4. Texte · `CordellPostBattle`<br>Ayup, you townies come around all<br>so dandy with a hat that flashy…<br><br>How about giving me that?

**[Dalia](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_PatternBush/scripts.inc#L55)**

1. **Combat** · `TRAINER_LASS_DALIA` · Hoppip 46, Hoppip 47, Skiploom 47, Skiploom 48
2. Avant combat · `DaliaIntro`<br>Take a deep breath.<br>Isn't the air delicious?
3. Défaite · `DaliaDefeat`<br>If you'd like, I can teach you how<br>to breathe properly.
4. Texte · `DaliaPostBattle`<br>First, exhale.<br>Blow everything out.<br><br>When you can't exhale anymore,<br>inhale the clean air!<br><br>Isn't it refreshing?

**[Joana](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_PatternBush/scripts.inc#L60)**

1. **Combat** · `TRAINER_LASS_JOANA` · Snubbull 49
2. Avant combat · `JoanaIntro`<br>I love BUG POKéMON.<br>That's why I'm here all the time.<br><br>Am I the only girl like that?
3. Défaite · `JoanaDefeat`<br>I lost, but I'm still laughing.<br>Am I the only girl like that?
4. Texte · `JoanaPostBattle`<br>I'm going to keep on collecting<br>BUG POKéMON.<br><br>Am I the only girl like that?

**[Riley](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_PatternBush/scripts.inc#L65)**

1. **Combat** · `TRAINER_CAMPER_RILEY` · Pinsir 49, Heracross 50
2. Avant combat · `RileyIntro`<br>This is a good spot.<br>I'll pitch my tent here.
3. Défaite · `RileyDefeat`<br>Wimped out…
4. Texte · `RileyPostBattle`<br>I'm going to observe the night sky<br>here.

**[Marcy](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_PatternBush/scripts.inc#L70)**

1. **Combat** · `TRAINER_PICNICKER_MARCY` · Paras 48, Paras 48, Parasect 49
2. Avant combat · `MarcyIntro`<br>Oh, yuck!<br>I think a bug stung me!
3. Défaite · `MarcyDefeat`<br>It wasn't a bug.<br>I cut my shin on some grass.
4. Texte · `MarcyPostBattle`<br>A little cut like that…<br>A little spit's enough to cure it!

**[Layton](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_PatternBush/scripts.inc#L75)**

1. **Combat** · `TRAINER_RUIN_MANIAC_LAYTON` · Sandslash 48, Onix 48, Sandslash 48
2. Avant combat · `LaytonIntro`<br>Have you noticed something odd<br>about these parts?
3. Défaite · `LaytonDefeat`<br>Have you taken a good look around<br>your feet?
4. Texte · `LaytonPostBattle`<br>There are places here in PATTERN<br>BUSH where grass won't grow.<br><br>What could be the cause of such<br>a phenomenon?

## SixIsland_AlteringCave

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_AlteringCave/map.json)

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_AlteringCave/scripts.inc#L1)**

1. `map_script MAP_SCRIPT_ON_TRANSITION, SixIsland_AlteringCave_OnTransition`

**[OnTransition](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_AlteringCave/scripts.inc#L5)**

1. `setworldmapflag FLAG_WORLD_MAP_SIX_ISLAND_ALTERING_CAVE`

## SixIsland

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 10, 15 | `BOY` | `FACE_LEFT` | `Boy` | `0` |
| 15, 13 | `HIKER` | `FACE_DOWN_AND_RIGHT` | `Hiker` | `0` |
| 9, 17 | `sign` | `—` | `IslandSign` | `—` |

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland/scripts.inc#L1)**

1. `map_script MAP_SCRIPT_ON_TRANSITION, SixIsland_OnTransition`

**[OnTransition](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland/scripts.inc#L5)**

1. `setworldmapflag FLAG_WORLD_MAP_SIX_ISLAND`

**[Hiker](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland/scripts.inc#L9)**

1. Texte · `ThatWayToWaterPathRuinValley`<br>Keep going this way and you'll get<br>to the WATER PATH.<br><br>Stay on that and you'll get to<br>the RUIN VALLEY.

**[Boy](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland/scripts.inc#L13)**

1. Texte · `SkyAtNightIsFantastic`<br>When you're this far away from the<br>city, the sky at night is fantastic.

**[IslandSign](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland/scripts.inc#L17)**

1. Texte · `IslandSign`<br>SIX ISLAND<br>Fortune Island of Aged Wisdom

## SixIsland_Mart

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_Mart/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_Mart/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 2, 3 | `CLERK` | `FACE_RIGHT` | `Clerk` | `0` |
| 8, 3 | `OLD_WOMAN` | `WANDER_AROUND (1, 1)` | `OldWoman` | `0` |
| 7, 7 | `PICNICKER` | `WANDER_AROUND (1, 1)` | `Picnicker` | `0` |

**[Clerk](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_Mart/scripts.inc#L4)**

1. `goto_if_questlog EventScript_ReleaseEnd`
2. Se tourner vers le joueur
3. Texte · `MayIHelpYou`<br>Hi, there!<br>May I help you?
4. `pokemart SixIsland_Mart_Items`
5. `msgbox Text_PleaseComeAgain`

**[Items](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_Mart/scripts.inc#L16)**

1. Fin du bloc.

**[Picnicker](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SixIsland_Mart/scripts.inc#L29)**

1. Texte · `ShouldBuyMailAndWriteLetter`<br>I should buy some MAIL and write<br>him a letter…

**Textes locaux sans appel direct dans les blocs ci-dessus**

- `AgathaOldestEverEliteFourMember`<br>Play with POKéMON lots and live<br>a long life!<br><br>Take AGATHA, for example.<br><br>She set a record for being the<br>oldest-ever ELITE FOUR member.<br><br>She spurs me to do bigger things.

## SevenIsland_House_Room1

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_House_Room1/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_House_Room1/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 4, 4 | `SEVEN_ISLAND_HOUSE_OLD_WOMAN` | `FACE_RIGHT` | `OldWoman` | `0` |
| 4, 1 | `sign` | `—` | `Box` | `—` |

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_House_Room1/scripts.inc#L3)**

1. `map_script MAP_SCRIPT_ON_TRANSITION, SevenIsland_House_Room1_OnTransition`
2. `map_script MAP_SCRIPT_ON_FRAME_TABLE, SevenIsland_House_Room1_OnFrame`

**[OnTransition](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_House_Room1/scripts.inc#L8)**

1. `special ValidateEReaderTrainer`
2. `call_if_eq VAR_RESULT, 0, SetTrainerVisitingLayout`
3. `call_if_ne VAR_MAP_SCENE_SEVEN_ISLAND_HOUSE_ROOM1, 0, MoveOldWomanToDoor`

**[SetTrainerVisitingLayout](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_House_Room1/scripts.inc#L14)**

1. État · `TRAINER_VISITING, TRUE`
2. Placer · `SEVEN_ISLAND_HOUSE_OLD_WOMAN, 4, 2`
3. Posture · `SEVEN_ISLAND_HOUSE_OLD_WOMAN, MOVEMENT_TYPE_FACE_DOWN`
4. `setmaplayoutindex LAYOUT_SEVEN_ISLAND_HOUSE_ROOM1_DOOR_OPEN`

**[MoveOldWomanToDoor](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_House_Room1/scripts.inc#L21)**

1. Placer · `SEVEN_ISLAND_HOUSE_OLD_WOMAN, 3, 2`
2. Posture · `SEVEN_ISLAND_HOUSE_OLD_WOMAN, MOVEMENT_TYPE_FACE_RIGHT`

**[OnFrame](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_House_Room1/scripts.inc#L26)**

1. `map_script_2 VAR_MAP_SCENE_SEVEN_ISLAND_HOUSE_ROOM1, 1, OldWomanCommentOnBattle`
2. `map_script_2 VAR_MAP_SCENE_SEVEN_ISLAND_HOUSE_ROOM1, 2, OldWomanCommentOnBattle`
3. `map_script_2 VAR_MAP_SCENE_SEVEN_ISLAND_HOUSE_ROOM1, 3, OldWomanCommentOnBattle`

**[OldWomanCommentOnBattle](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_House_Room1/scripts.inc#L32)**

1. **PLAYER** · ↓
2. Attendre la fin des mouvements
3. **SEVEN_ISLAND_HOUSE_OLD_WOMAN** · → · pivot ↓
4. Attendre la fin des mouvements
5. `copyobjectxytoperm SEVEN_ISLAND_HOUSE_OLD_WOMAN`
6. **PLAYER** · pivot ↑
7. Attendre la fin des mouvements
8. `call_if_eq VAR_MAP_SCENE_SEVEN_ISLAND_HOUSE_ROOM1, 1, BattleWonComment`
9. `call_if_eq VAR_MAP_SCENE_SEVEN_ISLAND_HOUSE_ROOM1, 2, BattleLostComment`
10. `call_if_eq VAR_MAP_SCENE_SEVEN_ISLAND_HOUSE_ROOM1, 3, BattleTiedComment`
11. `special LoadPlayerParty`
12. État · `VAR_MAP_SCENE_SEVEN_ISLAND_HOUSE_ROOM1, 0`

**[BattleWonComment](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_House_Room1/scripts.inc#L50)**

1. Texte · `AstoundingBattle`<br>Bravo!<br><br>Bravo, indeed!<br>What an astounding battle!<br><br>It was so astounding, why, it keeps<br>filling my eyes with tears!<br><br>The thrust and parry of expertly<br>used techniques!<br><br>The clash of power upon power!<br><br>Yes!<br>It was sheer magnificence!

**[BattleLostComment](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_House_Room1/scripts.inc#L54)**

1. Texte · `FeelYourDisappointment`<br>Too bad!<br>I feel your disappointment.<br><br>However, that disappointment is<br>what will make you better.<br><br>Use it, learn from it, and make it<br>motivate you to seek greatness.<br><br>Forget not this disappointment<br>and redouble your training!

**[BattleTiedComment](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_House_Room1/scripts.inc#L58)**

1. Texte · `DrawWasIt`<br>A draw, was it?<br><br>However, let me say that it was<br>a worthy spectacle.<br><br>I'd say it was a wonderful battle<br>with a real sense of depth!

**[OldWoman](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_House_Room1/scripts.inc#L71)**

1. Se tourner vers le joueur
2. `special ValidateEReaderTrainer`
3. `call_if_eq VAR_RESULT, 1, InvalidVisitingTrainer`
4. `goto_if_eq TRAINER_VISITING, TRUE, TrainerVisiting`
5. Texte · `OnlyEnjoymentWatchingBattles`<br>I may not look like much now,<br>but when I was younger…<br><br>I flew everywhere, challenging<br>TRAINERS wherever I found them.<br><br>Now, my only source of enjoyment<br>is reminiscing about the past while<br>↳ watching battles.

**[InvalidVisitingTrainer](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_House_Room1/scripts.inc#L81)**

1. Texte · `OnlyEnjoymentWatchingBattles`<br>I may not look like much now,<br>but when I was younger…<br><br>I flew everywhere, challenging<br>TRAINERS wherever I found them.<br><br>Now, my only source of enjoyment<br>is reminiscing about the past while<br>↳ watching battles.

**[TrainerVisiting](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_House_Room1/scripts.inc#L86)**

1. `special SavePlayerParty`
2. `special BufferEReaderTrainerName`
3. `msgbox ChallengeVisitingTrainer, MSGBOX_YESNO`
4. Texte · `ChallengeVisitingTrainer`<br>Ah!<br>Welcome, my friend!<br><br>Let me tell you something. There's<br>a hidden room in the basement.<br><br>A TRAINER named {STR_VAR_1} is<br>waiting there now.<br><br>Tell me, you did come to challenge<br>{STR_VAR_1}, am I right?
5. `goto_if_eq VAR_RESULT, NO, DeclineBattle`
6. Appeler · `ChooseParty`
7. `goto_if_eq VAR_RESULT, 0, DeclineBattle`
8. `msgbox SaveProgressBeforeBattle, MSGBOX_YESNO`
9. Texte · `SaveProgressBeforeBattle`<br>Fine! Before your battle, would<br>you like to save your game?
10. `goto_if_eq VAR_RESULT, NO, DeclineBattle`
11. `special LoadPlayerParty`
12. Appeler · `EventScript_AskSaveGame`
13. `goto_if_eq VAR_RESULT, 0, DeclineBattle`
14. `special SavePlayerParty`
15. `special ReducePlayerPartyToThree`
16. Texte · `DontHoldAnythingBack`<br>All right.<br>Don't hold anything back!
17. Fermer la boîte
18. `call_if_eq VAR_FACING, DIR_NORTH, EnterBattleRoomNorth`
19. `call_if_eq VAR_FACING, DIR_EAST, EnterBattleRoomEast`
20. `call_if_eq VAR_FACING, DIR_WEST, EnterBattleRoomWest`
21. Transfert · `MAP_SEVEN_ISLAND_HOUSE_ROOM2, 3, 1`

**[DeclineBattle](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_House_Room1/scripts.inc#L110)**

1. `special LoadPlayerParty`
2. Texte · `OhYouWontBattle`<br>Oh…<br>You won't battle…<br><br>I see, I see.<br>… …<br><br>Well, perhaps if you change your<br>mind, do come back.

**[ChooseParty](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_House_Room1/scripts.inc#L116)**

1. Texte · `LimitThreeMonsPerSide`<br>Ah!<br>You will battle for me?<br><br>It was worth my time moving the<br>box aside, then.<br><br>… …<br>But there is one slight problem.<br><br>This hidden room is not built very<br>sturdy.<br><br>Can I get you to limit it to<br>battles of three POKéMON per side?
2. `fadescreen FADE_TO_BLACK`
3. `special ChooseHalfPartyForBattle`

**[EnterBattleRoomNorth](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_House_Room1/scripts.inc#L123)**

1. **VAR_LAST_TALKED** · ← · pivot →
2. **PLAYER** · pause 16 · ↑ ×2
3. Attendre la fin des mouvements

**[EnterBattleRoomEast](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_House_Room1/scripts.inc#L129)**

1. **VAR_LAST_TALKED** · → · pivot ←
2. **PLAYER** · pause 16 · → · ↑
3. Attendre la fin des mouvements

**[EnterBattleRoomWest](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_House_Room1/scripts.inc#L135)**

1. **VAR_LAST_TALKED** · ← · pivot →
2. **PLAYER** · pause 16 · ← · ↑
3. Attendre la fin des mouvements

**[Box](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_House_Room1/scripts.inc#L169)**

1. Texte · `SlightBreezeAroundBox`<br>There is a slight breeze blowing<br>around the box.

**Textes locaux sans appel direct dans les blocs ci-dessus**

- `StrVar1_1`<br>{STR_VAR_1}
- `SevenIsland_House_Room2_Text_MatchEndedUpDraw`<br>The match ended up a draw.
- `StrVar1_2`<br>{STR_VAR_1}
- `StrVar1_3`<br>{STR_VAR_1}

## SevenIsland_TanobyRuins

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_TanobyRuins/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_TanobyRuins/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 35, 7 | `HIKER` | `WANDER_AROUND (1, 1)` | `Brandon` | `0` |
| 121, 11 | `HIKER` | `LOOK_AROUND` | `Benjamin` | `0` |
| 85, 8 | `LASS` | `FACE_RIGHT` | `Edna` | `0` |
| 85, 5 | `GENTLEMAN` | `WANDER_AROUND (1, 1)` | `Clifford` | `0` |

**[Brandon](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2761)**

1. **Combat** · `TRAINER_RUIN_MANIAC_BRANDON` · Onix 50
2. Avant combat · `BrandonIntro`<br>Do you know anything about this<br>stone chamber?
3. Défaite · `BrandonDefeat`<br>That was uncalled for.<br>You didn't have to be so rough.
4. `specialvar VAR_RESULT, ShouldTryRematchBattle`
5. `goto_if_eq VAR_RESULT, TRUE, BrandonRematch`
6. Texte · `BrandonPostBattle`<br>The TANOBY RUINS date back at<br>least 1,500 years.<br><br>But it's a baffling mystery as to<br>why it was built in the first place.

**[BrandonRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2768)**

1. **Combat** · `TRAINER_RUIN_MANIAC_BRANDON` · Onix 50
2. Avant combat · `BrandonRematchIntro`<br>Have you discovered anything about<br>this stone chamber?
3. Défaite · `BrandonDefeat`<br>That was uncalled for.<br>You didn't have to be so rough.
4. Texte · `BrandonPostBattle`<br>The TANOBY RUINS date back at<br>least 1,500 years.<br><br>But it's a baffling mystery as to<br>why it was built in the first place.

**[Benjamin](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2773)**

1. **Combat** · `TRAINER_RUIN_MANIAC_BENJAMIN` · Geodude 48, Graveler 48, Graveler 48
2. Avant combat · `BenjaminIntro`<br>A mystic POKéMON is said to sleep<br>inside here.
3. Défaite · `BenjaminDefeat`<br>I'm not much good in battle.
4. `specialvar VAR_RESULT, ShouldTryRematchBattle`
5. `goto_if_eq VAR_RESULT, TRUE, BenjaminRematch`
6. Texte · `BenjaminPostBattle`<br>I hear there are other ruins like<br>the one here.<br><br>Might they be the resting places<br>of other mystic POKéMON?

**[BenjaminRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2780)**

1. **Combat** · `TRAINER_RUIN_MANIAC_BENJAMIN` · Geodude 48, Graveler 48, Graveler 48
2. Avant combat · `BenjaminRematchIntro`<br>A mystic POKéMON is said to sleep<br>inside here.
3. Défaite · `BenjaminDefeat`<br>I'm not much good in battle.
4. Texte · `BenjaminPostBattle`<br>I hear there are other ruins like<br>the one here.<br><br>Might they be the resting places<br>of other mystic POKéMON?

**[Edna](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2785)**

1. **Combat** · `TRAINER_PAINTER_EDNA` · Smeargle 50
2. Avant combat · `EdnaIntro`<br>CLIFFORD is teaching me how to<br>paint.
3. Défaite · `EdnaDefeat`<br>We might get in trouble for being<br>noisy here.
4. `specialvar VAR_RESULT, ShouldTryRematchBattle`
5. `goto_if_eq VAR_RESULT, TRUE, EdnaRematch`
6. Texte · `EdnaPostBattle`<br>I said that I wanted to paint an<br>old building.<br><br>So CLIFFORD brought me here.

**[EdnaRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2792)**

1. **Combat** · `TRAINER_PAINTER_EDNA` · Smeargle 50
2. Avant combat · `EdnaRematchIntro`<br>My teacher is showing me how to<br>paint some more.
3. Défaite · `EdnaDefeat`<br>We might get in trouble for being<br>noisy here.
4. Texte · `EdnaPostBattle`<br>I said that I wanted to paint an<br>old building.<br><br>So CLIFFORD brought me here.

**[Clifford](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2797)**

1. **Combat** · `TRAINER_GENTLEMAN_CLIFFORD` · Marowak 49, Golduck 49
2. Avant combat · `CliffordIntro`<br>Today, in addition to our lesson,<br>we came to see the chamber.
3. Défaite · `CliffordDefeat`<br>My, how extraordinary.
4. `specialvar VAR_RESULT, ShouldTryRematchBattle`
5. `goto_if_eq VAR_RESULT, TRUE, CliffordRematch`
6. Texte · `CliffordPostBattle`<br>Ah, so you are studying POKéMON<br>on your own…<br><br>Yes, you certainly are quite the<br>extraordinary person, indeed.

**[CliffordRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2804)**

1. **Combat** · `TRAINER_GENTLEMAN_CLIFFORD` · Marowak 49, Golduck 49
2. Avant combat · `CliffordRematchIntro`<br>Today, in addition to our lesson,<br>we came to see the chamber again.
3. Défaite · `CliffordDefeat`<br>My, how extraordinary.
4. Texte · `CliffordPostBattle`<br>Ah, so you are studying POKéMON<br>on your own…<br><br>Yes, you certainly are quite the<br>extraordinary person, indeed.

## SevenIsland_PokemonCenter_2F

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_PokemonCenter_2F/map.json)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 6, 2 | `CABLE_CLUB_RECEPTIONIST` | `FACE_DOWN` | `Common_EventScript_UnionRoomAttendant` | `0` |
| 2, 2 | `CABLE_CLUB_RECEPTIONIST` | `FACE_DOWN` | `Common_EventScript_WirelessClubAttendant` | `0` |
| 10, 2 | `CABLE_CLUB_RECEPTIONIST` | `FACE_DOWN` | `Common_EventScript_DirectCornerAttendant` | `0` |
| 1, 2 | `MG_DELIVERYMAN` | `FACE_DOWN` | `CableClub_EventScript_MysteryGiftMan` | `FLAG_HIDE_MG_DELIVERYMEN` |

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_PokemonCenter_2F/scripts.inc#L1)**

1. `map_script MAP_SCRIPT_ON_FRAME_TABLE, CableClub_OnFrame`
2. `map_script MAP_SCRIPT_ON_WARP_INTO_MAP_TABLE, CableClub_OnWarp`
3. `map_script MAP_SCRIPT_ON_LOAD, CableClub_OnLoad`
4. `map_script MAP_SCRIPT_ON_TRANSITION, CableClub_OnTransition`

**[Colosseum](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_PokemonCenter_2F/scripts.inc#L9)**

1. Appeler · `CableClub_EventScript_Colosseum`

**[TradeCenter](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_PokemonCenter_2F/scripts.inc#L13)**

1. Appeler · `CableClub_EventScript_TradeCenter`

**[RecordCorner](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_PokemonCenter_2F/scripts.inc#L17)**

1. Appeler · `CableClub_EventScript_RecordCorner`

## SevenIsland_SevaultCanyon

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_SevaultCanyon/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_SevaultCanyon/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 13, 43 | `CRUSH_GIRL` | `FACE_UP` | `Cyndy` | `0` |
| 13, 36 | `MAN` | `FACE_DOWN_AND_RIGHT` | `Evan` | `0` |
| 3, 35 | `CAMPER` | `FACE_UP_LEFT_AND_RIGHT` | `Jackson` | `0` |
| 3, 36 | `PICNICKER` | `FACE_DOWN_LEFT_AND_RIGHT` | `Katelyn` | `0` |
| 7, 56 | `COOLTRAINER_M` | `WANDER_AROUND (1, 1)` | `Leroy` | `0` |
| 11, 63 | `COOLTRAINER_F` | `WANDER_AROUND (1, 1)` | `Michelle` | `0` |
| 14, 13 | `COOLTRAINER_M` | `FACE_RIGHT` | `Lex` | `0` |
| 14, 14 | `COOLTRAINER_F` | `FACE_RIGHT` | `Nya` | `0` |
| 3, 41 | `ROCK_SMASH_ROCK` | `LOOK_AROUND` | `RockSmash` | `FLAG_TEMP_12` |
| 13, 47 | `PUSHABLE_BOULDER` | `LOOK_AROUND` | `StrengthBoulder` | `0` |
| 7, 44 | `ROCK_SMASH_ROCK` | `LOOK_AROUND` | `RockSmash` | `FLAG_TEMP_13` |
| 12, 47 | `ROCK_SMASH_ROCK` | `LOOK_AROUND` | `RockSmash` | `FLAG_TEMP_15` |
| 15, 46 | `ROCK_SMASH_ROCK` | `LOOK_AROUND` | `RockSmash` | `FLAG_TEMP_16` |
| 16, 47 | `ROCK_SMASH_ROCK` | `LOOK_AROUND` | `RockSmash` | `FLAG_TEMP_17` |
| 17, 47 | `PUSHABLE_BOULDER` | `LOOK_AROUND` | `StrengthBoulder` | `0` |
| 11, 31 | `ROCK_SMASH_ROCK` | `LOOK_AROUND` | `RockSmash` | `FLAG_TEMP_1B` |
| 18, 45 | `ITEM_BALL` | `FACE_DOWN` | `ItemKingsRock` | `FLAG_HIDE_SEVEN_ISLAND_SEVAULT_CANYON_KINGS_ROCK` |
| 7, 38 | `ITEM_BALL` | `FACE_DOWN` | `ItemMaxElixir` | `FLAG_HIDE_SEVEN_ISLAND_SEVAULT_CANYON_MAX_ELIXIR` |
| 17, 23 | `ITEM_BALL` | `FACE_DOWN` | `ItemNugget` | `FLAG_HIDE_SEVEN_ISLAND_SEVAULT_CANYON_NUGGET` |
| 8, 26 | `BLACK_BELT` | `FACE_UP` | `BlackBelt` | `0` |
| 16, 71 | `sign` | `—` | `RouteSign` | `—` |

**[RouteSign](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_SevaultCanyon/scripts.inc#L4)**

1. Texte · `RouteSign`<br>SEVAULT CANYON<br>TANOBY RUINS AHEAD

**[Cyndy](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2665)**

1. **Combat** · `TRAINER_CRUSH_GIRL_CYNDY` · Primeape 48, Hitmontop 48, Machoke 48
2. Avant combat · `CyndyIntro`<br>My conditioning's in top form!
3. Défaite · `CyndyDefeat`<br>Huh?<br>Something's not right…
4. `specialvar VAR_RESULT, ShouldTryRematchBattle`
5. `goto_if_eq VAR_RESULT, TRUE, CyndyRematch`
6. Texte · `CyndyPostBattle`<br>The way I am now, I may have to<br>hold off on TRAINER TOWER…

**[CyndyRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2672)**

1. **Combat** · `TRAINER_CRUSH_GIRL_CYNDY` · Primeape 48, Hitmontop 48, Machoke 48
2. Avant combat · `CyndyRematchIntro`<br>Let's have another battle.<br>My conditioning's in top form!
3. Défaite · `CyndyDefeat`<br>Huh?<br>Something's not right…
4. Texte · `CyndyPostBattle`<br>The way I am now, I may have to<br>hold off on TRAINER TOWER…

**[Evan](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2677)**

1. **Combat** · `TRAINER_TAMER_EVAN` · Sandslash 48, Lickitung 48, Ursaring 49
2. Avant combat · `EvanIntro`<br>It doesn't matter if you happen to<br>have the strongest POKéMON…<br><br>It doesn't mean a thing if you don't<br>know how to use them properly!
3. Défaite · `EvanDefeat`<br>You're a master at this.
4. `specialvar VAR_RESULT, ShouldTryRematchBattle`
5. `goto_if_eq VAR_RESULT, TRUE, EvanRematch`
6. Texte · `EvanPostBattle`<br>You see them every so often,<br>TRAINERS with awesome POKéMON<br>↳ who have no idea what to do.<br><br>Before training POKéMON, TRAINERS<br>themselves need to grow up.

**[EvanRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2684)**

1. **Combat** · `TRAINER_TAMER_EVAN` · Sandslash 48, Lickitung 48, Ursaring 49
2. Avant combat · `EvanRematchIntro`<br>It doesn't matter if you happen to<br>have the strongest POKéMON…<br><br>It doesn't mean a thing if you don't<br>know how to use them properly!
3. Défaite · `EvanDefeat`<br>You're a master at this.
4. Texte · `EvanPostBattle`<br>You see them every so often,<br>TRAINERS with awesome POKéMON<br>↳ who have no idea what to do.<br><br>Before training POKéMON, TRAINERS<br>themselves need to grow up.

**[Jackson](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2689)**

1. **Combat** · `TRAINER_PKMN_RANGER_JACKSON` · Tangela 49, Exeggcute 49, Exeggutor 49
2. Avant combat · `JacksonIntro`<br>I work to protect the environment.<br>In turn, nature protects me!
3. Défaite · `JacksonDefeat`<br>Whoa! You're tough!<br>How about protecting me?
4. `specialvar VAR_RESULT, ShouldTryRematchBattle`
5. `goto_if_eq VAR_RESULT, TRUE, JacksonRematch`
6. Texte · `JacksonPostBattle`<br>From far out among the stars, our<br>planet is just a drop of water.<br><br>But we want to protect that drop<br>of water for everyone.

**[JacksonRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2696)**

1. **Combat** · `TRAINER_PKMN_RANGER_JACKSON` · Tangela 49, Exeggcute 49, Exeggutor 49
2. Avant combat · `JacksonRematchIntro`<br>I work to protect the environment.<br>In turn, nature protects me!
3. Défaite · `JacksonDefeat`<br>Whoa! You're tough!<br>How about protecting me?
4. Texte · `JacksonPostBattle`<br>From far out among the stars, our<br>planet is just a drop of water.<br><br>But we want to protect that drop<br>of water for everyone.

**[Katelyn](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2701)**

1. **Combat** · `TRAINER_PKMN_RANGER_KATELYN` · Chansey 52
2. Avant combat · `KatelynIntro`<br>Those shoes you have are pretty<br>snazzy.
3. Défaite · `KatelynDefeat`<br>You're hot stuff in spite of your<br>cute looks.
4. `specialvar VAR_RESULT, ShouldTryRematchBattle`
5. `goto_if_eq VAR_RESULT, TRUE, KatelynRematch`
6. Texte · `KatelynPostBattle`<br>Your mom bought those snazzy<br>RUNNING SHOES for you?<br><br>She must adore you.

**[KatelynRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2708)**

1. **Combat** · `TRAINER_PKMN_RANGER_KATELYN` · Chansey 52
2. Avant combat · `KatelynRematchIntro`<br>Every time we meet, you have those<br>snazzy shoes on.
3. Défaite · `KatelynDefeat`<br>You're hot stuff in spite of your<br>cute looks.
4. Texte · `KatelynPostBattle`<br>Your mom bought those snazzy<br>RUNNING SHOES for you?<br><br>She must adore you.

**[Leroy](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2713)**

1. **Combat** · `TRAINER_COOLTRAINER_LEROY` · Rhydon 47, Slowbro 48, Kangaskhan 47, Machoke 48, Ursaring 50
2. Avant combat · `LeroyIntro`<br>You look strong.<br>Let me battle you, please!
3. Défaite · `LeroyDefeat`<br>I knew it!<br>You're as tough as I thought!
4. `specialvar VAR_RESULT, ShouldTryRematchBattle`
5. `goto_if_eq VAR_RESULT, TRUE, LeroyRematch`
6. Texte · `LeroyPostBattle`<br>The way you battle has given me<br>a lot of useful data.<br><br>Thanks so much!

**[LeroyRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2720)**

1. **Combat** · `TRAINER_COOLTRAINER_LEROY` · Rhydon 47, Slowbro 48, Kangaskhan 47, Machoke 48, Ursaring 50
2. Avant combat · `LeroyRematchIntro`<br>You must have gotten tougher.<br>Let me battle you, please!
3. Défaite · `LeroyDefeat`<br>I knew it!<br>You're as tough as I thought!
4. Texte · `LeroyPostBattle`<br>The way you battle has given me<br>a lot of useful data.<br><br>Thanks so much!

**[Michelle](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2725)**

1. **Combat** · `TRAINER_COOLTRAINER_MICHELLE` · Persian 47, Dewgong 47, Ninetales 48, Rapidash 48, Girafarig 50
2. Avant combat · `MichelleIntro`<br>I was given the best possible<br>education to become this strong.<br><br>I don't want to lose to anyone!
3. Défaite · `MichelleDefeat`<br>Thank you. I feel like I've been<br>set free by losing to you.
4. `specialvar VAR_RESULT, ShouldTryRematchBattle`
5. `goto_if_eq VAR_RESULT, TRUE, MichelleRematch`
6. Texte · `MichellePostBattle`<br>For some reason, I get furious<br>over the slightest thing.<br><br>I'll calm myself by breathing<br>deeply.

**[MichelleRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2732)**

1. **Combat** · `TRAINER_COOLTRAINER_MICHELLE` · Persian 47, Dewgong 47, Ninetales 48, Rapidash 48, Girafarig 50
2. Avant combat · `MichelleRematchIntro`<br>I was given the best possible<br>education to become this strong.<br><br>I won't lose this time.<br>Absolutely not!
3. Défaite · `MichelleDefeat`<br>Thank you. I feel like I've been<br>set free by losing to you.
4. Texte · `MichellePostBattle`<br>For some reason, I get furious<br>over the slightest thing.<br><br>I'll calm myself by breathing<br>deeply.

**[Lex](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2737)**

1. **Combat** · `TRAINER_COOL_COUPLE_LEX_NYA` · Miltank 52, Tauros 52
2. Avant combat · `LexIntro`<br>LEX: My darling NYA, together<br>we could win!
3. Défaite · `LexDefeat`<br>LEX: I seem to have been too<br>careless…
4. Défaite · `LexNotEnoughMons`<br>LEX: May I ask you to battle the<br>both of us at the same time?
5. `specialvar VAR_RESULT, ShouldTryRematchBattle`
6. `goto_if_eq VAR_RESULT, TRUE, LexRematch`
7. Texte · `LexPostBattle`<br>LEX: I think it was a good<br>experience for NYA.<br><br>You have my gratitude.

**[LexRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2744)**

1. **Combat** · `TRAINER_COOL_COUPLE_LEX_NYA` · Miltank 52, Tauros 52
2. Avant combat · `LexRematchIntro`<br>LEX: My darling NYA, together<br>we will win for certain!
3. Défaite · `LexDefeat`<br>LEX: I seem to have been too<br>careless…
4. Défaite · `LexNotEnoughMons`<br>LEX: May I ask you to battle the<br>both of us at the same time?
5. Texte · `LexPostBattle`<br>LEX: I think it was a good<br>experience for NYA.<br><br>You have my gratitude.

**[Nya](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2749)**

1. **Combat** · `TRAINER_COOL_COUPLE_LEX_NYA` · Miltank 52, Tauros 52
2. Avant combat · `NyaIntro`<br>NYA: I'll do my best so I won't<br>drag down my mentor, LEX!
3. Défaite · `NyaDefeat`<br>NYA: Oh, no…<br>I'm so sorry, I…
4. Défaite · `NyaNotEnoughMons`<br>NYA: I'm sorry, but may we battle<br>in two-on-two style?
5. `specialvar VAR_RESULT, ShouldTryRematchBattle`
6. `goto_if_eq VAR_RESULT, TRUE, NyaRematch`
7. Texte · `NyaPostBattle`<br>NYA: I think I'm going to need<br>much more seasoning and tutoring<br>↳ under LEX…<br><br>…So, LEX, please, may I stay with<br>you like this?

**[NyaRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2756)**

1. **Combat** · `TRAINER_COOL_COUPLE_LEX_NYA` · Miltank 52, Tauros 52
2. Avant combat · `NyaRematchIntro`<br>NYA: I won't drag down my mentor<br>LEX! We're going to win!
3. Défaite · `NyaDefeat`<br>NYA: Oh, no…<br>I'm so sorry, I…
4. Défaite · `NyaNotEnoughMons`<br>NYA: I'm sorry, but may we battle<br>in two-on-two style?
5. Texte · `NyaPostBattle`<br>NYA: I think I'm going to need<br>much more seasoning and tutoring<br>↳ under LEX…<br><br>…So, LEX, please, may I stay with<br>you like this?

**[ItemKingsRock](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/item_ball_scripts.inc#L577)**

1. `finditem ITEM_KINGS_ROCK`

**[ItemMaxElixir](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/item_ball_scripts.inc#L581)**

1. `finditem ITEM_MAX_ELIXIR`

**[ItemNugget](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/item_ball_scripts.inc#L585)**

1. `finditem ITEM_NUGGET`

**Textes locaux sans appel direct dans les blocs ci-dessus**

- `BrunoTrainedWithBrawly`<br>Training by oneself is certainly<br>not a bad thing.<br><br>But it's also not bad to aim for<br>the top with a partner.<br><br>Even BRUNO…<br>He trained with a fellow by the<br>↳ name of BRAWLY before.

## SevenIsland_PokemonCenter_1F

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_PokemonCenter_1F/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_PokemonCenter_1F/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 7, 2 | `SEVEN_ISLAND_NURSE` | `FACE_DOWN` | `Nurse` | `0` |
| 11, 5 | `OLD_MAN_1` | `FACE_DOWN` | `OldMan` | `0` |
| 14, 6 | `SAILOR` | `FACE_LEFT` | `Sailor` | `0` |
| 4, 4 | `BEAUTY` | `FACE_RIGHT` | `Beauty` | `0` |
| 3, 1 | `0` | `INVISIBLE` | `PokemonJournal` | `FLAG_HIDE_POSTGAME_GOSSIPERS` |
| 2, 1 | `0` | `INVISIBLE` | `PokemonJournal` | `FLAG_HIDE_POSTGAME_GOSSIPERS` |

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_PokemonCenter_1F/scripts.inc#L1)**

1. `map_script MAP_SCRIPT_ON_TRANSITION, SevenIsland_PokemonCenter_1F_OnTransition`
2. `map_script MAP_SCRIPT_ON_RESUME, CableClub_OnResume`

**[OnTransition](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_PokemonCenter_1F/scripts.inc#L6)**

1. `setrespawn HEAL_LOCATION_SEVEN_ISLAND`

**[Nurse](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_PokemonCenter_1F/scripts.inc#L10)**

1. Se tourner vers le joueur
2. Appeler · `EventScript_PkmnCenterNurse`

**[OldMan](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_PokemonCenter_1F/scripts.inc#L17)**

1. Texte · `EventsDependingOnConnections`<br>On this island, different events<br>occur depending on connections.<br><br>What are those connections?<br><br>They are for you to discover on<br>your own.

**[Sailor](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_PokemonCenter_1F/scripts.inc#L21)**

1. Texte · `DidYouRideSeagallopHere`<br>Did you ride a SEAGALLOP ferry<br>to get here?<br><br>There are at least ten of those<br>high-speed ships.<br><br>I don't know where they all go,<br>though.

**[Beauty](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_PokemonCenter_1F/scripts.inc#L25)**

1. Texte · `CheckOutTrainerTower`<br>If you're confident, you should<br>check out TRAINER TOWER.

## SevenIsland

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 7, 18 | `SWORDS_DANCE_TUTOR` | `FACE_LEFT` | `SwordsDanceTutor` | `0` |
| 9, 7 | `OLD_WOMAN` | `FACE_DOWN_AND_UP` | `OldWoman` | `0` |
| 15, 5 | `SCIENTIST` | `WANDER_AROUND (1, 1)` | `Scientist` | `0` |
| 17, 9 | `sign` | `—` | `IslandSign` | `—` |

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland/scripts.inc#L1)**

1. `map_script MAP_SCRIPT_ON_TRANSITION, SevenIsland_OnTransition`

**[OnTransition](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland/scripts.inc#L5)**

1. `setworldmapflag FLAG_WORLD_MAP_SEVEN_ISLAND`

**[IslandSign](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland/scripts.inc#L9)**

1. Texte · `IslandSign`<br>SEVEN ISLAND<br>Quest Island of Infinity

**[OldWoman](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland/scripts.inc#L13)**

1. Texte · `IslandsMadeInSevenDays`<br>These islands are called the SEVII<br>ISLANDS because there are seven.<br><br>…Or at least that's what the young<br>people believe.<br><br>The truth is, these islands are so<br>named because they are said to<br>↳ have been made in seven days.

**[Scientist](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland/scripts.inc#L17)**

1. Texte · `IslandVirtuallyUntouched`<br>This island has been left virtually<br>untouched in its natural state.<br><br>It could be a little difficult to<br>hike around because of that.

**[SwordsDanceTutor](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/move_tutors.inc#L235)**

1. Se tourner vers le joueur
2. `goto_if_set FLAG_TUTOR_SWORDS_DANCE, EventScript_SwordsDanceTaught`
3. `msgbox Text_SwordsDanceTeach, MSGBOX_YESNO`
4. Texte · `SwordsDanceTeach`<br>Not many people come out here.<br><br>If I train here, I'm convinced that<br>I'll get stronger and stronger.<br><br>Yep, stronger and stronger…<br><br>How would you like to learn a move<br>like that? It's SWORDS DANCE.
5. `goto_if_eq VAR_RESULT, NO, EventScript_SwordsDanceDeclined`
6. Appeler · `EventScript_CanOnlyBeLearnedOnce`
7. `goto_if_eq VAR_RESULT, NO, EventScript_SwordsDanceDeclined`
8. Texte · `SwordsDanceWhichMon`<br>All right, pick which POKéMON<br>I should teach it to.
9. État · `VAR_0x8005, MOVETUTOR_SWORDS_DANCE`
10. Appeler · `EventScript_ChooseMoveTutorMon`
11. `goto_if_eq VAR_RESULT, FALSE, EventScript_SwordsDanceDeclined`
12. Activer · `FLAG_TUTOR_SWORDS_DANCE`
13. Rejoindre · `EventScript_SwordsDanceTaught`

**Textes locaux sans appel direct dans les blocs ci-dessus**

- `SwordsDanceDeclined`<br>Well, that's fine, too.
- `SwordsDanceTaught`<br>If only we could keep getting<br>stronger and stronger, eh?

## SevenIsland_TanobyRuins_MoneanChamber

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_TanobyRuins_MoneanChamber/map.json)

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_TanobyRuins_MoneanChamber/scripts.inc#L1)**

1. `map_script MAP_SCRIPT_ON_TRANSITION, SevenIsland_TanobyRuins_MoneanChamber_OnTransition`

**[OnTransition](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_TanobyRuins_MoneanChamber/scripts.inc#L5)**

1. `setworldmapflag FLAG_WORLD_MAP_SEVEN_ISLAND_TANOBY_RUINS_MONEAN_CHAMBER`
2. Appeler · `EventScript_TryDarkenRuins`

## SevenIsland_TanobyRuins_RixyChamber

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_TanobyRuins_RixyChamber/map.json)

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_TanobyRuins_RixyChamber/scripts.inc#L1)**

1. `map_script MAP_SCRIPT_ON_TRANSITION, SevenIsland_TanobyRuins_RixyChamber_OnTransition`

**[OnTransition](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_TanobyRuins_RixyChamber/scripts.inc#L5)**

1. Appeler · `EventScript_TryDarkenRuins`

## SevenIsland_TanobyRuins_WeepthChamber

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_TanobyRuins_WeepthChamber/map.json)

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_TanobyRuins_WeepthChamber/scripts.inc#L1)**

1. `map_script MAP_SCRIPT_ON_TRANSITION, SevenIsland_TanobyRuins_WeepthChamber_OnTransition`

**[OnTransition](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_TanobyRuins_WeepthChamber/scripts.inc#L5)**

1. Appeler · `EventScript_TryDarkenRuins`

## SevenIsland_TrainerTower

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_TrainerTower/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_TrainerTower/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 56, 26 | `BOY` | `FACE_UP` | `Dario` | `0` |
| 56, 29 | `WOMAN_1` | `FACE_DOWN` | `Rodette` | `0` |
| 56, 8 | `sign` | `—` | `TrainerTowerSign` | `—` |
| 50, 30 | `sign` | `—` | `TrainerTowerAheadSign` | `—` |

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_TrainerTower/scripts.inc#L1)**

1. `map_script MAP_SCRIPT_ON_TRANSITION, SevenIsland_TrainerTower_OnTransition`

**[OnTransition](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_TrainerTower/scripts.inc#L5)**

1. État · `VAR_MAP_SCENE_TRAINER_TOWER, 0`

**[TrainerTowerSign](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_TrainerTower/scripts.inc#L9)**

1. Texte · `TrainerTowerSign`<br>TRAINER TOWER ENTRANCE<br>Rise to the Challenge, TRAINERS!

**[TrainerTowerAheadSign](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_TrainerTower/scripts.inc#L13)**

1. Texte · `TrainerTowerAhead`<br>TRAINER TOWER AHEAD

**[Dario](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2569)**

1. **Combat** · `TRAINER_PSYCHIC_DARIO` · Girafarig 52
2. Avant combat · `DarioIntro`<br>I sensed your approach.
3. Défaite · `DarioDefeat`<br>Give up…
4. `specialvar VAR_RESULT, ShouldTryRematchBattle`
5. `goto_if_eq VAR_RESULT, TRUE, DarioRematch`
6. Texte · `DarioPostBattle`<br>In your future, I sense that you<br>will meet many others.<br><br>I think you will be linked to each<br>other by a strange power.

**[DarioRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2576)**

1. **Combat** · `TRAINER_PSYCHIC_DARIO` · Girafarig 52
2. Avant combat · `DarioRematchIntro`<br>I sensed your approach.
3. Défaite · `DarioDefeat`<br>Give up…
4. Texte · `DarioPostBattle`<br>In your future, I sense that you<br>will meet many others.<br><br>I think you will be linked to each<br>other by a strange power.

**[Rodette](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2581)**

1. **Combat** · `TRAINER_PSYCHIC_RODETTE` · Natu 48, Drowzee 48, Hypno 50
2. Avant combat · `RodetteIntro`<br>Somewhere on this island, peculiar<br>POKéMON are sleeping.
3. Défaite · `RodetteDefeat`<br>What an amazing TRAINER!
4. `specialvar VAR_RESULT, ShouldTryRematchBattle`
5. `goto_if_eq VAR_RESULT, TRUE, RodetteRematch`
6. Texte · `RodettePostBattle`<br>Somewhere on this island, peculiar<br>POKéMON are sleeping.<br><br>Could it be that they're waiting<br>for you?

**[RodetteRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2588)**

1. **Combat** · `TRAINER_PSYCHIC_RODETTE` · Natu 48, Drowzee 48, Hypno 50
2. Avant combat · `RodetteRematchIntro`<br>Somewhere on this island, peculiar<br>POKéMON are sleeping.
3. Défaite · `RodetteDefeat`<br>What an amazing TRAINER!
4. Texte · `RodettePostBattle`<br>Somewhere on this island, peculiar<br>POKéMON are sleeping.<br><br>Could it be that they're waiting<br>for you?

**Textes locaux sans appel direct dans les blocs ci-dessus**

- `LooksLikeTrainerTowerIsClosed`<br>トレーナータワーには<br>いまは　はいれない　みたい‥
- `TrainerTowerIsOpenLetsGoIn`<br>トレーナータワーが　あいてる！<br>さっそく　はいってみよう！

## SevenIsland_TanobyRuins_ScufibChamber

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_TanobyRuins_ScufibChamber/map.json)

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_TanobyRuins_ScufibChamber/scripts.inc#L1)**

1. `map_script MAP_SCRIPT_ON_TRANSITION, SevenIsland_TanobyRuins_ScufibChamber_OnTransition`

**[OnTransition](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_TanobyRuins_ScufibChamber/scripts.inc#L5)**

1. Appeler · `EventScript_TryDarkenRuins`

## SevenIsland_TanobyRuins_DilfordChamber

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_TanobyRuins_DilfordChamber/map.json)

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_TanobyRuins_DilfordChamber/scripts.inc#L1)**

1. `map_script MAP_SCRIPT_ON_TRANSITION, SevenIsland_TanobyRuins_DilfordChamber_OnTransition`

**[OnTransition](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_TanobyRuins_DilfordChamber/scripts.inc#L5)**

1. Appeler · `EventScript_TryDarkenRuins`

## SevenIsland_Harbor

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_Harbor/map.json)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 8, 9 | `SEAGALLOP` | `FACE_DOWN` | `0x0` | `0` |
| 8, 6 | `SAILOR` | `FACE_UP` | `Sailor` | `0` |

**[Sailor](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_Harbor/scripts.inc#L4)**

1. Se tourner vers le joueur
2. Texte · `WhereDoYouWantToSail`<br>Ahoy, there!<br>Where do you want to sail?
3. État · `VAR_0x8004, SEAGALLOP_SEVEN_ISLAND`
4. Rejoindre · `EventScript_ChooseDestFromIsland`

## SevenIsland_House_Room2

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_House_Room2/map.json)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 6, 5 | `VAR_0` | `FACE_LEFT` | `0x0` | `0` |

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_House_Room2/scripts.inc#L1)**

1. `map_script MAP_SCRIPT_ON_TRANSITION, SevenIsland_House_Room2_OnTransition`
2. `map_script MAP_SCRIPT_ON_FRAME_TABLE, SevenIsland_House_Room2_OnFrame`

**[OnTransition](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_House_Room2/scripts.inc#L6)**

1. `special SetEReaderTrainerGfxId`

**[OnFrame](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_House_Room2/scripts.inc#L10)**

1. `map_script_2 VAR_TEMP_1, 0, BattleVisitingTrainer`

**[BattleVisitingTrainer](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_House_Room2/scripts.inc#L14)**

1. **PLAYER** · ↓ ×3 · → ×2
2. Attendre la fin des mouvements
3. `special BufferEReaderTrainerGreeting`
4. `msgbox gStringVar4`
5. Fermer la boîte
6. État · `VAR_0x8004, 2`
7. État · `VAR_0x8005, 0`
8. `special StartSpecialBattle`
9. `call_if_eq VAR_RESULT, 3, BattleTie`
10. `call_if_eq VAR_RESULT, 1, BattleWon`
11. `call_if_eq VAR_RESULT, 2, BattleLost`
12. Fermer la boîte
13. `special HealPlayerParty`
14. **PLAYER** · ← ×2 · ↑ ×4 · pause 8
15. Attendre la fin des mouvements
16. `special LoadPlayerParty`
17. État · `VAR_TEMP_1, 1`
18. Transfert · `MAP_SEVEN_ISLAND_HOUSE_ROOM1, 4, 1`

**[BattleTie](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_House_Room2/scripts.inc#L39)**

1. État · `VAR_MAP_SCENE_SEVEN_ISLAND_HOUSE_ROOM1, 3`
2. Texte · `MatchEndedUpDraw`<br>The match ended up a draw.

**[BattleWon](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_House_Room2/scripts.inc#L44)**

1. État · `VAR_MAP_SCENE_SEVEN_ISLAND_HOUSE_ROOM1, 1`
2. `special ShowFieldMessageStringVar4`
3. `waitbuttonpress`

**[BattleLost](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_House_Room2/scripts.inc#L51)**

1. État · `VAR_MAP_SCENE_SEVEN_ISLAND_HOUSE_ROOM1, 2`
2. `special ShowFieldMessageStringVar4`
3. `waitbuttonpress`

## SevenIsland_SevaultCanyon_House

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_SevaultCanyon_House/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_SevaultCanyon_House/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 2, 4 | `CHANSEY_DANCE_MAN` | `FACE_DOWN` | `ChanseyDanceMan` | `0` |
| 4, 2 | `CHANSEY` | `FACE_DOWN` | `Chansey` | `0` |
| 6, 4 | `ITEM_BALL` | `FACE_DOWN` | `ItemLuckyPunch` | `FLAG_HIDE_SEVEN_ISLAND_SEVAULT_CANYON_HOUSE_LUCKY_PUNCH` |

**[ChanseyDanceMan](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_SevaultCanyon_House/scripts.inc#L6)**

1. `goto_if_set DID_CHANSEY_DANCE, AlreadyDanced`
2. `playbgm MUS_SCHOOL, 0`
3. **CHANSEY_DANCE_MAN** · sur place ↓ · pause 16 · sur place ↓ · pause 16 · sur place ↓ · pause 16 · sur place ↓ · pause 16 · pivot → · pause 4 · pivot ↑ · pause 4 · pivot ← · pause 4 · pivot ↓ · pause 4
4. Attendre la fin des mouvements
5. `fadedefaultbgm`
6. Pause · `30`
7. **CHANSEY_DANCE_MAN** · face au joueur
8. Attendre la fin des mouvements
9. Texte · `ChanseyDanceJoinIn`<br>Dance, dance!<br>CHANSEY Dance!<br><br>You join in, too!<br>Dance, dance!
10. `msgbox WouldYouLikeToDance, MSGBOX_YESNO`
11. Texte · `WouldYouLikeToDance`<br>Would you like to dance?
12. `goto_if_eq VAR_RESULT, NO, DeclineDance`
13. Texte · `DancedChanseyDance`<br>{PLAYER} danced the CHANSEY Dance!
14. Fermer la boîte
15. Appeler · `EventScript_RestorePrevTextColor`
16. `call_if_ne VAR_FACING, DIR_SOUTH, PlayerFaceDown`
17. Pause · `30`
18. `playbgm MUS_SCHOOL, 0`
19. **PLAYER** · sur place ↓ · pause 16 · sur place ↓ · pause 16 · sur place ↓ · pause 16 · sur place ↓ · pause 16 · pivot → · pause 4 · pivot ↑ · pause 4 · pivot ← · pause 4 · pivot ↓ · pause 4
20. Attendre la fin des mouvements
21. `fadedefaultbgm`
22. Pause · `30`
23. Appeler · `EventScript_OutOfCenterPartyHeal`
24. Texte · `YoureAllChipperNow`<br>Ahahahaha!<br><br>There, you're all chipper now!<br>Lucky!
25. Activer · `DID_CHANSEY_DANCE`

**[PlayerFaceDown](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_SevaultCanyon_House/scripts.inc#L36)**

1. **PLAYER** · pivot ↓
2. Attendre la fin des mouvements

**[AlreadyDanced](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_SevaultCanyon_House/scripts.inc#L41)**

1. **CHANSEY_DANCE_MAN** · face au joueur
2. Attendre la fin des mouvements
3. Texte · `ChanseyDanceJoinIn`<br>Dance, dance!<br>CHANSEY Dance!<br><br>You join in, too!<br>Dance, dance!

**[DeclineDance](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_SevaultCanyon_House/scripts.inc#L48)**

1. Texte · `ComeOnDance`<br>Come on, dance!

**[Chansey](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_SevaultCanyon_House/scripts.inc#L73)**

1. Se tourner vers le joueur
2. `playmoncry SPECIES_CHANSEY, CRY_MODE_NORMAL`
3. Texte · `Chansey`<br>CHANSEY: Chansi! Chansi!

**[ItemLuckyPunch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/item_ball_scripts.inc#L665)**

1. `finditem ITEM_LUCKY_PUNCH`

## SevenIsland_SevaultCanyon_Entrance

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_SevaultCanyon_Entrance/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_SevaultCanyon_Entrance/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 12, 6 | `WOMAN_2` | `FACE_LEFT` | `Miah` | `0` |
| 3, 34 | `BEAUTY` | `FACE_RIGHT` | `Eve` | `0` |
| 4, 34 | `MAN` | `FACE_LEFT` | `Jon` | `0` |
| 11, 26 | `CAMPER` | `FACE_DOWN_UP_AND_RIGHT` | `Nicolas` | `0` |
| 10, 26 | `PICNICKER` | `FACE_DOWN_UP_AND_LEFT` | `Madeline` | `0` |
| 11, 17 | `ROCKER` | `ROTATE_COUNTERCLOCKWISE` | `Mason` | `0` |
| 7, -2 | `COOLTRAINER_M` | `—` | `0` | `0` |
| 14, 26 | `sign` | `—` | `RouteSign` | `—` |

**[RouteSign](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_SevaultCanyon_Entrance/scripts.inc#L4)**

1. Texte · `RouteSign`<br>SEVAULT CANYON ENTRANCE<br><br>TRAINERS are asked to refrain from<br>damaging plants in the CANYON.

**[Miah](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2593)**

1. **Combat** · `TRAINER_AROMA_LADY_MIAH` · Bellossom 50, Bellossom 50
2. Avant combat · `MiahIntro`<br>Kyahaha!<br>I'll flick you away effortlessly!
3. Défaite · `MiahDefeat`<br>Tch!<br>Too strong for me!
4. `specialvar VAR_RESULT, ShouldTryRematchBattle`
5. `goto_if_eq VAR_RESULT, TRUE, MiahRematch`
6. Texte · `MiahPostBattle`<br>What's that?<br>I don't act the way I look?<br><br>Heh, that's a part of my strategy!

**[MiahRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2600)**

1. **Combat** · `TRAINER_AROMA_LADY_MIAH` · Bellossom 50, Bellossom 50
2. Avant combat · `MiahRematchIntro`<br>Kyahaha!<br><br>Coming back won't change a thing.<br>I'll flick you away effortlessly!
3. Défaite · `MiahDefeat`<br>Tch!<br>Too strong for me!
4. Texte · `MiahPostBattle`<br>What's that?<br>I don't act the way I look?<br><br>Heh, that's a part of my strategy!

**[Eve](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2605)**

1. **Combat** · `TRAINER_YOUNG_COUPLE_EVE_JON` · Golduck 50, Psyduck 50
2. Avant combat · `EveIntro`<br>EVE: I'll team up with JON and<br>battle together.
3. Défaite · `EveDefeat`<br>EVE: Me and JON, we lost.<br>Ehehe.
4. Défaite · `EveNotEnoughMons`<br>EVE: I want to team up with JON<br>when I battle you.<br><br>Come back with two POKéMON, okay?
5. `specialvar VAR_RESULT, ShouldTryRematchBattle`
6. `goto_if_eq VAR_RESULT, TRUE, EveRematch`
7. Texte · `EvePostBattle`<br>EVE: I'm going to work harder with<br>JON.

**[EveRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2612)**

1. **Combat** · `TRAINER_YOUNG_COUPLE_EVE_JON` · Golduck 50, Psyduck 50
2. Avant combat · `EveRematchIntro`<br>EVE: I'll team up with JON and<br>battle together again.
3. Défaite · `EveDefeat`<br>EVE: Me and JON, we lost.<br>Ehehe.
4. Défaite · `EveNotEnoughMons`<br>EVE: I want to team up with JON<br>when I battle you.<br><br>Come back with two POKéMON, okay?
5. Texte · `EvePostBattle`<br>EVE: I'm going to work harder with<br>JON.

**[Jon](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2617)**

1. **Combat** · `TRAINER_YOUNG_COUPLE_EVE_JON` · Golduck 50, Psyduck 50
2. Avant combat · `JonIntro`<br>JON: When I'm with EVE, it feels<br>like we could never lose.
3. Défaite · `JonDefeat`<br>JON: When I'm with EVE,<br>it doesn't feel like I've lost!
4. Défaite · `JonNotEnoughMons`<br>JON: If it's with EVE, I'll be<br>happy to battle with you.<br><br>So, I'd like to make it a<br>two-on-two battle, if I may.
5. `specialvar VAR_RESULT, ShouldTryRematchBattle`
6. `goto_if_eq VAR_RESULT, TRUE, JonRematch`
7. Texte · `JonPostBattle`<br>JON: When I'm with EVE, I feel<br>giddy whether I win or lose.<br><br>It's magical!

**[JonRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2624)**

1. **Combat** · `TRAINER_YOUNG_COUPLE_EVE_JON` · Golduck 50, Psyduck 50
2. Avant combat · `JonRematchIntro`<br>JON: When I'm with EVE, it feels<br>like we could never lose, not ever.
3. Défaite · `JonDefeat`<br>JON: When I'm with EVE,<br>it doesn't feel like I've lost!
4. Défaite · `JonNotEnoughMons`<br>JON: If it's with EVE, I'll be<br>happy to battle with you.<br><br>So, I'd like to make it a<br>two-on-two battle, if I may.
5. Texte · `JonPostBattle`<br>JON: When I'm with EVE, I feel<br>giddy whether I win or lose.<br><br>It's magical!

**[Mason](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2629)**

1. **Combat** · `TRAINER_JUGGLER_MASON` · Voltorb 47, Pineco 47, Voltorb 47, Pineco 47
2. Avant combat · `MasonIntro`<br>Howdy!<br>Are you a member of my fan club?
3. Défaite · `MasonDefeat`<br>Oh, so you're not a fan…<br><br>Well, I can change that.<br>Let me sing for you!
4. `specialvar VAR_RESULT, ShouldTryRematchBattle`
5. `goto_if_eq VAR_RESULT, TRUE, MasonRematch`
6. Texte · `MasonPostBattle`<br>Lalalah…<br>My POKéMON, I send them out,<br>↳ all the girls scream and shout!

**[MasonRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2636)**

1. **Combat** · `TRAINER_JUGGLER_MASON` · Voltorb 47, Pineco 47, Voltorb 47, Pineco 47
2. Avant combat · `MasonRematchIntro`<br>Howdy! You're a member of my<br>fan club, isn't that right?
3. Défaite · `MasonDefeat`<br>Oh, so you're not a fan…<br><br>Well, I can change that.<br>Let me sing for you!
4. Texte · `MasonPostBattle`<br>Lalalah…<br>My POKéMON, I send them out,<br>↳ all the girls scream and shout!

**[Nicolas](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2641)**

1. **Combat** · `TRAINER_PKMN_RANGER_NICOLAS` · Weepinbell 51, Victreebel 51
2. Avant combat · `NicolasIntro`<br>This island is too spread out…<br>It's not easy patrolling the place.
3. Défaite · `NicolasDefeat`<br>Uh-huh…
4. `specialvar VAR_RESULT, ShouldTryRematchBattle`
5. `goto_if_eq VAR_RESULT, TRUE, NicolasRematch`
6. Texte · `NicolasPostBattle`<br>TRAINERS like you from cities,<br>they sure are tough.<br><br>You'll be headed for the TOWER,<br>won't you?

**[NicolasRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2648)**

1. **Combat** · `TRAINER_PKMN_RANGER_NICOLAS` · Weepinbell 51, Victreebel 51
2. Avant combat · `NicolasRematchIntro`<br>This island is too spread out…<br>Patrolling the place is a drag…
3. Défaite · `NicolasDefeat`<br>Uh-huh…
4. Texte · `NicolasPostBattle`<br>TRAINERS like you from cities,<br>they sure are tough.<br><br>You'll be headed for the TOWER,<br>won't you?

**[Madeline](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2653)**

1. **Combat** · `TRAINER_PKMN_RANGER_MADELINE` · Gloom 51, Vileplume 51
2. Avant combat · `MadelineIntro`<br>I punish people who abuse<br>POKéMON!
3. Défaite · `MadelineDefeat`<br>You don't seem to be a problem<br>TRAINER.
4. `specialvar VAR_RESULT, ShouldTryRematchBattle`
5. `goto_if_eq VAR_RESULT, TRUE, MadelineRematch`
6. Texte · `MadelinePostBattle`<br>If you treat your POKéMON with<br>kindness, they'll understand.

**[MadelineRematch](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainers.inc#L2660)**

1. **Combat** · `TRAINER_PKMN_RANGER_MADELINE` · Gloom 51, Vileplume 51
2. Avant combat · `MadelineRematchIntro`<br>I don't forgive people who abuse<br>POKéMON!
3. Défaite · `MadelineDefeat`<br>You don't seem to be a problem<br>TRAINER.
4. Texte · `MadelinePostBattle`<br>If you treat your POKéMON with<br>kindness, they'll understand.

## SevenIsland_TanobyRuins_LiptooChamber

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_TanobyRuins_LiptooChamber/map.json)

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_TanobyRuins_LiptooChamber/scripts.inc#L1)**

1. `map_script MAP_SCRIPT_ON_TRANSITION, SevenIsland_TanobyRuins_LiptooChamber_OnTransition`

**[OnTransition](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_TanobyRuins_LiptooChamber/scripts.inc#L5)**

1. Appeler · `EventScript_TryDarkenRuins`

## SevenIsland_Mart

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_Mart/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_Mart/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 2, 3 | `CLERK` | `FACE_RIGHT` | `Clerk` | `0` |
| 6, 2 | `LASS` | `FACE_UP_AND_RIGHT` | `Lass` | `0` |
| 9, 5 | `FISHER` | `WANDER_UP_AND_DOWN (1, 1)` | `Fisher` | `0` |
| 5, 4 | `HIKER` | `FACE_DOWN` | `Hiker` | `0` |

**[Clerk](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_Mart/scripts.inc#L4)**

1. `goto_if_questlog EventScript_ReleaseEnd`
2. Se tourner vers le joueur
3. Texte · `MayIHelpYou`<br>Hi, there!<br>May I help you?
4. `pokemart SevenIsland_Mart_Items`
5. `msgbox Text_PleaseComeAgain`

**[Items](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_Mart/scripts.inc#L16)**

1. Fin du bloc.

**[Lass](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_Mart/scripts.inc#L30)**

1. Texte · `MonHavePersonalitiesOfTheirOwn`<br>POKéMON have personalities of their<br>own, just like people.<br><br>My PIKACHU has a HASTY nature,<br>so it grew to be a speedy POKéMON.

**[Hiker](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_Mart/scripts.inc#L34)**

1. Texte · `PreparationsCompleteForRuins`<br>Okay, preparations are complete<br>for me to explore the RUINS.

**[Fisher](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_Mart/scripts.inc#L38)**

1. Texte · `NeedToFishOnSevenIsland`<br>I need to fish on SEVEN ISLAND.<br><br>That will complete my fishing tour<br>of the SEVII ISLANDS.<br><br>I'd better stock up on some<br>POKé BALLS first, though.

## SevenIsland_TanobyRuins_ViapoisChamber

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_TanobyRuins_ViapoisChamber/map.json)

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_TanobyRuins_ViapoisChamber/scripts.inc#L1)**

1. `map_script MAP_SCRIPT_ON_TRANSITION, SevenIsland_TanobyRuins_ViapoisChamber_OnTransition`

**[OnTransition](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_TanobyRuins_ViapoisChamber/scripts.inc#L5)**

1. Appeler · `EventScript_TryDarkenRuins`

## SevenIsland_SevaultCanyon_TanobyKey

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_SevaultCanyon_TanobyKey/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_SevaultCanyon_TanobyKey/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 7, 6 | `TANOBY_KEY_BOULDER1` | `LOOK_AROUND` | `StrengthBoulder` | `0` |
| 8, 6 | `TANOBY_KEY_BOULDER2` | `LOOK_AROUND` | `StrengthBoulder` | `0` |
| 8, 9 | `TANOBY_KEY_BOULDER3` | `LOOK_AROUND` | `StrengthBoulder` | `0` |
| 6, 10 | `TANOBY_KEY_BOULDER4` | `LOOK_AROUND` | `StrengthBoulder` | `0` |
| 8, 10 | `TANOBY_KEY_BOULDER5` | `LOOK_AROUND` | `StrengthBoulder` | `0` |
| 6, 9 | `TANOBY_KEY_BOULDER6` | `LOOK_AROUND` | `StrengthBoulder` | `0` |
| 6, 6 | `TANOBY_KEY_BOULDER7` | `LOOK_AROUND` | `StrengthBoulder` | `0` |
| 7, 2 | `trigger` | `—` | `Switch1` | `VAR_TEMP_1 = 99` |
| 9, 8 | `trigger` | `—` | `Switch7` | `VAR_TEMP_7 = 99` |
| 5, 8 | `trigger` | `—` | `Switch6` | `VAR_TEMP_6 = 99` |
| 9, 6 | `trigger` | `—` | `Switch5` | `VAR_TEMP_5 = 99` |
| 5, 6 | `trigger` | `—` | `Switch4` | `VAR_TEMP_4 = 99` |
| 10, 4 | `trigger` | `—` | `Switch3` | `VAR_TEMP_3 = 99` |
| 4, 4 | `trigger` | `—` | `Switch2` | `VAR_TEMP_2 = 99` |

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_SevaultCanyon_TanobyKey/scripts.inc#L3)**

1. `map_script MAP_SCRIPT_ON_TRANSITION, SevenIsland_SevaultCanyon_TanobyKey_OnTransition`

**[OnTransition](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_SevaultCanyon_TanobyKey/scripts.inc#L7)**

1. `setworldmapflag FLAG_WORLD_MAP_SEVEN_ISLAND_SEVAULT_CANYON_TANOBY_KEY`
2. `call_if_set FLAG_SYS_UNLOCKED_TANOBY_RUINS, MoveBouldersToSolvedPos`
3. État · `VAR_TEMP_1, 0`
4. État · `VAR_TEMP_2, 0`
5. État · `VAR_TEMP_3, 0`
6. État · `VAR_TEMP_4, 0`
7. État · `VAR_TEMP_5, 0`
8. État · `VAR_TEMP_6, 0`
9. État · `VAR_TEMP_7, 0`
10. État · `NUM_SWITCHES_PRESSED, 0`

**[MoveBouldersToSolvedPos](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_SevaultCanyon_TanobyKey/scripts.inc#L20)**

1. Placer · `TANOBY_KEY_BOULDER1, 7, 2`
2. Placer · `TANOBY_KEY_BOULDER2, 4, 4`
3. Placer · `TANOBY_KEY_BOULDER3, 10, 4`
4. Placer · `TANOBY_KEY_BOULDER4, 5, 6`
5. Placer · `TANOBY_KEY_BOULDER5, 9, 6`
6. Placer · `TANOBY_KEY_BOULDER6, 5, 8`
7. Placer · `TANOBY_KEY_BOULDER7, 9, 8`

**[Switch1](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_SevaultCanyon_TanobyKey/scripts.inc#L30)**

1. `goto_if_eq VAR_TEMP_1, 100, SwitchAlreadyPressed`
2. Appeler · `SwitchPressed`
3. État · `VAR_TEMP_1, 100`
4. `goto_if_eq NUM_SWITCHES_PRESSED, 7, PuzzleSolved`

**[Switch2](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_SevaultCanyon_TanobyKey/scripts.inc#L39)**

1. `goto_if_eq VAR_TEMP_2, 100, SwitchAlreadyPressed`
2. Appeler · `SwitchPressed`
3. État · `VAR_TEMP_2, 100`
4. `goto_if_eq NUM_SWITCHES_PRESSED, 7, PuzzleSolved`

**[Switch3](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_SevaultCanyon_TanobyKey/scripts.inc#L48)**

1. `goto_if_eq VAR_TEMP_3, 100, SwitchAlreadyPressed`
2. Appeler · `SwitchPressed`
3. État · `VAR_TEMP_3, 100`
4. `goto_if_eq NUM_SWITCHES_PRESSED, 7, PuzzleSolved`

**[Switch4](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_SevaultCanyon_TanobyKey/scripts.inc#L57)**

1. `goto_if_eq VAR_TEMP_4, 100, SwitchAlreadyPressed`
2. Appeler · `SwitchPressed`
3. État · `VAR_TEMP_4, 100`
4. `goto_if_eq NUM_SWITCHES_PRESSED, 7, PuzzleSolved`

**[Switch5](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_SevaultCanyon_TanobyKey/scripts.inc#L66)**

1. `goto_if_eq VAR_TEMP_5, 100, SwitchAlreadyPressed`
2. Appeler · `SwitchPressed`
3. État · `VAR_TEMP_5, 100`
4. `goto_if_eq NUM_SWITCHES_PRESSED, 7, PuzzleSolved`

**[Switch6](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_SevaultCanyon_TanobyKey/scripts.inc#L75)**

1. `goto_if_eq VAR_TEMP_6, 100, SwitchAlreadyPressed`
2. Appeler · `SwitchPressed`
3. État · `VAR_TEMP_6, 100`
4. `goto_if_eq NUM_SWITCHES_PRESSED, 7, PuzzleSolved`

**[Switch7](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_SevaultCanyon_TanobyKey/scripts.inc#L84)**

1. `goto_if_eq VAR_TEMP_7, 100, SwitchAlreadyPressed`
2. Appeler · `SwitchPressed`
3. État · `VAR_TEMP_7, 100`
4. `goto_if_eq NUM_SWITCHES_PRESSED, 7, PuzzleSolved`

**[SwitchPressed](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_SevaultCanyon_TanobyKey/scripts.inc#L93)**

1. `addvar NUM_SWITCHES_PRESSED, 1`
2. `playse SE_TRUCK_MOVE`
3. État · `VAR_0x8004, 1`
4. État · `VAR_0x8005, 1`
5. État · `VAR_0x8006, 8`
6. État · `VAR_0x8007, 3`
7. `special ShakeScreen`
8. Pause · `60`

**[PuzzleSolvedShakeScreen](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_SevaultCanyon_TanobyKey/scripts.inc#L104)**

1. État · `VAR_0x8004, 2`
2. État · `VAR_0x8005, 2`
3. État · `VAR_0x8006, 10`
4. État · `VAR_0x8007, 3`
5. `special ShakeScreen`
6. Pause · `60`
7. État · `VAR_0x8004, 3`
8. État · `VAR_0x8005, 3`
9. État · `VAR_0x8006, 12`
10. État · `VAR_0x8007, 2`
11. `special ShakeScreen`
12. Pause · `60`
13. `playse SE_LAVARIDGE_FALL_WARP`

**[SwitchAlreadyPressed](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_SevaultCanyon_TanobyKey/scripts.inc#L121)**

1. Fin du bloc.

**[PuzzleSolved](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SevenIsland_SevaultCanyon_TanobyKey/scripts.inc#L125)**

1. Appeler · `PuzzleSolvedShakeScreen`
2. Texte · `MysteriousRumbleFarAway`<br>A mysterious rumble echoed<br>somewhere far away.
3. Activer · `FLAG_SYS_UNLOCKED_TANOBY_RUINS`

## TrainerTower_Roof

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_Roof/map.json)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 9, 7 | `TRAINER_TOWER_DUDE` | `FACE_DOWN` | `TrainerTower_EventScript_Owner` | `FLAG_TEMP_6` |

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_Roof/scripts.inc#L1)**

1. `map_script MAP_SCRIPT_ON_RESUME, TrainerTower_OnResume`
2. `map_script MAP_SCRIPT_ON_FRAME_TABLE, TrainerTower_OnFrame`

**[Owner](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_Roof/scripts.inc#L8)**

1. Appeler · `TrainerTower_EventScript_SpeakToOwner`

**[Arrived](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainer_tower.inc#L274)**

1. Texte · `ImOwnerBattledPerfectly`<br>Hello…<br><br>I am the owner of this TOWER…<br><br>How the sky soars above this<br>rooftop…<br><br>The caress of the winds up here…<br><br>It's all so perfect…<br><br>The way you battled…<br>It, too, was perfection…
2. Suite directe → `GivePrize`

**[GivePrize](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainer_tower.inc#L276)**

1. `ttower_giveprize`
2. `switch VAR_RESULT`
3. `case 0, ReceivePrize`
4. `case 1, NoRoomForPrize`
5. `case 2, CheckFinalTime`
6. Suite directe → `ReceivePrize`

**[ReceivePrize](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainer_tower.inc#L283)**

1. Texte · `ThisIsForYou`<br>This is for you…
2. `playfanfare MUS_LEVEL_UP`
3. Texte · `ObtainedTheX`<br>Obtained the {STR_VAR_2}!
4. `bufferstdstring STR_VAR_3, STDSTRING_ITEMS_POCKET`
5. Texte · `PutItemAway`<br>{PLAYER} put the {STR_VAR_2}<br>in the {STR_VAR_3}.
6. Appeler · `EventScript_RestorePrevTextColor`
7. Rejoindre · `CheckFinalTime`

**[NoRoomForPrize](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainer_tower.inc#L295)**

1. Texte · `ThisIsForYou`<br>This is for you…
2. Texte · `BagIsFull`<br>The BAG is full…
3. Rejoindre · `CheckFinalTime`

**[CheckFinalTime](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainer_tower.inc#L300)**

1. `ttower_checkfinaltime`
2. `switch VAR_RESULT`
3. `case 0, NewRecord`
4. `case 1, NoNewRecord`
5. `case 2, OwnerEnd`
6. Suite directe → `NewRecord`

**[NewRecord](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainer_tower.inc#L307)**

1. Texte · `DoneItInRecordTime`<br>Oh!<br>Stupendous!<br><br>It's marvelous how you've come up<br>here so quickly.<br><br>The fact is, you've done it in<br>record time…<br><br>I'll have your record posted at<br>the reception counter.
2. Rejoindre · `OwnerEnd`

**[NoNewRecord](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainer_tower.inc#L311)**

1. Texte · `TookSweetTimeGettingHere`<br>You seem to have taken your sweet<br>time getting here…
2. Suite directe → `OwnerEnd`

**[OwnerEnd](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainer_tower.inc#L313)**

1. Texte · `IdLikeToSeeBetterTime`<br>What I would like to see is a<br>better time out of you…<br><br>I'm counting on you.<br><br>Until then, farewell…

## TrainerTower_3F

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_3F/map.json)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 9, 7 | `TRAINER_TOWER_DUDE` | `FACE_DOWN` | `TrainerTower_EventScript_Owner` | `FLAG_TEMP_6` |
| 10, 10 | `TOWER_TRAINER_DOUBLES1` | `FACE_DOWN` | `TrainerTower_EventScript_DoublesTrainer1` | `FLAG_TEMP_2` |
| 15, 13 | `TOWER_TRAINER_SINGLES` | `FACE_LEFT` | `TrainerTower_EventScript_SinglesTrainer` | `FLAG_TEMP_3` |
| 10, 16 | `TOWER_TRAINER_KNOCKOUT` | `FACE_UP` | `TrainerTower_EventScript_KnockoutTrainer` | `FLAG_TEMP_4` |
| 11, 10 | `TOWER_TRAINER_DOUBLES2` | `FACE_DOWN` | `TrainerTower_EventScript_DoublesTrainer2` | `FLAG_TEMP_5` |
| 10, 13 | `trigger` | `—` | `TrainerTower_EventScript_SingleBattleTrigger` | `VAR_TEMP_E = 0` |
| 9, 12 | `trigger` | `—` | `TrainerTower_EventScript_DoubleBattleTriggerTop` | `VAR_TEMP_F = 0` |
| 9, 13 | `trigger` | `—` | `TrainerTower_EventScript_DoubleBattleTriggerBottom` | `VAR_TEMP_F = 0` |

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_3F/scripts.inc#L1)**

1. `map_script MAP_SCRIPT_ON_RESUME, TrainerTower_OnResume`
2. `map_script MAP_SCRIPT_ON_TRANSITION, TrainerTower_OnTransition`
3. `map_script MAP_SCRIPT_ON_FRAME_TABLE, TrainerTower_OnFrame`

**[DoublesTrainer1](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_3F/scripts.inc#L9)**

1. Appeler · `TrainerTower_EventScript_SpeakToDoublesTrainer1`

**[SinglesTrainer](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_3F/scripts.inc#L13)**

1. Appeler · `TrainerTower_EventScript_SpeakToSinglesTrainer`

**[KnockoutTrainer](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_3F/scripts.inc#L17)**

1. Appeler · `TrainerTower_EventScript_SpeakToKnockoutTrainer`

**[DoublesTrainer2](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_3F/scripts.inc#L21)**

1. Appeler · `TrainerTower_EventScript_SpeakToDoublesTrainer2`

**[Owner](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_3F/scripts.inc#L25)**

1. Appeler · `TrainerTower_EventScript_SpeakToOwner`

## TrainerTower_Lobby

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_Lobby/map.json) · [Textes](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_Lobby/text.inc)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 4, 9 | `TOWER_NURSE` | `FACE_DOWN` | `Nurse` | `0` |
| 14, 9 | `TOWER_MART_CLERK` | `FACE_DOWN` | `MartClerk` | `0` |
| 11, 7 | `TOWER_RECEPTIONIST` | `FACE_LEFT` | `Receptionist` | `0` |
| 12, 13 | `TOWER_COOLTRAINER_F` | `WANDER_AROUND (1, 1)` | `CooltrainerF` | `0` |
| 2, 12 | `TOWER_BALDING_MAN` | `LOOK_AROUND` | `BaldingMan` | `0` |
| 9, 7 | `trigger` | `—` | `EntryTrigger` | `VAR_MAP_SCENE_TRAINER_TOWER = 0` |
| 8, 10 | `sign` | `—` | `ShowRecords` | `—` |

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_Lobby/scripts.inc#L1)**

1. `map_script MAP_SCRIPT_ON_RESUME, TrainerTower_Lobby_OnResume`
2. `map_script MAP_SCRIPT_ON_RETURN_TO_FIELD, TrainerTower_Lobby_OnReturnToField`
3. `map_script MAP_SCRIPT_ON_TRANSITION, TrainerTower_Lobby_OnTransition`
4. `map_script MAP_SCRIPT_ON_LOAD, TrainerTower_Lobby_OnLoad`
5. `map_script MAP_SCRIPT_ON_FRAME_TABLE, TrainerTower_Lobby_OnFrame`

**[OnResume](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_Lobby/scripts.inc#L9)**

1. État · `VAR_TEMP_2, 0`
2. `ttower_resumetimer`
3. `ttower_shouldexit`
4. `goto_if_eq VAR_RESULT, FALSE, TrainerTower_Lobby_OnResumeEnd`
5. État · `VAR_TEMP_0, 0`
6. `setobjectxy PLAYER, 9, 7`
7. **PLAYER** · regard →

**[OnResumeEnd](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_Lobby/scripts.inc#L18)**

1. Fin du bloc.

**[OnReturnToField](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_Lobby/scripts.inc#L21)**

1. Faire apparaître · `TOWER_NURSE`
2. Faire apparaître · `TOWER_MART_CLERK`
3. Faire apparaître · `TOWER_RECEPTIONIST`
4. Faire apparaître · `TOWER_COOLTRAINER_F`
5. Faire apparaître · `TOWER_BALDING_MAN`

**[OnLoad](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_Lobby/scripts.inc#L29)**

1. `call_if_eq VAR_TEMP_D, 17, TrainerTower_Lobby_OpenCounterBarrier`

**[OpenCounterBarrier](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_Lobby/scripts.inc#L33)**

1. `setmetatile 17, 10, METATILE_TrainerTower_Floor_ShadeBottomLeft, 0`

**[OnTransition](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_Lobby/scripts.inc#L37)**

1. `setworldmapflag FLAG_WORLD_MAP_TRAINER_TOWER_LOBBY`
2. `getplayerxy VAR_TEMP_D, VAR_RESULT`

**[OnFrame](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_Lobby/scripts.inc#L42)**

1. `map_script_2 VAR_TEMP_0, 0, Enter`
2. `map_script_2 VAR_TEMP_D, 17, ExitElevator`

**[ExitElevator](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_Lobby/scripts.inc#L47)**

1. **PLAYER** · ↓ ×2
2. Attendre la fin des mouvements
3. `setmetatile 17, 10, METATILE_TrainerTower_CounterBarrier, 1`
4. `special DrawWholeMapView`
5. `playse SE_CLICK`
6. État · `VAR_TEMP_D, 0`

**[Enter](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_Lobby/scripts.inc#L64)**

1. État · `VAR_TEMP_0, 1`
2. `ttower_getchallengestatus`
3. `switch VAR_RESULT`
4. `case CHALLENGE_STATUS_LOST, LostChallenge`
5. `case CHALLENGE_STATUS_UNK, ExitChallengeSpeakToReceptionist`
6. `case CHALLENGE_STATUS_NORMAL, EnterEnd`
7. Suite directe → `LostChallenge`

**[LostChallenge](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_Lobby/scripts.inc#L72)**

1. Se tourner vers le joueur
2. **PLAYER** · regard →
3. Texte · `TooBadComeBackTryAgain`<br>That was too bad.<br><br>I think you put in a tremendous<br>effort in your battling.<br><br>Please come back and try again!
4. Rejoindre · `ExitChallenge`

**[ExitChallengeSpeakToReceptionist](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_Lobby/scripts.inc#L81)**

1. Se tourner vers le joueur
2. **PLAYER** · regard →
3. Texte · `MoveCounterHereWhenTrainersSwitch`<br>When the TRAINERS switch places,<br>the movement can be hectic.<br><br>To avoid the stampede, we moved<br>the reception counter here.<br><br>I'm sorry for the inconvenience.
4. Suite directe → `ExitChallenge`

**[ExitChallenge](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_Lobby/scripts.inc#L87)**

1. Fermer la boîte
2. **PLAYER** · ↓
3. Attendre la fin des mouvements
4. État · `VAR_MAP_SCENE_TRAINER_TOWER, 0`
5. Suite directe → `EnterEnd`

**[EnterEnd](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_Lobby/scripts.inc#L93)**

1. Fin du bloc.

**[Nurse](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_Lobby/scripts.inc#L96)**

1. Se tourner vers le joueur
2. Appeler · `EventScript_PkmnCenterNurse`

**[Receptionist](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_Lobby/scripts.inc#L103)**

1. Se tourner vers le joueur
2. `ttower_getbeatchallenge`
3. `goto_if_eq VAR_RESULT, TRUE, ThanksForCompeting`
4. Texte · `GiveItYourBest`<br>I hope you give it your best.
5. Rejoindre · `ReceptionistEnd`

**[ThanksForCompeting](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_Lobby/scripts.inc#L111)**

1. Texte · `ThanksForCompeting`<br>Thank you for competing!
2. Suite directe → `ReceptionistEnd`

**[ReceptionistEnd](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_Lobby/scripts.inc#L113)**

1. Fin du bloc.

**[MartClerk](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_Lobby/scripts.inc#L117)**

1. `goto_if_questlog EventScript_ReleaseEnd`
2. Se tourner vers le joueur
3. Texte · `MayIHelpYou`<br>Hi, there!<br>May I help you?
4. `pokemart TrainerTower_Lobby_Mart_Items`
5. `msgbox Text_PleaseComeAgain`

**[Mart_Items](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_Lobby/scripts.inc#L129)**

1. Fin du bloc.

**[EntryTrigger](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_Lobby/scripts.inc#L143)**

1. **PLAYER** · regard →
2. Texte · `WelcomeToTrainerTower`<br>Hello!<br><br>Welcome to TRAINER TOWER where<br>TRAINERS gather from all over!
3. `ttower_getnumfloors`
4. `goto_if_eq VAR_RESULT, FALSE, AllFloorsUsed`
5. Texte · `TrainersUpToFloorNum`<br>TRAINERS from all over the world<br>gather here to battle.<br><br>Let me see…<br><br>Right now, there are TRAINERS only<br>up to Floor {STR_VAR_1}.
6. Rejoindre · `AskEnterChallenge`

**[AllFloorsUsed](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_Lobby/scripts.inc#L153)**

1. Texte · `TrainersUpEighthFloor`<br>TRAINERS are awaiting your<br>challenge up to the eighth floor.
2. Suite directe → `AskEnterChallenge`

**[AskEnterChallenge](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_Lobby/scripts.inc#L155)**

1. Texte · `LikeToChallengeTrainers`<br>Would you like to challenge the<br>waiting TRAINERS?
2. `multichoice 18, 6, MULTICHOICE_YES_NO_INFO, FALSE`
3. `switch VAR_RESULT`
4. `case 0, ChooseChallenge`
5. `case 1, DeclineChallenge`
6. `case 2, ChallengeInfo`
7. `case SCR_MENU_CANCEL, DeclineChallenge`

**[ChallengeInfo](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_Lobby/scripts.inc#L166)**

1. Texte · `ExplainTrainerTower`<br>Here at TRAINER TOWER, there is an<br>event called TIME ATTACK.<br><br>You will be timed on how quickly<br>you can get from the reception<br>↳ counter to the OWNER on the roof.<br><br>The best times will be recorded on<br>the Time Board.<br><br>Try competing with friends to see<br>who can beat it the fastest.<br><br>You will not earn any EXP. Points<br>or money by beating TRAINERS here.
2. Rejoindre · `AskEnterChallenge`

**[ChooseChallenge](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_Lobby/scripts.inc#L171)**

1. `multichoice 13, 3, MULTICHOICE_TRAINER_TOWER_MODE, FALSE`
2. `switch VAR_RESULT`
3. `case 0, BeginChallenge`
4. `case 1, BeginChallenge`
5. `case 2, BeginChallenge`
6. `case 3, BeginChallenge`
7. `case 4, DeclineChallenge`
8. `case SCR_MENU_CANCEL, DeclineChallenge`

**[BeginChallenge](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_Lobby/scripts.inc#L182)**

1. `copyvar VAR_0x8005, VAR_RESULT`
2. État · `VAR_MAP_SCENE_TRAINER_TOWER, 1`
3. `special HealPlayerParty`
4. Texte · `StartClockGetSetGo`<br>Okay, I'll get the clock started,<br>so give it everything you have.<br><br>On your marks…<br><br>Get set…<br><br>Go!
5. `ttower_startchallenge`

**[DeclineChallenge](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_Lobby/scripts.inc#L191)**

1. Texte · `PleaseVisitUsAgain`<br>Please do visit us again!
2. Fermer la boîte
3. **PLAYER** · ↓
4. Attendre la fin des mouvements

**[ShowRecords](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_Lobby/scripts.inc#L207)**

1. `fadescreen FADE_TO_BLACK`
2. État · `VAR_0x8004, 1`
3. `special ShowBattleRecords`

**[CooltrainerF](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_Lobby/scripts.inc#L216)**

1. Texte · `WonderWhatKindsOfTrainers`<br>I'm here to see how good I am.<br><br>I wonder what kinds of TRAINERS<br>are waiting for me?<br><br>It's nerve-racking!

**[BaldingMan](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_Lobby/scripts.inc#L220)**

1. Texte · `StairsTougherThanAnyBattle`<br>Gasp, gasp…<br>Gasp…<br><br>Never mind battling! These stairs…<br>They're tougher than any battle…

**[TrainerTower_OnResume](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainer_tower.inc#L13)**

1. État · `VAR_TEMP_2, 0`
2. `ttower_resumetimer`

**[TrainerTower_OnTransition](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainer_tower.inc#L18)**

1. `ttower_initfloor`
2. `switch VAR_RESULT`
3. `case CHALLENGE_TYPE_SINGLE, TrainerTower_EventScript_SetObjectsSingles`
4. `case CHALLENGE_TYPE_DOUBLE, TrainerTower_EventScript_SetObjectsDoubles`
5. `case CHALLENGE_TYPE_KNOCKOUT, TrainerTower_EventScript_SetObjectsKnockout`
6. Activer · `HIDE_TRAINER_DOUBLES1`
7. Activer · `HIDE_TRAINER_SINGLES`
8. Activer · `HIDE_TRAINER_KNOCKOUT`
9. Activer · `HIDE_TRAINER_DOUBLES2`
10. État · `DISABLE_SINGLES_TRIGGER, TRUE`
11. État · `DISABLE_DOUBLES_TRIGGER, TRUE`

**[TrainerTower_EventScript_SetObjectsSingles](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainer_tower.inc#L32)**

1. Activer · `HIDE_TRAINER_DOUBLES1`
2. Activer · `HIDE_TRAINER_KNOCKOUT`
3. Activer · `HIDE_TRAINER_DOUBLES2`
4. État · `DISABLE_DOUBLES_TRIGGER, TRUE`
5. Placer · `TOWER_TRAINER_SINGLES, 15, 13`
6. Posture · `TOWER_TRAINER_SINGLES, MOVEMENT_TYPE_FACE_LEFT`
7. Rejoindre · `TrainerTower_EventScript_HideOwner`

**[TrainerTower_EventScript_SetObjectsDoubles](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainer_tower.inc#L41)**

1. Activer · `HIDE_TRAINER_SINGLES`
2. Activer · `HIDE_TRAINER_KNOCKOUT`
3. État · `DISABLE_SINGLES_TRIGGER, TRUE`
4. `ttower_isfloorcleared`
5. `goto_if_eq VAR_RESULT, TRUE, TrainerTower_EventScript_SetObjectsDoublesAlreadyBeaten`
6. Placer · `TOWER_TRAINER_DOUBLES1, 10, 12`
7. Posture · `TOWER_TRAINER_DOUBLES1, MOVEMENT_TYPE_FACE_LEFT`
8. Placer · `TOWER_TRAINER_DOUBLES2, 10, 13`
9. Posture · `TOWER_TRAINER_DOUBLES2, MOVEMENT_TYPE_FACE_LEFT`
10. Rejoindre · `TrainerTower_EventScript_HideOwner`

**[TrainerTower_EventScript_SetObjectsDoublesAlreadyBeaten](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainer_tower.inc#L53)**

1. Placer · `TOWER_TRAINER_DOUBLES1, 10, 12`
2. Posture · `TOWER_TRAINER_DOUBLES1, MOVEMENT_TYPE_FACE_DOWN`
3. Placer · `TOWER_TRAINER_DOUBLES2, 11, 12`
4. Posture · `TOWER_TRAINER_DOUBLES2, MOVEMENT_TYPE_FACE_DOWN`
5. Rejoindre · `TrainerTower_EventScript_HideOwner`

**[TrainerTower_EventScript_SetObjectsKnockout](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainer_tower.inc#L61)**

1. Activer · `HIDE_TRAINER_DOUBLES2`
2. État · `DISABLE_DOUBLES_TRIGGER, TRUE`
3. Placer · `TOWER_TRAINER_DOUBLES1, 10, 10`
4. Posture · `TOWER_TRAINER_DOUBLES1, MOVEMENT_TYPE_FACE_DOWN`
5. Placer · `TOWER_TRAINER_SINGLES, 14, 13`
6. Posture · `TOWER_TRAINER_SINGLES, MOVEMENT_TYPE_FACE_LEFT`
7. Placer · `TOWER_TRAINER_KNOCKOUT, 10, 16`
8. Posture · `TOWER_TRAINER_KNOCKOUT, MOVEMENT_TYPE_FACE_UP`
9. Suite directe → `TrainerTower_EventScript_HideOwner`

**[TrainerTower_EventScript_HideOwner](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainer_tower.inc#L70)**

1. Activer · `HIDE_OWNER`

**[TrainerTower_OnFrame](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainer_tower.inc#L74)**

1. `map_script_2 VAR_TEMP_2, 0, TrainerTower_EventScript_EnterFloor`

**[TrainerTower_EventScript_EnterFloor](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainer_tower.inc#L78)**

1. État · `VAR_TEMP_2, 1`
2. `ttower_isfloorcleared`
3. `goto_if_eq VAR_RESULT, FALSE, TrainerTower_EventScript_EndEnterFloor`
4. État · `DISABLE_SINGLES_TRIGGER, TRUE`
5. État · `DISABLE_DOUBLES_TRIGGER, TRUE`
6. Suite directe → `TrainerTower_EventScript_EndEnterFloor`

**[TrainerTower_EventScript_EndEnterFloor](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainer_tower.inc#L84)**

1. `ttower_shouldexit`
2. `goto_if_eq VAR_RESULT, TRUE, TrainerTower_EventScript_WarpToLobby`

**[TrainerTower_EventScript_WarpToLobby](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainer_tower.inc#L90)**

1. Transfert · `MAP_TRAINER_TOWER_LOBBY, 9, 7`

**[TrainerTower_EventScript_TriggerBattle](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainer_tower.inc#L97)**

1. `ttower_getchallengetype`
2. `switch VAR_RESULT`
3. `case CHALLENGE_TYPE_SINGLE, TrainerTower_EventScript_DoSingleBattle`
4. `case CHALLENGE_TYPE_DOUBLE, TrainerTower_EventScript_DoDoubleBattle`
5. `case CHALLENGE_TYPE_KNOCKOUT, TrainerTower_EventScript_DoKnockoutBattle`
6. Suite directe → `TrainerTower_EventScript_DoSingleBattle`

**[TrainerTower_EventScript_DoSingleBattle](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainer_tower.inc#L104)**

1. `ttower_encountermusic`
2. **TOWER_TRAINER_SINGLES** · !
3. Attendre la fin des mouvements
4. **TOWER_TRAINER_SINGLES** · pause 16 ×3
5. Attendre la fin des mouvements
6. État · `DISABLE_SINGLES_TRIGGER, TRUE`
7. **TOWER_TRAINER_SINGLES** · ← ×4
8. Attendre la fin des mouvements
9. `ttower_getspeech TRAINER_TOWER_TEXT_INTRO, 0`
10. `msgbox gStringVar4`
11. Fermer la boîte
12. Rejoindre · `TrainerTower_EventScript_DoBattle`

**[TrainerTower_EventScript_DoDoubleBattle](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainer_tower.inc#L118)**

1. `ttower_getspeech TRAINER_TOWER_TEXT_INTRO, VAR_TEMP_3`
2. `msgbox gStringVar4`
3. État · `VAR_0x8004, TRAINER_TOWER_FUNC_GET_SPEECH`
4. État · `VAR_0x8005, TRAINER_TOWER_TEXT_INTRO`
5. `addvar VAR_TEMP_3, 1`
6. `goto_if_eq VAR_TEMP_3, 1, TrainerTower_EventScript_DoSecondTrainerIntro`
7. État · `VAR_TEMP_3, 0`
8. Suite directe → `TrainerTower_EventScript_DoSecondTrainerIntro`

**[TrainerTower_EventScript_DoSecondTrainerIntro](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainer_tower.inc#L126)**

1. `copyvar VAR_0x8006, VAR_TEMP_3`
2. `special CallTrainerTowerFunc`
3. `msgbox gStringVar4`
4. Fermer la boîte
5. Rejoindre · `TrainerTower_EventScript_DoBattle`

**[TrainerTower_EventScript_DoKnockoutBattle](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainer_tower.inc#L133)**

1. `switch VAR_TEMP_1`
2. `case 0, TrainerTower_EventScript_DoKnockoutBattle1`
3. `case 1, TrainerTower_EventScript_DoKnockoutBattle2`
4. `case 2, TrainerTower_EventScript_DoKnockoutBattle3`
5. Suite directe → `TrainerTower_EventScript_DoKnockoutBattle1`

**[TrainerTower_EventScript_DoKnockoutBattle1](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainer_tower.inc#L139)**

1. `ttower_encountermusic`
2. **TOWER_TRAINER_KNOCKOUT** · !
3. Attendre la fin des mouvements
4. **TOWER_TRAINER_KNOCKOUT** · pause 16 ×3
5. Attendre la fin des mouvements
6. **TOWER_TRAINER_KNOCKOUT** · ↑ ×2
7. Attendre la fin des mouvements
8. Rejoindre · `TrainerTower_EventScript_DoKnockoutBattleIntro`

**[TrainerTower_EventScript_DoKnockoutBattle2](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainer_tower.inc#L149)**

1. `ttower_encountermusic`
2. **TOWER_TRAINER_DOUBLES1** · !
3. Attendre la fin des mouvements
4. **TOWER_TRAINER_DOUBLES1** · pause 16 ×3
5. Attendre la fin des mouvements
6. **TOWER_TRAINER_DOUBLES1** · ↓ ×2
7. Attendre la fin des mouvements
8. Rejoindre · `TrainerTower_EventScript_DoKnockoutBattleIntro`

**[TrainerTower_EventScript_DoKnockoutBattle3](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainer_tower.inc#L159)**

1. `ttower_encountermusic`
2. **TOWER_TRAINER_SINGLES** · !
3. Attendre la fin des mouvements
4. **TOWER_TRAINER_SINGLES** · pause 16 ×3
5. Attendre la fin des mouvements
6. **TOWER_TRAINER_SINGLES** · ← ×3
7. Attendre la fin des mouvements
8. Suite directe → `TrainerTower_EventScript_DoKnockoutBattleIntro`

**[TrainerTower_EventScript_DoKnockoutBattleIntro](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainer_tower.inc#L167)**

1. `ttower_getspeech TRAINER_TOWER_TEXT_INTRO, VAR_TEMP_1`
2. `msgbox gStringVar4`
3. Fermer la boîte
4. Suite directe → `TrainerTower_EventScript_DoBattle`

**[TrainerTower_EventScript_DoBattle](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainer_tower.inc#L171)**

1. `ttower_dobattle`
2. `switch VAR_RESULT`
3. `case B_OUTCOME_WON, TrainerTower_EventScript_WonBattle`
4. `case B_OUTCOME_LOST, TrainerTower_EventScript_WarpToLobbyLost`
5. `case B_OUTCOME_DREW, TrainerTower_EventScript_WarpToLobbyLost`
6. Suite directe → `TrainerTower_EventScript_WonBattle`

**[TrainerTower_EventScript_WonBattle](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainer_tower.inc#L178)**

1. `ttower_getchallengetype`
2. `switch VAR_RESULT`
3. `case CHALLENGE_TYPE_SINGLE, TrainerTower_EventScript_SetFloorCleared`
4. `case CHALLENGE_TYPE_DOUBLE, TrainerTower_EventScript_MoveDoublesTrainers`
5. `case CHALLENGE_TYPE_KNOCKOUT, TrainerTower_EventScript_CheckNextKnockoutBattle`
6. Suite directe → `TrainerTower_EventScript_CheckNextKnockoutBattle`

**[TrainerTower_EventScript_CheckNextKnockoutBattle](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainer_tower.inc#L185)**

1. `switch VAR_TEMP_1`
2. `case 0, TrainerTower_EventScript_DoSecondKnockoutBattle`
3. `case 1, TrainerTower_EventScript_DoThirdKnockoutBattle`
4. `case 2, TrainerTower_EventScript_MoveLastKnockoutTrainer`
5. Suite directe → `TrainerTower_EventScript_DoSecondKnockoutBattle`

**[TrainerTower_EventScript_DoSecondKnockoutBattle](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainer_tower.inc#L191)**

1. `addvar VAR_TEMP_1, 1`
2. Rejoindre · `TrainerTower_EventScript_DoKnockoutBattle`

**[TrainerTower_EventScript_DoThirdKnockoutBattle](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainer_tower.inc#L195)**

1. `addvar VAR_TEMP_1, 1`
2. Rejoindre · `TrainerTower_EventScript_DoKnockoutBattle`

**[TrainerTower_EventScript_MoveDoublesTrainers](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainer_tower.inc#L199)**

1. **TOWER_TRAINER_DOUBLES2** · → · ↑ · regard ↓
2. Attendre la fin des mouvements
3. **TOWER_TRAINER_DOUBLES1** · regard ↓
4. Rejoindre · `TrainerTower_EventScript_SetFloorCleared`

**[TrainerTower_EventScript_MoveLastKnockoutTrainer](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainer_tower.inc#L205)**

1. **TOWER_TRAINER_SINGLES** · ↑ · regard ↓
2. Suite directe → `TrainerTower_EventScript_SetFloorCleared`

**[TrainerTower_EventScript_SetFloorCleared](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainer_tower.inc#L207)**

1. `ttower_clearedfloor`

**[TrainerTower_EventScript_WarpToLobbyLost](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainer_tower.inc#L211)**

1. `special HealPlayerParty`
2. `ttower_setlost`
3. Transfert · `MAP_TRAINER_TOWER_LOBBY, 9, 7`

**[TrainerTower_EventScript_SpeakToDoublesTrainer1](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainer_tower.inc#L220)**

1. `ttower_getchallengetype`
2. `switch VAR_RESULT`
3. `case CHALLENGE_TYPE_SINGLE, TrainerTower_EventScript_DoublesTrainer1PostBattle`
4. `case CHALLENGE_TYPE_DOUBLE, TrainerTower_EventScript_DoublesTrainer1PostBattle`
5. `case CHALLENGE_TYPE_KNOCKOUT, TrainerTower_EventScript_KnockoutTrainer2PostBattle`
6. Suite directe → `TrainerTower_EventScript_DoublesTrainer1PostBattle`

**[TrainerTower_EventScript_DoublesTrainer1PostBattle](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainer_tower.inc#L226)**

1. État · `VAR_0x8006, 0`
2. Rejoindre · `TrainerTower_EventScript_DoPostBattleText`

**[TrainerTower_EventScript_KnockoutTrainer2PostBattle](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainer_tower.inc#L230)**

1. État · `VAR_0x8006, 1`
2. Rejoindre · `TrainerTower_EventScript_DoPostBattleText`

**[TrainerTower_EventScript_SpeakToSinglesTrainer](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainer_tower.inc#L234)**

1. `ttower_getchallengetype`
2. `switch VAR_RESULT`
3. `case CHALLENGE_TYPE_SINGLE, TrainerTower_EventScript_SinglesTrainerPostBattle`
4. `case CHALLENGE_TYPE_DOUBLE, TrainerTower_EventScript_SinglesTrainerPostBattle`
5. `case CHALLENGE_TYPE_KNOCKOUT, TrainerTower_EventScript_KnockoutTrainer3PostBattle`
6. Suite directe → `TrainerTower_EventScript_SinglesTrainerPostBattle`

**[TrainerTower_EventScript_SinglesTrainerPostBattle](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainer_tower.inc#L240)**

1. État · `VAR_0x8006, 0`
2. Rejoindre · `TrainerTower_EventScript_DoPostBattleText`

**[TrainerTower_EventScript_KnockoutTrainer3PostBattle](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainer_tower.inc#L244)**

1. État · `VAR_0x8006, 2`
2. Rejoindre · `TrainerTower_EventScript_DoPostBattleText`

**[TrainerTower_EventScript_SpeakToKnockoutTrainer](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainer_tower.inc#L248)**

1. État · `VAR_0x8006, 0`
2. Rejoindre · `TrainerTower_EventScript_DoPostBattleText`

**[TrainerTower_EventScript_SpeakToDoublesTrainer2](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainer_tower.inc#L252)**

1. État · `VAR_0x8006, 1`
2. Suite directe → `TrainerTower_EventScript_DoPostBattleText`

**[TrainerTower_EventScript_DoPostBattleText](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainer_tower.inc#L254)**

1. `ttower_getspeech TRAINER_TOWER_TEXT_AFTER`
2. Se tourner vers le joueur
3. `msgbox gStringVar4`

**[TrainerTower_EventScript_SpeakToOwner](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainer_tower.inc#L265)**

1. Se tourner vers le joueur
2. `ttower_getownerstate`
3. `switch VAR_RESULT`
4. `case 0, TrainerTower_Roof_EventScript_Arrived`
5. `case 1, TrainerTower_Roof_EventScript_GivePrize`
6. `case 2, TrainerTower_Roof_EventScript_OwnerEnd`
7. Suite directe → `TrainerTower_Roof_EventScript_Arrived`

**[TrainerTower_Roof_EventScript_Arrived](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainer_tower.inc#L274)**

1. Texte · `TrainerTower_Roof_Text_ImOwnerBattledPerfectly`<br>Hello…<br><br>I am the owner of this TOWER…<br><br>How the sky soars above this<br>rooftop…<br><br>The caress of the winds up here…<br><br>It's all so perfect…<br><br>The way you battled…<br>It, too, was perfection…
2. Suite directe → `TrainerTower_Roof_EventScript_GivePrize`

**[TrainerTower_Roof_EventScript_GivePrize](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainer_tower.inc#L276)**

1. `ttower_giveprize`
2. `switch VAR_RESULT`
3. `case 0, TrainerTower_Roof_EventScript_ReceivePrize`
4. `case 1, TrainerTower_Roof_EventScript_NoRoomForPrize`
5. `case 2, TrainerTower_Roof_EventScript_CheckFinalTime`
6. Suite directe → `TrainerTower_Roof_EventScript_ReceivePrize`

**[TrainerTower_Roof_EventScript_ReceivePrize](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainer_tower.inc#L283)**

1. Texte · `TrainerTower_Roof_Text_ThisIsForYou`<br>This is for you…
2. `playfanfare MUS_LEVEL_UP`
3. Texte · `ObtainedTheX`<br>Obtained the {STR_VAR_2}!
4. `bufferstdstring STR_VAR_3, STDSTRING_ITEMS_POCKET`
5. Texte · `PutItemAway`<br>{PLAYER} put the {STR_VAR_2}<br>in the {STR_VAR_3}.
6. Appeler · `EventScript_RestorePrevTextColor`
7. Rejoindre · `TrainerTower_Roof_EventScript_CheckFinalTime`

**[TrainerTower_Roof_EventScript_NoRoomForPrize](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainer_tower.inc#L295)**

1. Texte · `TrainerTower_Roof_Text_ThisIsForYou`<br>This is for you…
2. Texte · `BagIsFull`<br>The BAG is full…
3. Rejoindre · `TrainerTower_Roof_EventScript_CheckFinalTime`

**[TrainerTower_Roof_EventScript_CheckFinalTime](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainer_tower.inc#L300)**

1. `ttower_checkfinaltime`
2. `switch VAR_RESULT`
3. `case 0, TrainerTower_Roof_EventScript_NewRecord`
4. `case 1, TrainerTower_Roof_EventScript_NoNewRecord`
5. `case 2, TrainerTower_Roof_EventScript_OwnerEnd`
6. Suite directe → `TrainerTower_Roof_EventScript_NewRecord`

**[TrainerTower_Roof_EventScript_NewRecord](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainer_tower.inc#L307)**

1. Texte · `TrainerTower_Roof_Text_DoneItInRecordTime`<br>Oh!<br>Stupendous!<br><br>It's marvelous how you've come up<br>here so quickly.<br><br>The fact is, you've done it in<br>record time…<br><br>I'll have your record posted at<br>the reception counter.
2. Rejoindre · `TrainerTower_Roof_EventScript_OwnerEnd`

**[TrainerTower_Roof_EventScript_NoNewRecord](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainer_tower.inc#L311)**

1. Texte · `TrainerTower_Roof_Text_TookSweetTimeGettingHere`<br>You seem to have taken your sweet<br>time getting here…
2. Suite directe → `TrainerTower_Roof_EventScript_OwnerEnd`

**[TrainerTower_Roof_EventScript_OwnerEnd](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainer_tower.inc#L313)**

1. Texte · `TrainerTower_Roof_Text_IdLikeToSeeBetterTime`<br>What I would like to see is a<br>better time out of you…<br><br>I'm counting on you.<br><br>Until then, farewell…

**[TrainerTower_EventScript_ShowTime](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainer_tower.inc#L318)**

1. `ttower_gettime`
2. Texte · `TrainerTower_Text_XMinYZSec`<br>{STR_VAR_1} min. {STR_VAR_2}.{STR_VAR_3} sec.

**[TrainerTower_EventScript_SingleBattleTrigger](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainer_tower.inc#L328)**

1. Rejoindre · `TrainerTower_EventScript_TriggerBattle`

**[TrainerTower_EventScript_DoubleBattleTriggerTop](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainer_tower.inc#L331)**

1. État · `VAR_TEMP_3, 0`
2. `ttower_checkdoubles`
3. `goto_if_ne VAR_RESULT, PLAYER_HAS_TWO_USABLE_MONS, TrainerTower_EventScript_IneligibleForDoubleBattle`
4. `ttower_encountermusic`
5. **TOWER_TRAINER_DOUBLES1** · !
6. Attendre la fin des mouvements
7. **TOWER_TRAINER_DOUBLES1** · pause 16 ×3
8. Rejoindre · `TrainerTower_EventScript_TriggerDoubleBattle`

**[TrainerTower_EventScript_DoubleBattleTriggerBottom](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainer_tower.inc#L341)**

1. État · `VAR_TEMP_3, 1`
2. `ttower_checkdoubles`
3. `goto_if_ne VAR_RESULT, PLAYER_HAS_TWO_USABLE_MONS, TrainerTower_EventScript_IneligibleForDoubleBattle`
4. `ttower_encountermusic`
5. **TOWER_TRAINER_DOUBLES2** · !
6. Attendre la fin des mouvements
7. **TOWER_TRAINER_DOUBLES2** · pause 16 ×3
8. Suite directe → `TrainerTower_EventScript_TriggerDoubleBattle`

**[TrainerTower_EventScript_TriggerDoubleBattle](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainer_tower.inc#L349)**

1. Attendre la fin des mouvements
2. État · `DISABLE_DOUBLES_TRIGGER, TRUE`
3. Rejoindre · `TrainerTower_EventScript_TriggerBattle`

**[TrainerTower_EventScript_IneligibleForDoubleBattle](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/trainer_tower.inc#L354)**

1. `playse SE_DING_DONG`
2. Texte · `NeedTwoMonsForDouble`<br>This is a two-on-two battle.<br><br>You may not battle unless you have<br>at least two POKéMON.
3. Fermer la boîte
4. **PLAYER** · ←
5. Attendre la fin des mouvements

**Textes locaux sans appel direct dans les blocs ci-dessus**

- `HereAreTheResults`<br>せいせきひょうです

## TrainerTower_7F

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_7F/map.json)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 9, 7 | `TRAINER_TOWER_DUDE` | `FACE_DOWN` | `TrainerTower_EventScript_Owner` | `FLAG_TEMP_6` |
| 10, 10 | `TOWER_TRAINER_DOUBLES1` | `FACE_DOWN` | `TrainerTower_EventScript_DoublesTrainer1` | `FLAG_TEMP_2` |
| 15, 13 | `TOWER_TRAINER_SINGLES` | `FACE_LEFT` | `TrainerTower_EventScript_SinglesTrainer` | `FLAG_TEMP_3` |
| 10, 16 | `TOWER_TRAINER_KNOCKOUT` | `FACE_UP` | `TrainerTower_EventScript_KnockoutTrainer` | `FLAG_TEMP_4` |
| 11, 10 | `TOWER_TRAINER_DOUBLES2` | `FACE_DOWN` | `TrainerTower_EventScript_DoublesTrainer2` | `FLAG_TEMP_5` |
| 10, 13 | `trigger` | `—` | `TrainerTower_EventScript_SingleBattleTrigger` | `VAR_TEMP_E = 0` |
| 9, 12 | `trigger` | `—` | `TrainerTower_EventScript_DoubleBattleTriggerTop` | `VAR_TEMP_F = 0` |
| 9, 13 | `trigger` | `—` | `TrainerTower_EventScript_DoubleBattleTriggerBottom` | `VAR_TEMP_F = 0` |

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_7F/scripts.inc#L1)**

1. `map_script MAP_SCRIPT_ON_RESUME, TrainerTower_OnResume`
2. `map_script MAP_SCRIPT_ON_TRANSITION, TrainerTower_OnTransition`
3. `map_script MAP_SCRIPT_ON_FRAME_TABLE, TrainerTower_OnFrame`

**[DoublesTrainer1](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_7F/scripts.inc#L9)**

1. Appeler · `TrainerTower_EventScript_SpeakToDoublesTrainer1`

**[SinglesTrainer](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_7F/scripts.inc#L13)**

1. Appeler · `TrainerTower_EventScript_SpeakToSinglesTrainer`

**[KnockoutTrainer](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_7F/scripts.inc#L17)**

1. Appeler · `TrainerTower_EventScript_SpeakToKnockoutTrainer`

**[DoublesTrainer2](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_7F/scripts.inc#L21)**

1. Appeler · `TrainerTower_EventScript_SpeakToDoublesTrainer2`

**[Owner](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_7F/scripts.inc#L25)**

1. Appeler · `TrainerTower_EventScript_SpeakToOwner`

## TrainerTower_Elevator

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_Elevator/map.json)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 0, 2 | `sign` | `—` | `FloorSelect` | `—` |

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_Elevator/scripts.inc#L1)**

1. `map_script MAP_SCRIPT_ON_RESUME, TrainerTower_OnResume`
2. `map_script MAP_SCRIPT_ON_FRAME_TABLE, TrainerTower_OnFrame`

**[FloorSelect](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_Elevator/scripts.inc#L6)**

1. État · `VAR_0x8004, 6`
2. `call_if_unset FLAG_TEMP_2, EventScript_GetElevatorFloor`
3. `copyvar VAR_0x8005, VAR_ELEVATOR_FLOOR`
4. `special DrawElevatorCurrentFloorWindow`
5. `message Text_WantWhichFloor`
6. État · `VAR_0x8004, 6`
7. `specialvar VAR_RESULT, InitElevatorFloorSelectMenuPos`
8. `switch VAR_RESULT`
9. `case 0, FloorSelectFromRoof`
10. `case 1, FloorSelectFromLobby`

**[FloorSelectFromRoof](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_Elevator/scripts.inc#L21)**

1. `multichoicedefault 0, 0, MULTICHOICE_ROOFTOP_B1F, 0, FALSE`
2. Rejoindre · `ChooseFloor`

**[FloorSelectFromLobby](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_Elevator/scripts.inc#L26)**

1. `multichoicedefault 0, 0, MULTICHOICE_ROOFTOP_B1F, 1, FALSE`
2. Rejoindre · `ChooseFloor`

**[ChooseFloor](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_Elevator/scripts.inc#L31)**

1. `switch VAR_RESULT`
2. `case 0, SelectRoof`
3. `case 1, SelectLobby`
4. `case 2, CloseFloorSelect`
5. `case SCR_MENU_CANCEL, CloseFloorSelect`

**[SelectLobby](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_Elevator/scripts.inc#L39)**

1. État · `VAR_0x8006, 3`
2. `setdynamicwarp MAP_TRAINER_TOWER_LOBBY, 17, 8`
3. `goto_if_eq VAR_ELEVATOR_FLOOR, 3, CloseFloorSelect`
4. Appeler · `MoveElevator`
5. État · `VAR_ELEVATOR_FLOOR, 3`
6. `special CloseElevatorCurrentFloorWindow`
7. Pause · `25`
8. **PLAYER** · pivot ↓ · pause 16 · ↓ · → ×2 · ↓
9. Attendre la fin des mouvements
10. Transfert · `MAP_TRAINER_TOWER_LOBBY, 17, 8`

**[SelectRoof](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_Elevator/scripts.inc#L54)**

1. Rejoindre · `CloseFloorSelect`

**[CloseFloorSelect](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_Elevator/scripts.inc#L58)**

1. `special CloseElevatorCurrentFloorWindow`

**[MoveElevator](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_Elevator/scripts.inc#L63)**

1. `special CloseElevatorCurrentFloorWindow`
2. Fermer la boîte
3. `special AnimateElevator`
4. Activer · `FLAG_TEMP_2`

## TrainerTower_4F

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_4F/map.json)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 9, 7 | `TRAINER_TOWER_DUDE` | `FACE_DOWN` | `TrainerTower_EventScript_Owner` | `FLAG_TEMP_6` |
| 10, 10 | `TOWER_TRAINER_DOUBLES1` | `FACE_DOWN` | `TrainerTower_EventScript_DoublesTrainer1` | `FLAG_TEMP_2` |
| 15, 13 | `TOWER_TRAINER_SINGLES` | `FACE_LEFT` | `TrainerTower_EventScript_SinglesTrainer` | `FLAG_TEMP_3` |
| 10, 16 | `TOWER_TRAINER_KNOCKOUT` | `FACE_UP` | `TrainerTower_EventScript_KnockoutTrainer` | `FLAG_TEMP_4` |
| 11, 10 | `TOWER_TRAINER_DOUBLES2` | `FACE_DOWN` | `TrainerTower_EventScript_DoublesTrainer2` | `FLAG_TEMP_5` |
| 10, 13 | `trigger` | `—` | `TrainerTower_EventScript_SingleBattleTrigger` | `VAR_TEMP_E = 0` |
| 9, 12 | `trigger` | `—` | `TrainerTower_EventScript_DoubleBattleTriggerTop` | `VAR_TEMP_F = 0` |
| 9, 13 | `trigger` | `—` | `TrainerTower_EventScript_DoubleBattleTriggerBottom` | `VAR_TEMP_F = 0` |

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_4F/scripts.inc#L1)**

1. `map_script MAP_SCRIPT_ON_RESUME, TrainerTower_OnResume`
2. `map_script MAP_SCRIPT_ON_TRANSITION, TrainerTower_OnTransition`
3. `map_script MAP_SCRIPT_ON_FRAME_TABLE, TrainerTower_OnFrame`

**[DoublesTrainer1](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_4F/scripts.inc#L9)**

1. Appeler · `TrainerTower_EventScript_SpeakToDoublesTrainer1`

**[SinglesTrainer](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_4F/scripts.inc#L13)**

1. Appeler · `TrainerTower_EventScript_SpeakToSinglesTrainer`

**[KnockoutTrainer](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_4F/scripts.inc#L17)**

1. Appeler · `TrainerTower_EventScript_SpeakToKnockoutTrainer`

**[DoublesTrainer2](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_4F/scripts.inc#L21)**

1. Appeler · `TrainerTower_EventScript_SpeakToDoublesTrainer2`

**[Owner](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_4F/scripts.inc#L25)**

1. Appeler · `TrainerTower_EventScript_SpeakToOwner`

## TrainerTower_5F

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_5F/map.json)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 9, 7 | `TRAINER_TOWER_DUDE` | `FACE_DOWN` | `TrainerTower_EventScript_Owner` | `FLAG_TEMP_6` |
| 10, 10 | `TOWER_TRAINER_DOUBLES1` | `FACE_DOWN` | `TrainerTower_EventScript_DoublesTrainer1` | `FLAG_TEMP_2` |
| 15, 13 | `TOWER_TRAINER_SINGLES` | `FACE_LEFT` | `TrainerTower_EventScript_SinglesTrainer` | `FLAG_TEMP_3` |
| 10, 16 | `TOWER_TRAINER_KNOCKOUT` | `FACE_UP` | `TrainerTower_EventScript_KnockoutTrainer` | `FLAG_TEMP_4` |
| 11, 10 | `TOWER_TRAINER_DOUBLES2` | `FACE_DOWN` | `TrainerTower_EventScript_DoublesTrainer2` | `FLAG_TEMP_5` |
| 10, 13 | `trigger` | `—` | `TrainerTower_EventScript_SingleBattleTrigger` | `VAR_TEMP_E = 0` |
| 9, 12 | `trigger` | `—` | `TrainerTower_EventScript_DoubleBattleTriggerTop` | `VAR_TEMP_F = 0` |
| 9, 13 | `trigger` | `—` | `TrainerTower_EventScript_DoubleBattleTriggerBottom` | `VAR_TEMP_F = 0` |

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_5F/scripts.inc#L1)**

1. `map_script MAP_SCRIPT_ON_RESUME, TrainerTower_OnResume`
2. `map_script MAP_SCRIPT_ON_TRANSITION, TrainerTower_OnTransition`
3. `map_script MAP_SCRIPT_ON_FRAME_TABLE, TrainerTower_OnFrame`

**[DoublesTrainer1](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_5F/scripts.inc#L9)**

1. Appeler · `TrainerTower_EventScript_SpeakToDoublesTrainer1`

**[SinglesTrainer](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_5F/scripts.inc#L13)**

1. Appeler · `TrainerTower_EventScript_SpeakToSinglesTrainer`

**[KnockoutTrainer](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_5F/scripts.inc#L17)**

1. Appeler · `TrainerTower_EventScript_SpeakToKnockoutTrainer`

**[DoublesTrainer2](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_5F/scripts.inc#L21)**

1. Appeler · `TrainerTower_EventScript_SpeakToDoublesTrainer2`

**[Owner](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_5F/scripts.inc#L25)**

1. Appeler · `TrainerTower_EventScript_SpeakToOwner`

## TrainerTower_6F

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_6F/map.json)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 9, 7 | `TRAINER_TOWER_DUDE` | `FACE_DOWN` | `TrainerTower_EventScript_Owner` | `FLAG_TEMP_6` |
| 10, 10 | `TOWER_TRAINER_DOUBLES1` | `FACE_DOWN` | `TrainerTower_EventScript_DoublesTrainer1` | `FLAG_TEMP_2` |
| 15, 13 | `TOWER_TRAINER_SINGLES` | `FACE_LEFT` | `TrainerTower_EventScript_SinglesTrainer` | `FLAG_TEMP_3` |
| 10, 16 | `TOWER_TRAINER_KNOCKOUT` | `FACE_UP` | `TrainerTower_EventScript_KnockoutTrainer` | `FLAG_TEMP_4` |
| 11, 10 | `TOWER_TRAINER_DOUBLES2` | `FACE_DOWN` | `TrainerTower_EventScript_DoublesTrainer2` | `FLAG_TEMP_5` |
| 10, 13 | `trigger` | `—` | `TrainerTower_EventScript_SingleBattleTrigger` | `VAR_TEMP_E = 0` |
| 9, 12 | `trigger` | `—` | `TrainerTower_EventScript_DoubleBattleTriggerTop` | `VAR_TEMP_F = 0` |
| 9, 13 | `trigger` | `—` | `TrainerTower_EventScript_DoubleBattleTriggerBottom` | `VAR_TEMP_F = 0` |

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_6F/scripts.inc#L1)**

1. `map_script MAP_SCRIPT_ON_RESUME, TrainerTower_OnResume`
2. `map_script MAP_SCRIPT_ON_TRANSITION, TrainerTower_OnTransition`
3. `map_script MAP_SCRIPT_ON_FRAME_TABLE, TrainerTower_OnFrame`

**[DoublesTrainer1](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_6F/scripts.inc#L9)**

1. Appeler · `TrainerTower_EventScript_SpeakToDoublesTrainer1`

**[SinglesTrainer](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_6F/scripts.inc#L13)**

1. Appeler · `TrainerTower_EventScript_SpeakToSinglesTrainer`

**[KnockoutTrainer](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_6F/scripts.inc#L17)**

1. Appeler · `TrainerTower_EventScript_SpeakToKnockoutTrainer`

**[DoublesTrainer2](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_6F/scripts.inc#L21)**

1. Appeler · `TrainerTower_EventScript_SpeakToDoublesTrainer2`

**[Owner](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_6F/scripts.inc#L25)**

1. Appeler · `TrainerTower_EventScript_SpeakToOwner`

## TrainerTower_8F

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_8F/map.json)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 9, 7 | `TRAINER_TOWER_DUDE` | `FACE_DOWN` | `TrainerTower_EventScript_Owner` | `FLAG_TEMP_6` |
| 10, 10 | `TOWER_TRAINER_DOUBLES1` | `FACE_DOWN` | `TrainerTower_EventScript_DoublesTrainer1` | `FLAG_TEMP_2` |
| 15, 13 | `TOWER_TRAINER_SINGLES` | `FACE_LEFT` | `TrainerTower_EventScript_SinglesTrainer` | `FLAG_TEMP_3` |
| 10, 16 | `TOWER_TRAINER_KNOCKOUT` | `FACE_UP` | `TrainerTower_EventScript_KnockoutTrainer` | `FLAG_TEMP_4` |
| 11, 10 | `TOWER_TRAINER_DOUBLES2` | `FACE_DOWN` | `TrainerTower_EventScript_DoublesTrainer2` | `FLAG_TEMP_5` |
| 10, 13 | `trigger` | `—` | `TrainerTower_EventScript_SingleBattleTrigger` | `VAR_TEMP_E = 0` |
| 9, 12 | `trigger` | `—` | `TrainerTower_EventScript_DoubleBattleTriggerTop` | `VAR_TEMP_F = 0` |
| 9, 13 | `trigger` | `—` | `TrainerTower_EventScript_DoubleBattleTriggerBottom` | `VAR_TEMP_F = 0` |

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_8F/scripts.inc#L1)**

1. `map_script MAP_SCRIPT_ON_RESUME, TrainerTower_OnResume`
2. `map_script MAP_SCRIPT_ON_TRANSITION, TrainerTower_OnTransition`
3. `map_script MAP_SCRIPT_ON_FRAME_TABLE, TrainerTower_OnFrame`

**[DoublesTrainer1](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_8F/scripts.inc#L9)**

1. Appeler · `TrainerTower_EventScript_SpeakToDoublesTrainer1`

**[SinglesTrainer](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_8F/scripts.inc#L13)**

1. Appeler · `TrainerTower_EventScript_SpeakToSinglesTrainer`

**[KnockoutTrainer](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_8F/scripts.inc#L17)**

1. Appeler · `TrainerTower_EventScript_SpeakToKnockoutTrainer`

**[DoublesTrainer2](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_8F/scripts.inc#L21)**

1. Appeler · `TrainerTower_EventScript_SpeakToDoublesTrainer2`

**[Owner](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_8F/scripts.inc#L25)**

1. Appeler · `TrainerTower_EventScript_SpeakToOwner`

## TrainerTower_2F

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_2F/map.json)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 9, 7 | `TRAINER_TOWER_DUDE` | `FACE_DOWN` | `TrainerTower_EventScript_Owner` | `FLAG_TEMP_6` |
| 10, 10 | `TOWER_TRAINER_DOUBLES1` | `FACE_DOWN` | `TrainerTower_EventScript_DoublesTrainer1` | `FLAG_TEMP_2` |
| 15, 13 | `TOWER_TRAINER_SINGLES` | `FACE_LEFT` | `TrainerTower_EventScript_SinglesTrainer` | `FLAG_TEMP_3` |
| 10, 16 | `TOWER_TRAINER_KNOCKOUT` | `FACE_UP` | `TrainerTower_EventScript_KnockoutTrainer` | `FLAG_TEMP_4` |
| 11, 10 | `TOWER_TRAINER_DOUBLES2` | `FACE_DOWN` | `TrainerTower_EventScript_DoublesTrainer2` | `FLAG_TEMP_5` |
| 10, 13 | `trigger` | `—` | `TrainerTower_EventScript_SingleBattleTrigger` | `VAR_TEMP_E = 0` |
| 9, 12 | `trigger` | `—` | `TrainerTower_EventScript_DoubleBattleTriggerTop` | `VAR_TEMP_F = 0` |
| 9, 13 | `trigger` | `—` | `TrainerTower_EventScript_DoubleBattleTriggerBottom` | `VAR_TEMP_F = 0` |

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_2F/scripts.inc#L1)**

1. `map_script MAP_SCRIPT_ON_RESUME, TrainerTower_OnResume`
2. `map_script MAP_SCRIPT_ON_TRANSITION, TrainerTower_OnTransition`
3. `map_script MAP_SCRIPT_ON_FRAME_TABLE, TrainerTower_OnFrame`

**[DoublesTrainer1](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_2F/scripts.inc#L9)**

1. Appeler · `TrainerTower_EventScript_SpeakToDoublesTrainer1`

**[SinglesTrainer](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_2F/scripts.inc#L13)**

1. Appeler · `TrainerTower_EventScript_SpeakToSinglesTrainer`

**[KnockoutTrainer](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_2F/scripts.inc#L17)**

1. Appeler · `TrainerTower_EventScript_SpeakToKnockoutTrainer`

**[DoublesTrainer2](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_2F/scripts.inc#L21)**

1. Appeler · `TrainerTower_EventScript_SpeakToDoublesTrainer2`

**[Owner](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_2F/scripts.inc#L25)**

1. Appeler · `TrainerTower_EventScript_SpeakToOwner`

## TrainerTower_1F

[Index](#index) · [Placements](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_1F/map.json)

| X, Y | Acteur ou case | Mouvement initial | Entrée | Masquage ou condition |
|---|---|---|---|---|
| 9, 7 | `TRAINER_TOWER_DUDE` | `FACE_DOWN` | `0x0` | `FLAG_TEMP_6` |
| 11, 10 | `TOWER_TRAINER_DOUBLES1` | `FACE_DOWN` | `TrainerTower_EventScript_DoublesTrainer1` | `FLAG_TEMP_2` |
| 15, 13 | `TOWER_TRAINER_SINGLES` | `FACE_LEFT` | `TrainerTower_EventScript_SinglesTrainer` | `FLAG_TEMP_3` |
| 10, 16 | `TOWER_TRAINER_KNOCKOUT` | `FACE_UP` | `TrainerTower_EventScript_KnockoutTrainer` | `FLAG_TEMP_4` |
| 10, 10 | `TOWER_TRAINER_DOUBLES2` | `FACE_DOWN` | `TrainerTower_EventScript_DoublesTrainer2` | `FLAG_TEMP_5` |
| 10, 13 | `trigger` | `—` | `TrainerTower_EventScript_SingleBattleTrigger` | `VAR_TEMP_E = 0` |
| 9, 12 | `trigger` | `—` | `TrainerTower_EventScript_DoubleBattleTriggerTop` | `VAR_TEMP_F = 0` |
| 9, 13 | `trigger` | `—` | `TrainerTower_EventScript_DoubleBattleTriggerBottom` | `VAR_TEMP_F = 0` |

**[MapScripts](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_1F/scripts.inc#L1)**

1. `map_script MAP_SCRIPT_ON_RESUME, TrainerTower_OnResume`
2. `map_script MAP_SCRIPT_ON_TRANSITION, TrainerTower_OnTransition`
3. `map_script MAP_SCRIPT_ON_FRAME_TABLE, TrainerTower_OnFrame`

**[TrainerTower_EventScript_DoublesTrainer1](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_1F/scripts.inc#L9)**

1. Appeler · `TrainerTower_EventScript_SpeakToDoublesTrainer1`

**[TrainerTower_EventScript_SinglesTrainer](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_1F/scripts.inc#L13)**

1. Appeler · `TrainerTower_EventScript_SpeakToSinglesTrainer`

**[TrainerTower_EventScript_KnockoutTrainer](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_1F/scripts.inc#L17)**

1. Appeler · `TrainerTower_EventScript_SpeakToKnockoutTrainer`

**[TrainerTower_EventScript_DoublesTrainer2](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_1F/scripts.inc#L21)**

1. Appeler · `TrainerTower_EventScript_SpeakToDoublesTrainer2`

**[TrainerTower_EventScript_Owner](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/TrainerTower_1F/scripts.inc#L25)**

1. Appeler · `TrainerTower_EventScript_SpeakToOwner`
