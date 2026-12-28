# Silph Co. · The eleven levels

[Silph module](../mods/kanto/silph.lua) manages access controls, regular duels, personnel and objects. [Office module](../mods/kanto/silph_office.lua) manages Red, Blue, Lapras, Giovanni and the President. [Saffron City scenario](saffron.md) describes the conditions of release. The ground floor is 1F and the top floor is 11F.

## Crossing

- On 1F, climb either staircase from the rotunda. The elevator is at (3, 2) and the stairs to 2F at (18, 3). The receptionist at (22, 6) answers across the counter. The north door is at (11, 2), the west and east doors at (1, 9) and (23, 9), and the main exit at (11, 14). Select 1F through 11F in the [elevator](transports.md), then walk south through the central doorway.
- [5F](../maps/plans/saffron-silph-5.json) · From the exit of the elevator (40, 4), go down to (40, 5), follow the corridor to the west until (27, 5), then descend to (27, 21). The slab (28, 20) remains on the right. Go east, face the grunt in (32, 20) then pick up the Card Key in (40, 21). No door to open before this step.
- [3F](../maps/plans/saffron-silph-3.json) · Since (38, 12), look west and use the map on the control (37, 12). Pass through (35, 14), then walk left on (30, 14). The slab leads directly to the west wing of the 7F.
- [7F](../maps/plans/saffron-silph-7.json) · The rival's room has two slabs. The second, in (22, 8), leads to the west corridor of the 11F after the triple battle against Team Rocket. The three doors of the other wing do not lead to this room.
- [11F](../maps/plans/saffron-silph-11.json) · Go down to the west corridor. Facing the guard in (9, 17) and then passing east under the partition. Present the map in (12, 16) or (13, 16) to open the office. Victory over Giovanni calls `liberate()` To remove the two grunts from this floor. Other enemies remain absent at the next entrances.

## Combat trio du 7e étage

Dans Rouge, `scripts/SilphCo7F.asm` lance le duel de Blue avec `SilphCo7FRivalStartBattleScript` et le conclut avec `SilphCo7FRivalAfterBattleScript`. La scène du mod remplace ce duel. Ariane, Amos et Lambda gardent le téléporteur qui mène au président. Blue fait le lien avec les trois Poké Balls du laboratoire de Chen et Red se joint au joueur.

- La ligne de déclenchement reste en (17–19, 5) dans la zone 487. Le joueur rejoint le milieu en (18, 6). Le premier Pokémon apte au combat se place entre les partenaires de Red et Blue.
- Les deux alliés de niveau 37 sont les évolutions finales des starters restants. Red occupe la gauche et Blue la droite. Ariane envoie Arbok (35) face à Red, Amos envoie Démolosse (38) au centre et Lambda envoie Smogogo (35) face à Blue. Le moteur gère les trois commandants comme une seule équipe adverse avec un bandeau VS commun.
- Le [bandeau VS](../build-atlas/rivaux/sylphe-sarl/trio-vs.png) place le personnage jouable entre Blue à gauche et Red à droite. Les noms des deux personnages sur les côtés apparaissent en haut et celui du centre en bas. Le prénom du joueur vient de la sauvegarde et celui de Blue tient compte du choix au laboratoire. Les duos où le joueur commande ses deux Pokémon conservent son portrait seul.
- Les alliés n'existent que dans la copie de combat de l'équipe. Le moteur reporte les changements du Pokémon du joueur à sa position d'origine. Les autres membres restent en réserve.
- La victoire valide `beatSilphRival`. Les sauvegardes ayant déjà vaincu Blue conservent leur progression. La défaite laisse le panneau fermé. L'employé en (20, 5) garde Lokhlass tant que le combat est disponible. La suite au 11e étage reste indépendante du choix du starter.
- Les [tests du bureau](../mods/kanto/tests/silph_office.lua) vérifient les trois choix de starter, la défaite, la reprise, le rechargement et les cadeaux uniques de Lokhlass et de la Master Ball.

[Combat trio dans Eidos](../build-atlas/rivaux/sylphe-sarl/trio-vs.mp4) · Capture en vitesse normale sur une sauvegarde temporaire. Le test commence au panneau d’arrivée du 7e étage avec la Carte Magnétique et un Dracaufeu de niveau 47 en tête d’une équipe de six. Il se termine à l’arrivée au 11e étage. Le duel de Giovanni reste un combat solo.

## Doors and backup

The twenty security doors use [HeartGold doors and card readers](models/hgss/README.md#security-doors). The upper floors have two-tile walls. Each reader sits on a recessed wall face, to the left of a double door or to the right of a side shutter. Interact with the reader or a door panel. The reader flashes red if the Bag lacks the Card Key and green when access is granted. The script checks item 645 without consuming it. Each door retains its own saved state. Both halves of a double door open together.

| Level | Checks in the order of the fields | Personnel and objects |
| --- | --- | --- |
| 2F | (18–19, 8), (18–19, 15) | TM36 Destruction with the technician |
| 3F | (26, 12), (37, 12) | Hyper Potion |
| 4F | (26–27, 16), (37–38, 11) | Total Care, Max Reminder, Corde Exit |
| 5F | (25, 9), (25, 18), (36, 13) | TM09 Aries, Protein, Key Card, Elixir hidden in (30, 4) |
| 6F | (22, 15) | PV Plus, Accuracy + |
| 7F | (28–29, 8), (41–42, 7), (42–43, 13) | Calcium, TM03 Dance Blades, West Wing employee returning after release |
| 8F | (24, 10) | Information on slabs and care |
| 9F | (14, 10), (24, 16), (33–34, 6), (33–34, 12) | Repeated care in (16, 16), Max Potion hidden in (14, 15) |
| 10F | (19–20, 11) | TM26 Earthquake, Super Bonbon, Carbon |
| 11F | (12–13, 16) | Office of the President |

The [module fields](../mods/kanto/silph_fields.lua)s retain 20 openings and 30 independent victories. The objects each have their own condition, including `gotCardKey` for the seventh capsule. The full bag allows to start over. The grunts carry the HGSS uniforms provided. Scientists and jugglers use the sprite/class pairs of Black 73/52 and 54/32. The staff use native sprites 51, 52, 53 and 73.

## Sources and differences

- Local revisions verified in [growth](walkthrough.md). For levels 1 to 11, see `scripts/SilphCo<n>F.asm`, `text/SilphCo<n>F.asm` and `data/maps/objects/SilphCo<n>F.asm` pokered. The English dialogues of the mod are written for playable scenes. The reference lines are grouped in [Saffron City fact sheets](saffron.md).
- [2F](maps/SilphCo2F.md) · `SilphCo2TrainerHeaders`, `_SilphCo2FScientist1BattleText`, `_SilphCo2FRocket1BattleText` and `_SilphCo2FSilphWorkerFReceivedTM36Text`. [9F](maps/SilphCo9F.md) · `SilphCo9FNurseText` and `_SilphCo9FNurseYouLookTiredText`. [11F](maps/SilphCo11F.md) · `SilphCo11F_SetCardKeyDoorYScript`.
- The teams take over the species and levels from `data/trainers/parties.asm`, Rocket 23 to 41, Scientist 2 to 11 and Juggler 1. The mod chooses the abilities and talents. Hidden objects take over the two entries from `data/events/hidden_events.asm`.
- Above the [HeartGold lobby](models/hgss/README.md#silph-co), the locations come from the plans of the project and from `data/maps/SilphCo_<n>F/map.json` in pokefirered. The partitions, furniture and arrivals of the transporters impose offsets. The door of the 3F and the door of the 11F are necessary for the main route.

## Checks

- [Lua tests](../mods/kanto/tests/silph.lua) · Defeat, recovery, 30 fights, Team Rocket withdrawal, 20 controls, persistence, full bag, 14 capsules, two hidden objects, gift of TM36 and repeated care. The package test also passes.
- Eidos · `build-atlas/vague7/sylphe/Sylphe.mp4` Use a temporary copy of the profile with Mewtwo level 90 and Psychic. The 5F Card Key route includes the corridor duel without intermediate teleportation. The other sequences have separate starting points. The controls are filmed with the preloaded card, except the refusal to 3F. The final scenes use a state of release. The fights scroll to 250 game images per second.
- The tests check the 5F elevator, the 3F to 7F passage, each door, the staff, the duels and the objects. The continuous course of the eleven levels, each variant after release, defeats, the Bags full and the reloads are not filmed.

### Eidos reward presentation

The 7F employee presents Lapras at level 25 with the partner fanfare before confirming its destination.

[Lapras](../build-atlas/kanto-rewards/lapras/lapras.mp4) (temporary save, scene prerequisites set, normal speed)
