# Lavanville · Lavender Town

## Première visite

- Depuis la [Grotte](grotte.md), entrer par le nord. Au refuge, l’absence de M. Fuji modifie les dialogues de `scripts/MrFujisHouse.asm`. Anglais dans `text/MrFujisHouse.asm` → [`_MrFujisHouseSuperNerdMrFujiIsntHereText`](cartes/MrFujisHouse.md#mrfujishousesupernerdmrfujiisntheretext).
- Le rival peut être affronté **avant** le détour par [Céladopole](celadopole.md). Dans `scripts/PokemonTower2F.asm`, deux positions d’approche modifient sa sortie. Une défaite autorise une nouvelle tentative. La victoire pose `EVENT_BEAT_POKEMON_TOWER_RIVAL`.
- Les équipes 4 à 6 de `Rival2Data` dans `data/trainers/parties.asm` comprennent Pidgeotto 25, Kadabra 20 et le starter évolué du rival au niveau 25. Avec Wartortle, il a Growlithe et Exeggcute. Avec Ivysaur, Gyarados et Growlithe. Avec Charmeleon, Exeggcute et Gyarados. Les deux partenaires sont respectivement aux niveaux 23 et 22.
- Anglais dans `text/PokemonTower2F.asm` → [`_PokemonTower2FRivalWhatBringsYouHereText`](cartes/PokemonTower2F.md#pokemontower2frivalwhatbringsyouheretext), [`_PokemonTower2FRivalHowsYourDexText`](cartes/PokemonTower2F.md#pokemontower2frivalhowsyourdextext).

## Tour Pokémon

Les numéros ci-dessous suivent les noms des cartes 1G. Le rez-de-chaussée correspond à 1F.

| Niveau | Comportement de référence |
| --- | --- |
| 3F–4F | Les exorcistes sont des dresseuses. Le contrôle des spectres sauvages passe par `IsGhostBattle` dans `engine/battle/core.asm`. Le jeu vérifie la présence du Scope dans le sac. |
| 5F | Dans `scripts/PokemonTower5F.asm`, les quatre cases de la zone purifiée soignent l’équipe à l’entrée et suspendent les rencontres. Sortir réinitialise `EVENT_IN_PURIFIED_ZONE`. |
| 6F | `scripts/PokemonTower6F.asm` déclenche `RESTLESS_SOUL` au niveau 30 devant l’escalier. Le Scope révèle Marowak. La capture est interdite dans `engine/items/item_effects.asm`. En cas de fuite ordinaire, le joueur recule. Après la victoire, `EVENT_BEAT_GHOST_MAROWAK` libère le passage. |
| 7F | Dans `scripts/PokemonTower7F.asm`, chacun des trois sbires vaincus prononce son dernier texte, marche puis disparaît. Il faut encore parler à M. Fuji. |

**Cas particulier 1G** — `PokemonTower6FMarowakBattleScript` teste le résultat du combat. `ItemUsePokeDoll` quitte le combat par une autre voie que la fuite ordinaire. Vérifier séparément ce contournement du Scope avant de décider s’il faut le conserver.

**Anglais** — `text/PokemonTower6F.asm` → [`_PokemonTower6FGhostWasCubonesMotherText`](cartes/PokemonTower6F.md#pokemontower6fghostwascubonesmothertext). Dans `text/PokemonTower7F.asm` → [`_PokemonTower7FMrFujiRescueText`](cartes/PokemonTower7F.md#pokemontower7fmrfujirescuetext).

## Sauvetage et flûte

1. `PokemonTower7FMrFujiText` pose `EVENT_RESCUED_MR_FUJI` et `EVENT_RESCUED_MR_FUJI_2`. M. Fuji réapparaît au refuge. Les objets `TOGGLE_SAFFRON_CITY_E` et `TOGGLE_SAFFRON_CITY_F` déplacent le garde devant la [Sylphe](safrania.md). Le joueur revient au refuge.
2. Parler à nouveau à M. Fuji. `scripts/MrFujisHouse.asm` pose `EVENT_GOT_POKE_FLUTE` uniquement après le don réussi. Un sac plein ne retire aucun effet du sauvetage. Anglais dans `text/MrFujisHouse.asm` → [`_MrFujisHouseMrFujiPokeFluteNoRoomText`](cartes/MrFujisHouse.md#mrfujishousemrfujipokeflutenoroomtext), [`_MrFujisHouseMrFujiReceivedPokeFluteText`](cartes/MrFujisHouse.md#mrfujishousemrfujireceivedpokeflutetext).
3. La flûte permet de réveiller les deux Ronflex des [Routes 12 et 16](routes-12-18.md). Chacun bloque sa propre route. L’entrée à Safrania reste soumise aux [gardes des postes](passages.md).

**Contrôles 5G** — Le [projet](../maps/README.md) situe la Tour en 502–508 et le refuge en 498. Vérifier le retour après avoir battu le rival sans Scope, les soins à chaque nouvelle entrée sur le tapis, la défaite devant l’escalier et le rechargement après chaque sbire. Tester le garde de la Sylphe entre le sauvetage et la réception de la flûte.

## Sixième vague dans Eidos

- L’[entrée et le rival](tour-entree.md), les [exorcistes et les soins](tour-etages.md) et le [sauvetage](tour-fuji.md) ont leurs propres modules. Les textes anglais ont été adaptés pour le mod.
- Le [module du Scope](../mods/kanto/tower_scope.lua) vérifie la présence de l’objet 639 dans le sac. Le drapeau du repaire ne suffit pas. Du 3F au 7F, les cinq premiers pas après l’arrivée sont sûrs. Les probabilités et niveaux sont adaptés aux cartes du mod. Les rencontres scriptées utilisent les combats sauvages d’Eidos et ne consultent pas le Repousse. Sur les quatre cases purifiées, aucune rencontre ne démarre.
- Sans Scope, un menu simule la rencontre. Le Pokémon refuse de combattre, le joueur ne peut pas viser et la fuite termine la scène. Aucun Pokémon inconnu ne rejoint le Pokédex. Avec le Scope, le joueur peut rencontrer Fantominus, Spectrum et Osselait. Le script donne la priorité aux dresseurs et au gardien de l’escalier.
- En 507, arriver en (11, 18) déclenche la scène. Sans Scope ou après une fuite, le joueur recule en (11, 17). Le combat contre Ossatueur niveau 30 bloque la capture par `catch.attempt`. Seule la victoire pose `beatGhostMarowak` et ouvre la case (12, 18) vers le 7F. Aucun contournement par la Poké Poupée.
- Si une défaite aux étages 2F à 7F ramène le joueur dans la maison de Noir, le mod attend la fin de la scène native avant de rejoindre le Centre de Lavanville. Les autres points de reprise restent inchangés.
- À Safrania, le garde quitte (32, 48) pour (33, 48) dès le sauvetage. La porte en (32, 47) devient accessible sans la flûte. La Poké Flûte est un duplicata de la Flûte Azur (455) avec le nouvel identifiant 644.
- [Tests du Scope](../mods/kanto/tests/tower_scope.lua) — Sac, capture, fuite, résultats du duel, persistance, garde et tapis. Les captures Eidos utilisent des copies temporaires, des départs séparés et des combats accélérés. Le tirage des deux rencontres ordinaires est forcé pour la vidéo. La fuite et le refus de capture sont vérifiés en Lua uniquement.

## Fiches de référence 1G

[LavenderCuboneHouse](cartes/LavenderCuboneHouse.md) · [LavenderMart](cartes/LavenderMart.md) · [LavenderPokecenter](cartes/LavenderPokecenter.md) · [LavenderTown](cartes/LavenderTown.md) · [MrFujisHouse](cartes/MrFujisHouse.md) · [NameRatersHouse](cartes/NameRatersHouse.md) · [PokemonTower1F](cartes/PokemonTower1F.md) · [PokemonTower2F](cartes/PokemonTower2F.md) · [PokemonTower3F](cartes/PokemonTower3F.md) · [PokemonTower4F](cartes/PokemonTower4F.md) · [PokemonTower5F](cartes/PokemonTower5F.md) · [PokemonTower6F](cartes/PokemonTower6F.md) · [PokemonTower7F](cartes/PokemonTower7F.md)
