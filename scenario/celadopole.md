# Céladopole · Celadon City

Depuis Lavanville, prendre le [souterrain des Routes 8 et 7](passages.md). La ville donne accès à trois objectifs indépendants — l’arène, les boissons pour les gardes et la recherche du Scope Sylphe.

## Casino et repaire Rocket

1. **Casino** — Dans `scripts/GameCorner.asm`, vaincre le garde libère l’affiche. L’examiner déclenche `GameCornerPosterText`, pose `EVENT_FOUND_ROCKET_HIDEOUT` et révèle l’escalier. Le porte-jetons sert au jeu. L’ouverture du repaire ne le teste pas.
2. **Escaliers** — Descendre du SS1 au SS2, franchir les tapis du SS3 et atteindre l’ouest du SS4. Après le combat, reparler au troisième sbire. Dans `scripts/RocketHideoutB4F.asm`, `RocketHideoutB4FRocket3AfterBattleText` pose `EVENT_ROCKET_DROPPED_LIFT_KEY` et fait apparaître la clé au sol. Il faut encore la ramasser.
3. **Ascenseur** — Revenir au SS2. `scripts/RocketHideoutElevator.asm` vérifie la présence de `LIFT_KEY` et dessert les SS1, SS2 et SS4. Le SS4 côté est mène aux deux gardes. La porte s’ouvre quand les événements `EVENT_BEAT_ROCKET_HIDEOUT_4_TRAINER_0` et `EVENT_BEAT_ROCKET_HIDEOUT_4_TRAINER_1` sont tous deux actifs.
4. **Giovanni** — Première équipe de `GiovanniData` dans `data/trainers/parties.asm` — Onix 25, Rhyhorn 24, Kangaskhan 29. En cas de défaite du joueur, le chef reste. Après la victoire, `RocketHideoutB4FBeatGiovanniScript` pose `EVENT_BEAT_ROCKET_HIDEOUT_GIOVANNI`, masque Giovanni et révèle le Scope.
5. **Retour** — Ramasser `SILPH_SCOPE` avant de repartir pour la [Tour Pokémon](lavanville.md). Les deux objets du SS4 ont chacun leur emplacement dans `data/maps/objects/RocketHideoutB4F.asm`.

**Anglais** — `text/GameCorner.asm` → [`_GameCornerRocketImGuardingThisPosterText`](cartes/GameCorner.md#gamecornerrocketimguardingthispostertext), [`_GameCornerPosterSwitchBehindPosterText`](cartes/GameCorner.md#gamecornerposterswitchbehindpostertext). Dans `text/RocketHideoutB4F.asm` → [`_RocketHideoutB4FRocket3AfterBattleText`](cartes/RocketHideoutB4F.md#rockethideoutb4frocket3afterbattletext), [`_RocketHideoutB4FGiovanniHopeWeMeetAgainText`](cartes/RocketHideoutB4F.md#rockethideoutb4fgiovannihopewemeetagaintext).

## Arène et récompenses annexes

- **Arène** — Franchir l’arbre avec Coupe. `ErikaData` réunit Victreebel 29, Tangela 24 et Vileplume 29. Dans `scripts/CeladonGym.asm`, `EVENT_BEAT_ERIKA` valide la victoire et `EVENT_GOT_TM21` le don effectif. Le badge autorise Force hors combat. Anglais dans `text/CeladonGym.asm` → [`_CeladonGymErikaReceivedRainbowBadgeText`](cartes/CeladonGym.md#celadongymerikareceivedrainbowbadgetext).
- **Magasin** — `scripts/CeladonMart3F.asm` prévoit la CT18. Sur le toit, `scripts/CeladonMartRoof.asm` échange séparément eau, soda et limonade contre les CT13, CT48 et CT49. Ces dons sont indépendants du paiement des gardes.
- **Résidence** — Entrer par l’arrière et atteindre la chambre du toit. Dans `scripts/CeladonMansionRoofHouse.asm`, la capsule disparaît après réception réussie d’Eevee au niveau 25.
- **Restaurant** — Dans `scripts/CeladonDiner.asm`, `EVENT_GOT_COIN_CASE` empêche un second don du porte-jetons.

## Cinquième vague dans Eidos

Les [Routes 8 et 7](routes-8-7.md) mènent à la ville. Voir aussi les parcours de [l’arène](arene-celadopole.md) et du [repaire](repaire.md).

Le [script de la ville](../mods/kanto/celadon.lua) utilise les plans existants et des dialogues originaux en anglais. Les coordonnées sont locales aux intérieurs.

| Zone | Interaction | Résultat |
| --- | --- | --- |
| 580 · 2e étage | Parler au joueur en (9, 8) | CT18 Riposte |
| 577 · Toit | Examiner les machines en (12–14, 5) | Eau Fraîche, Soda Cool et Limonade pour 200, 300 et 350 |
| 577 · Toit | Donner une boisson à la fille en (10, 8) | Respectivement CT13 Laser Glace, CT48 Éboulement et CT49 Triplattaque, une fois chacune |
| 591 · Chambre du toit | Examiner la capsule en (5, 6) | Évoli niveau 25 dans l’équipe ou au PC si l’équipe est complète |
| 597 · Restaurant | Parler au client en (10, 7) | Porte-Jetons, sans condition pour l’affiche du casino |

Chaque échange consomme une seule boisson. En cas de sac plein, le distributeur rembourse le joueur et la fille rend la boisson. La capsule reste disponible si le transfert échoue. Les [tests de ville](../mods/kanto/tests/celadon.lua) vérifient ces cas et la sauvegarde. Les prises Eidos commencent dans chaque intérieur sur une copie de profil. Pour le contrôle des gardes, le test achète une autre Eau Fraîche puis déplace le joueur au poste ouest en conservant le sac. Le garde consomme la bouteille et laisse le joueur entrer à Safrania.

Les objets 638 et 639 dupliquent les données de la Clé Sous-Sol et du Passe Bateau (456). Le Scope utilise l’icône du Lentilscope (232). Les CT21, 18, 48 et 49 utilisent les nouveaux objets 640 à 643 et les machines internes 104 à 107. La CT13 et le Porte-Jetons conservent leurs identifiants natifs 340 et 444. Le mod attribue les compatibilités de Méga-Sangsue, Riposte et Éboulement à partir des CT de Noir Lance-Soleil, Casse-Brique et Éboulement. Triplattaque utilise une sélection de 18 espèces dont Porygon. Ces choix de compatibilité sont propres au mod.

**Contrôles 5G** — Le [plan local](../maps/celadopole.md) identifie le casino 584, les sous-sols 586–589 et l’ascenseur 590. Tester l’escalier avant et après l’affiche, le trajet des deux côtés du SS4, les deux ordres de combat des gardes et les dalles d’ascenseur sans clé. Recharger entre apparition et ramassage de chaque objet avec un sac plein puis une place libre.

## Fiches de référence 1G

[CeladonChiefHouse](cartes/CeladonChiefHouse.md) · [CeladonCity](cartes/CeladonCity.md) · [CeladonDiner](cartes/CeladonDiner.md) · [CeladonGym](cartes/CeladonGym.md) · [CeladonHotel](cartes/CeladonHotel.md) · [CeladonMansion1F](cartes/CeladonMansion1F.md) · [CeladonMansion2F](cartes/CeladonMansion2F.md) · [CeladonMansion3F](cartes/CeladonMansion3F.md) · [CeladonMansionRoof](cartes/CeladonMansionRoof.md) · [CeladonMansionRoofHouse](cartes/CeladonMansionRoofHouse.md) · [CeladonMart1F](cartes/CeladonMart1F.md) · [CeladonMart2F](cartes/CeladonMart2F.md) · [CeladonMart3F](cartes/CeladonMart3F.md) · [CeladonMart4F](cartes/CeladonMart4F.md) · [CeladonMart5F](cartes/CeladonMart5F.md) · [CeladonMartElevator](cartes/CeladonMartElevator.md) · [CeladonMartRoof](cartes/CeladonMartRoof.md) · [CeladonPokecenter](cartes/CeladonPokecenter.md) · [GameCorner](cartes/GameCorner.md) · [GameCornerPrizeRoom](cartes/GameCornerPrizeRoom.md) · [RocketHideoutB1F](cartes/RocketHideoutB1F.md) · [RocketHideoutB2F](cartes/RocketHideoutB2F.md) · [RocketHideoutB3F](cartes/RocketHideoutB3F.md) · [RocketHideoutB4F](cartes/RocketHideoutB4F.md) · [RocketHideoutElevator](cartes/RocketHideoutElevator.md)
