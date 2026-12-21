# L’Océane · Du billet à Coupe

[Carmin sur Mer](carmin.md) · [Scènes Lua](../mods/kanto/ship.lua) · [Sauvegarde](../mods/kanto/ship_fields.lua) · [Tests](../mods/kanto/tests/ship.lua)

## Embarquement

- Le [ponton de Carmin](../maps/plans/carmin.json) appartient à la zone 545. Son origine dans la matrice 281 est (96, 256). Le contrôle se fait vers le sud en (137 à 139, 297), au-delà de la pergola. L’agent en uniforme 75 occupe la gauche. Les deux autres voies restent bloquées sans le billet 629 avant le départ du navire. Après son départ, le quai reste ouvert pour le ferry des îles Sevii à l’est.
- Le contrôle utilise le billet remis par [Léo](cap-azuria.md). Le présenter ne le consomme pas. Sans billet, le joueur recule. Avec le billet, il peut rejoindre le [quai](../maps/plans/oceane-harbor.json) puis la [coursive 1F](../maps/plans/oceane-1f-corridor.json) par (32, 15). Le retour sur le quai avant le don de Coupe laisse l’accès libre.
- Références de la fiche [VermilionCity](cartes/VermilionCity.md) dans `scripts/VermilionCity.asm` et `text/VermilionCity.asm`, labels `_VermilionCitySailor1FlashedTicketText` et `_VermilionCitySailor1ShipSetSailText`. Les dialogues du mod sont adaptés en anglais.

## Rival et capitaine

- Sur la [coursive 2F](../maps/plans/oceane-2f-corridor.json) en zone 666, les trois colonnes praticables 32 à 34 déclenchent le rival en z = 9. Il vient de (33, 5), se place face au joueur, puis repart par la coursive si le joueur gagne. Seule la victoire du joueur enregistre `beatShipRival`. En cas de défaite, le duel reste disponible au retour.
- Roucoups 19, Rattatac 16 et Kadabra 18 précèdent Reptincel, Carabaffe ou Herbizarre 20 selon `starterChoice1g`. Si le choix manque sur une ancienne partie, une question le rétablit. Le rival conserve son nom et ses graphismes du mod. Voir [SSAnne2F](cartes/SSAnne2F.md), `SSAnne2FDefaultScript`, `_SSAnne2FRivalText` et `_SSAnne2FRivalCutMasterText`.
- Dans le [bureau](../maps/plans/oceane-captains-office.json), le capitaine utilise le sprite HGSS 119 en (6, 5). `helpedCaptain` mémorise le soin. `gotHM01` n’est acquis qu’avec la CS01 native 420 dans le sac. En cas de manque de place, reparler au capitaine suffit. Voir [SSAnneCaptainsRoom](cartes/SSAnneCaptainsRoom.md), `SSAnneCaptainsRoomCaptainText`, `_SSAnneCaptainsRoomCaptainHM01NoRoomText` et `_SSAnneCaptainsRoomCaptainReceivedHM01Text`.

## Départ et contrôles

- L’équipage attend que le joueur ait quitté la passerelle et que sa fermeture soit confirmée avant de lever l’ancre. Une interruption avant cette étape laisse le bateau accessible. Après le départ, si la marche ou le transfert échoue, le joueur peut rejoindre les trois sorties du nord à pied. Le [test Lua](../mods/kanto/tests/ship.lua) simule séparément les quatre échecs et le rechargement.
- [Retour automatique](../build-atlas/vague-dette/scenes/ship.mp4) et [sortie à pied](../build-atlas/vague-dette/scenes/quai.mp4) en écran unique, sans son, à vitesse réelle. Chaque prise utilise une copie de la démo avec le billet et le don de Coupe préparés. La seconde refuse les demandes de transfert du script. Le passage natif mène bien à Carmin.

- Le passage de la zone 651 à 650 après le don lance le départ. Le joueur remonte le quai, `shipLeft` ferme la passerelle en (32, 14) et le moteur ramène le joueur à Carmin. Le navire est un décor fixe dans le plan actuel. Le départ est raconté lorsque le bateau sort du champ. Voir [VermilionDock](cartes/VermilionDock.md) et `VermilionDockSSAnneLeavesScript`.
- `lua mods/kanto/tests/ship.lua` simule les trois voies, le billet non consommé, les trois partenaires, la défaite puis la revanche, le sac plein, le don unique, les deux sorties et le rechargement après le départ.
- Dans Eidos, les captures partent de copies de sauvegarde placées devant chaque scène. Elles montrent le refus, la traversée jusqu’à la coursive, le débarquement anticipé, le duel central, le don, le retour automatique puis l’accès fermé. Le combat est accéléré avec un Pikachu de niveau 60. Les deux voies latérales ont été contrôlées jusqu’au début du duel. Le parcours continu entre les étages et les variantes de défaite et de sac plein restent à vérifier en jeu.
