# Safrania · Saffron City

## Septième vague dans Eidos

- La [ville et le dojo](ville-safrania.md), les [onze niveaux](sylphe.md) et l’[arène](arene-safrania.md) ont chacun leur fiche. Le [module de Lavanville](../mods/kanto/tower_scope.lua) contrôle les quatre entrées. Les trois dalles secondaires se déclenchent avant de tester la collision de la dalle. Le mod bloque donc aussi leurs cases d’approche. La boisson des postes et le sauvetage de M. Fuji restent indépendants.
- Le [bureau](../mods/kanto/silph_office.lua) utilise la ligne 91 pour Blue, ou 575 pour un nom personnalisé. En 487, le rival surveille le passage en (19, 5). Sa victoire sur le joueur laisse la dalle fermée. Après sa défaite, il rejoint la dalle et disparaît. L’employé natif en (17, 8) donne Lokhlass au niveau 15, y compris après la libération. Un envoi au PC compte comme un don réussi.
- En 491, entrer dans le bureau par le sud déclenche le duel. La ligne 13 du mod reprend les graphismes de la ligne 24 avec quatre adversaires. La victoire retire les sbires et ouvre l’arène. Le président en (14, 9) donne la Master Ball lors d’un dialogue séparé. Le don reste disponible si le sac est plein.
- La Carte Magnétique est le duplicata 645 de la carte 475. Les CT36, 46, 31, 09 et 03 correspondent aux objets 646 à 650 et aux machines 108 à 112. Les CT26 et 29, la Poké Poupée et la Master Ball utilisent les objets natifs. Les [tests du bureau](../mods/kanto/tests/silph_office.lua) couvrent les trois équipes, les défaites, les rechargements et les dons uniques.
- Une défaite renvoie au [dernier Centre visité](mewtwo.md), même si ce Centre se trouve dans une autre ville.
- La compilation Eidos utilise des copies temporaires, des départs séparés et des combats accélérés. Le duel contre Giovanni et la remise de la Master Ball sont filmés en continu. La traversée intégrale des onze niveaux ne l’est pas.

## Occupation et accès à la Sylphe

Passer les gardes des routes 5 à 8 ouvre la ville. L'accès à la Sylphe dépend d'un autre événement. Dans `scripts/PokemonTower7F.asm`, le sauvetage de M. Fuji masque `TOGGLE_SAFFRON_CITY_E` et affiche `TOGGLE_SAFFRON_CITY_F`. Le sbire se trouve désormais à côté de la porte. Vérifier les deux positions dans `data/maps/objects/SaffronCity.asm`.

## Sylphe

Les numéros 1F à 11F désignent les niveaux des sources. Le rez-de-chaussée correspond à 1F.

1. Prendre la Carte Magnétique dans `data/maps/objects/SilphCo5F.asm` (`CARD_KEY`). Les portes ont chacune leur état. Voir par exemple `EVENT_SILPH_CO_7_UNLOCKED_DOOR1` dans `scripts/SilphCo7F.asm`.
2. Les données de passage de `data/maps/objects/SilphCo3F.asm` et `data/maps/objects/SilphCo7F.asm` relient 3F à la salle du rival de 7F, puis à 11F. Sur 7F, `SilphCo7FRivalStartBattleScript` choisit l'une des trois équipes de `Rival2Data` dans `data/trainers/parties.asm` selon le starter du rival. Son starter évolué est au niveau 40. Une victoire valide `EVENT_BEAT_SILPH_CO_RIVAL`.
3. Le salarié de 7F propose un Lokhlass de niveau 15. `BIT_GOT_LAPRAS` prévient un second don. Le don reste possible après la libération. Autres détours utiles, la CT Destruction à 2F et les soins à 9F.
4. À 11F, Giovanni utilise Nidorino 37, Kangourex 35, Rhinocorne 37 et Nidoqueen 41 (`GiovanniData`). Dans `scripts/SilphCo11F.asm`, `SilphCo11FGiovanniAfterBattleScript` valide `EVENT_BEAT_SILPH_CO_GIOVANNI`. `SilphCo11FTeamRocketLeavesScript` remplace les occupants de la ville et retire les ennemis des étages. L'arène devient accessible.
5. Parler au président pour obtenir la Master Ball. `EVENT_GOT_MASTER_BALL` dépend du don réussi. La libération de la ville ne dépend pas de la place dans le sac.

Textes anglais dans `text/SilphCo7F.asm` → [`_SilphCo7FRivalWaitedHereText`](cartes/SilphCo7F.md#silphco7frivalwaitedheretext), puis `text/SilphCo11F.asm` → [`_SilphCo11FGiovanniText`](cartes/SilphCo11F.md#silphco11fgiovannitext) et [`_SilphCo11FSilphPresidentReceivedMasterBallText`](cartes/SilphCo11F.md#silphco11fsilphpresidentreceivedmasterballtext).

## Dojo, arène et maisons

- **Dojo facultatif** — Dans `scripts/FightingDojo.asm`, distinguer `EVENT_BEAT_KARATE_MASTER` et `EVENT_DEFEATED_FIGHTING_DOJO`. Après le duel contre Kicklee et Tygnon de niveau 37, choisir un seul des deux au niveau 30. Le refus ou l'échec du don laisse le choix ouvert. Voir `text/FightingDojo.asm` → [`_FightingDojoKarateMasterIWillGiveYouAPokemonText`](cartes/FightingDojo.md#fightingdojokaratemasteriwillgiveyouapokemontext).
- **Arène** — Rejoindre Morgane par les téléporteurs. `SabrinaData` aligne Kadabra 38, M. Mime 37, Aéromite 38 et Alakazam 43. `scripts/SaffronGym.asm` sépare `EVENT_BEAT_SABRINA` du don de la CT46, `EVENT_GOT_TM46`. Voir `text/SaffronGym.asm` → [`_SaffronGymSabrinaReceivedMarshBadgeText`](cartes/SaffronGym.md#saffrongymsabrinareceivedmarshbadgetext).
- **Maisons** — M. Psy donne la CT29 dans `scripts/MrPsychicsHouse.asm`. La Copieuse échange une Poké Poupée contre la CT31 dans `scripts/CopycatsHouse2F.asm`.

## Contrôles 5G

Le [plan de Safrania](../maps/README.md#safrania) signale quatre entrées vers le hall 481, des portes à carte ouvertes et des PNJ décoratifs. Vérifier les quatre accès avant et après Fuji. Tester les dalles, l'ascenseur et la persistance de chaque porte. Contrôler une défaite contre le rival ou Giovanni, le retour après sauvegarde, un stockage saturé au dojo et un sac plein chez le président. Le dojo 476 ne doit pas attribuer le badge de l'arène 477.

## Fiches de référence 1G

[CopycatsHouse1F](cartes/CopycatsHouse1F.md) · [CopycatsHouse2F](cartes/CopycatsHouse2F.md) · [FightingDojo](cartes/FightingDojo.md) · [MrPsychicsHouse](cartes/MrPsychicsHouse.md) · [SaffronCity](cartes/SaffronCity.md) · [SaffronGym](cartes/SaffronGym.md) · [SaffronMart](cartes/SaffronMart.md) · [SaffronPidgeyHouse](cartes/SaffronPidgeyHouse.md) · [SaffronPokecenter](cartes/SaffronPokecenter.md) · [SilphCo1F](cartes/SilphCo1F.md) · [SilphCo2F](cartes/SilphCo2F.md) · [SilphCo3F](cartes/SilphCo3F.md) · [SilphCo4F](cartes/SilphCo4F.md) · [SilphCo5F](cartes/SilphCo5F.md) · [SilphCo6F](cartes/SilphCo6F.md) · [SilphCo7F](cartes/SilphCo7F.md) · [SilphCo8F](cartes/SilphCo8F.md) · [SilphCo9F](cartes/SilphCo9F.md) · [SilphCo10F](cartes/SilphCo10F.md) · [SilphCo11F](cartes/SilphCo11F.md) · [SilphCoElevator](cartes/SilphCoElevator.md)
