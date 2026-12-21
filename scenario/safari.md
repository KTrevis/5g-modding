# Parc Safari et gardien de Parmanie

Le [parcours de Parmanie](parmanie.md) permet de gagner Surf et Force avant ou après le combat contre Koga. Les deux récompenses peuvent être obtenues dans des visites différentes.

## Portique et parcours

- Le gardien du portique 623 propose une entrée pour 500. Il rend la main au sud du comptoir en cas de refus ou de solde insuffisant. La case devant la porte est bloquée. Le transfert payant débouche au centre en (79, 100). Un transfert refusé restitue le prix du ticket.
- Le script de référence initialise 502 pas avant le déplacement automatique. Ici, le transfert ne consomme aucun pas. Le joueur arrive avec 500 pas et 30 Safari Balls. Les champs sauvegardés `safariSteps` et `safariBalls` représentent la visite en cours. Les déplacements dans les quatre refuges et la Maison Secrète sont gratuits.
- Suivre le centre 680, l’est 681, le nord 682 et l’ouest 683. Les guides des refuges 684 à 687 expliquent le parcours et rappellent les deux compteurs.
- Revenir au portique permet de finir ou de continuer sans repayer. Le dernier pas ou la dernière Ball termine la visite. La dernière capture est traitée avant le retour. Les objets et les captures restent acquis.

## Rencontres et objets

Les hautes herbes des quatre [plans](../maps/plans/) sont décrites par des intervalles horizontaux dans [safari.lua](../mods/kanto/safari.lua). Les positions utilisent les origines de la matrice 507. Actualiser les intervalles si le tracé des hautes herbes change.

Le moteur ne fournit pas de combat Safari. Le script annule les rencontres sauvages ordinaires dans les quatre secteurs et effectue un tirage sur chaque pas en hautes herbes. Le menu propose Safari Ball, appât, pierre et fuite. Un Pokémon apparaît sur une case voisine en hautes herbes si le moteur peut le placer. Une capture utilise `GivePokemon` et rejoint l’équipe ou le PC. Si les deux sont pleins, le Pokémon est relâché.

Le taux de rencontre est de 30 sur 256. Les espèces et les niveaux suivent les dix entrées de Rouge par secteur. Les probabilités de capture et de fuite sont une adaptation locale. Les deux dernières entrées ont 10 % de chances de capture, les autres 35 %. L’appât réduit les chances de capture de moitié et la fuite à 10 %. La pierre double les chances de capture et porte la fuite à 50 %. L’effet dure jusqu’à la fin de la rencontre ou jusqu’à l’action contraire.

| Secteur | Trouvailles |
| --- | --- |
| Centre | Pépite sur l’îlot |
| Est | Guérison, Potion Max, Carbone, CT37 |
| Nord | Protéine, CT40 |
| Ouest | Potion Max, CT32, Rappel Max, Dent d’Or |

Chaque ramassage a son propre indicateur. Un sac plein laisse la Ball en place.

## Récompenses

- La Dent d’Or est en (46, 73) à l’ouest. Sa collecte active `gotGoldTeeth`. La Maison Secrète a une entrée distincte en (31, 69). L’hôte de la salle 688 remet la CS03 et active `gotHM03`. Surf exige le Badge Âme et un Pokémon qui connaît la capacité.
- Dans la maison 622, le gardien propose de reprendre la Dent d’Or. Le retrait active `gaveGoldTeeth`. La remise de la CS04 active séparément `gotHM04`. Si le sac est plein, reparler au gardien suffit.
- Pour dégager le Super Bonbon, se placer en (3, 9) et pousser le rocher vers le nord. Il faut la CS04, le Badge Prisme et un Pokémon hors Œuf qui connaît Force. Le rocher retrouve sa position initiale au retour. Le Super Bonbon reste acquis.

## Sources et vérification

- Dans la référence locale `pokered`, voir `scripts/SafariZoneGate.asm` (routines `SafariZoneGateWouldYouLikeToJoinScript` et `SafariZoneGateLeavingSafariScript`), `scripts/SafariZoneSecretHouse.asm` (`SafariZoneSecretHouseFishingGuruText`) et `scripts/WardensHouse.asm` (`WardensHouseWardenText`). Voir aussi les quatre secteurs de `data/wild/maps/SafariZone*.asm` et de `data/maps/objects/SafariZone*.asm`.
- Les [tests Lua](../mods/kanto/tests/safari.lua) simulent le paiement, un transfert bloqué, les sorties, la sauvegarde, les quatre tables de rencontres, les choix, les limites, le sac plein, les rotations et la reprise de Force.
- Les captures Eidos de la vague 8 utilisent des départs indépendants. Elles vérifient les trois passages entre secteurs, les guides, les quatre actions, les captures dans l’équipe et le PC, les deux limites, les ramassages, les CS et le rocher. Elles ne couvrent pas la nage jusqu’à l’îlot, le parcours continu en une visite ni les reprises après sauvegarde. Le texte de réception reste visible dans la capture même quand le moteur sans fenêtre omet l’animation d’objet.
