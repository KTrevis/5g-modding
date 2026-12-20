# BluesHouse

[Bourg Palette](../bourg-palette.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 2, 3 | `BLUESHOUSE_DAISY1` · visible au départ (`TOGGLE_DAISY_SITTING`) | Fixe, est | `TEXT_BLUESHOUSE_DAISY_SITTING` | `BluesHouseDaisySittingText` |
| 6, 4 | `BLUESHOUSE_DAISY2` · masqué au départ (`TOGGLE_DAISY_WALKING`) · objet `0` | Marche, axe nord–sud | `TEXT_BLUESHOUSE_DAISY_WALKING` | [`BluesHouseDaisyWalkingText`](BluesHouse.md#blueshousedaisywalkingtext) |
| 3, 3 | `BLUESHOUSE_TOWN_MAP` · visible au départ (`TOGGLE_TOWN_MAP`) · objet `0` | Fixe, sans direction imposée | `TEXT_BLUESHOUSE_TOWN_MAP` | [`BluesHouseTownMapText`](BluesHouse.md#blueshousetownmaptext) |

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 0, 1 | `PrintBookcaseText` | `SPRITE_FACING_UP` |
| 1, 1 | `PrintBookcaseText` | `SPRITE_FACING_UP` |
| 7, 1 | `PrintBookcaseText` | `SPRITE_FACING_UP` |

## Conditions et déroulement

### `scripts/BluesHouse.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `BluesHouseDefaultScript` | 13–16 | Activer `EVENT_ENTERED_BLUES_HOUSE` · Suite → `BluesHouseNoopScript` |
| `BluesHouseDaisySittingText` | 28–35 | Tester `EVENT_GOT_TOWN_MAP` → actif au départ : `.got_town_map` · Tester `EVENT_GOT_POKEDEX` → actif au départ : `.give_town_map` · Texte [`_BluesHouseDaisyRivalAtLabText`](BluesHouse.md#blueshousedaisyrivalatlabtext) |
| `BluesHouseDaisySittingText.give_town_map` | 38–49 | Texte [`_BluesHouseDaisyOfferMapText`](BluesHouse.md#blueshousedaisyoffermaptext) · Proposer `TOWN_MAP` × 1 → échec : `.bag_full` · Masquer `TOGGLE_TOWN_MAP` · Texte [`_GotMapText`](BluesHouse.md#gotmaptext) · Activer `EVENT_GOT_TOWN_MAP` |
| `BluesHouseDaisySittingText.got_town_map` | 52–54 | Texte [`_BluesHouseDaisyUseMapText`](BluesHouse.md#blueshousedaisyusemaptext) |
| `BluesHouseDaisySittingText.bag_full` | 57–58 | Texte [`_BluesHouseDaisyBagFullText`](BluesHouse.md#blueshousedaisybagfulltext) |

## Dialogues anglais

### BluesHouseDaisyRivalAtLabText

`_BluesHouseDaisyRivalAtLabText` · [text/BluesHouse.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/BluesHouse.asm#L1) · `BluesHouseDaisyRivalAtLabText`

~~~text
Hi <PLAYER>!
<RIVAL> is out at
Grandpa's lab.
~~~

### BluesHouseDaisyOfferMapText

`_BluesHouseDaisyOfferMapText` · [text/BluesHouse.asm:7](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/BluesHouse.asm#L7) · `BluesHouseDaisyOfferMapText`

~~~text
Grandpa asked you
to run an errand?
Here, this will
help you!
~~~

### GotMapText

`_GotMapText` · [text/BluesHouse.asm:14](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/BluesHouse.asm#L14) · `GotMapText`

~~~text
<PLAYER> got a
<wStringBuffer>!
~~~

### BluesHouseDaisyBagFullText

`_BluesHouseDaisyBagFullText` · [text/BluesHouse.asm:21](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/BluesHouse.asm#L21) · `BluesHouseDaisyBagFullText`

~~~text
You have too much
stuff with you.
~~~

### BluesHouseDaisyUseMapText

`_BluesHouseDaisyUseMapText` · [text/BluesHouse.asm:26](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/BluesHouse.asm#L26) · `BluesHouseDaisyUseMapText`

~~~text
Use the TOWN MAP
to find out where
you are.
~~~

### BluesHouseDaisyWalkingText

`_BluesHouseDaisyWalkingText` · [text/BluesHouse.asm:32](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/BluesHouse.asm#L32) · `BluesHouseDaisyWalkingText`

~~~text
POKéMON are living
things! If they
get tired, give
them a rest!
~~~

### BluesHouseTownMapText

`_BluesHouseTownMapText` · [text/BluesHouse.asm:39](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/BluesHouse.asm#L39) · `BluesHouseTownMapText`

~~~text
It's a big map!
This is useful!
~~~

## Accès et passages

Sources · `data/maps/objects/BluesHouse.asm` et `data/maps/headers/BluesHouse.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 2, 7 | Retour dynamique (`LAST_MAP`) | 2 |
| 2 | 3, 7 | Retour dynamique (`LAST_MAP`) | 2 |
