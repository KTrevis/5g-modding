# L’Océane · Du billet à Coupe

[Carmin sur Mer](carmin.md) · [Scènes Lua](../mods/kanto/ship.lua) · [Sauvegarde](../mods/kanto/ship_fields.lua) · [Tests](../mods/kanto/tests/ship.lua)

## Embarquement

- [Carmin](../maps/plans/carmin.json) et le [port](../maps/plans/oceane-harbor.json) partagent la matrice 281. Le pont relie à pied la ville (545) au port (650), dont l’origine est (96, 288). Le contrôle se fait vers le sud en (137 à 139, 297), au-delà de la pergola. L’agent en uniforme 75 occupe la gauche. Les deux autres voies restent bloquées sans le billet 629 avant le départ du navire. Après son départ, le quai reste ouvert pour le ferry des îles Sevii à l’est.
- Le contrôle utilise le billet remis par [Léo](cap-azuria.md). Le présenter ne le consomme pas. Sans billet, le joueur recule. Avec le billet, il peut rejoindre le [quai](../maps/plans/oceane-harbor.json) puis la [coursive 1F](../maps/plans/oceane-1f-corridor.json) par (138, 315). Le retour sur le quai avant le don de Coupe laisse l’accès libre.
- Références de la fiche [VermilionCity](cartes/VermilionCity.md) dans `scripts/VermilionCity.asm` et `text/VermilionCity.asm`, labels `_VermilionCitySailor1FlashedTicketText` et `_VermilionCitySailor1ShipSetSailText`. Les dialogues du mod sont adaptés en anglais.

## Combats facultatifs

- [Équipage et passagers](../mods/kanto/ship_crew.lua) — 4 combats au 1F, 4 au 2F, 6 au sous-sol et 2 sur le pont. Blue est le dix-septième adversaire.
- Les espèces et niveaux suivent les groupes de `data/trainers/parties.asm` et les objets de `SSAnne1FRooms`, `SSAnne2FRooms`, `SSAnneB1FRooms` et `SSAnneBow`. Les noms, les capacités et les dialogues sont adaptés. Les marins utilisent la tenue de l’ouvrier de Carmin.
- Chaque victoire active un champ indépendant de `shipTrainer1` à `shipTrainer16`. La défaite autorise une revanche. Aucun combat de cabine ne conditionne le don de Coupe.
- Le test Lua vérifie les 16 équipes, les lignes de vue et la persistance. Eidos a confirmé les 16 placements par téléportation dans les dix zones et le combat de la première cabine.

## Rival et capitaine

- Sur la [coursive 2F](../maps/plans/oceane-2f-corridor.json) en zone 666, les trois colonnes praticables 32 à 34 déclenchent le rival en z = 9. Il vient de (33, 5), se place face au joueur, puis repart par la coursive si le joueur gagne. Seule la victoire du joueur enregistre `beatShipRival`. En cas de défaite, le duel reste disponible au retour.
- Roucoups 19, Rattatac 16 et Kadabra 18 précèdent Reptincel, Carabaffe ou Herbizarre 20 selon `starterChoice1g`. Si le choix manque sur une ancienne partie, une question le rétablit. Le rival conserve son nom et ses graphismes du mod. Voir [SSAnne2F](cartes/SSAnne2F.md), `SSAnne2FDefaultScript`, `_SSAnne2FRivalText` et `_SSAnne2FRivalCutMasterText`.
- Dans le [bureau](../maps/plans/oceane-captains-office.json), le capitaine utilise le sprite HGSS 119 en (6, 5). `helpedCaptain` mémorise le soin. `gotHM01` n’est acquis qu’avec la CS01 native 420 dans le sac. En cas de manque de place, reparler au capitaine suffit. Voir [SSAnneCaptainsRoom](cartes/SSAnneCaptainsRoom.md), `SSAnneCaptainsRoomCaptainText`, `_SSAnneCaptainsRoomCaptainHM01NoRoomText` et `_SSAnneCaptainsRoomCaptainReceivedHM01Text`.

## Départ et contrôles

- Après le don de Coupe, la sortie de la coursive (651) vers le port (650) lance le départ. Le joueur se retourne sur le quai. La caméra suit le départ de l’Océane vers le large, puis revient au joueur. Il remonte à pied jusqu’en (138, 296), où le joueur reprend la main.
- Au retour au port, `shipLeft` ferme la passerelle en (138, 314) et retire le navire du quai ouest. Le ferry des îles Sevii reste à quai. Voir [VermilionDock](cartes/VermilionDock.md) et `VermilionDockSSAnneLeavesScript`.
- Si le joueur ne quitte pas la passerelle ou si sa fermeture échoue après 30 essais, le bateau reste à quai. Le joueur peut remonter puis ressortir. Après le départ, il peut rejoindre Carmin à pied si l’escorte échoue.
- `lua mods/kanto/tests/ship.lua` simule les trois voies, le billet non consommé, les trois partenaires, la défaite puis la revanche, le sac plein, le don unique, les deux sorties et le rechargement après le départ.
- Dans Eidos, les captures partent de copies de sauvegarde placées devant chaque scène. Elles montrent le refus, la traversée jusqu’à la coursive, le débarquement anticipé, le duel central, le don, le retour automatique puis l’accès fermé. Le combat est accéléré avec un Pikachu de niveau 60. Les deux voies latérales ont été contrôlées jusqu’au début du duel. Le parcours continu entre les étages et les variantes de défaite et de sac plein restent à vérifier en jeu.
