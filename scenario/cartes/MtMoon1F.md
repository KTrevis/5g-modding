# MtMoon1F

[Routes 3 et 4](../mont-selenite.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [`_FoundItemText`](text_1.md#founditemtext)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 15, 23 | Décor | — | `TEXT_MTMOON1F_BEWARE_ZUBAT_SIGN` | [`MtMoon1FBewareZubatSign`](MtMoon1F.md#mtmoon1fbewarezubatsign) |
| 5, 6 | `MTMOON1F_HIKER` | Fixe, sud | `TEXT_MTMOON1F_HIKER` | `MtMoon1FHikerText` |
| 12, 16 | `MTMOON1F_YOUNGSTER1` | Fixe, est | `TEXT_MTMOON1F_YOUNGSTER1` | `MtMoon1FYoungster1Text` |
| 30, 4 | `MTMOON1F_COOLTRAINER_F1` | Fixe, sud | `TEXT_MTMOON1F_COOLTRAINER_F1` | `MtMoon1FCooltrainerF1Text` |
| 24, 31 | `MTMOON1F_SUPER_NERD` | Fixe, nord | `TEXT_MTMOON1F_SUPER_NERD` | `MtMoon1FSuperNerdText` |
| 16, 23 | `MTMOON1F_COOLTRAINER_F2` | Fixe, sud | `TEXT_MTMOON1F_COOLTRAINER_F2` | `MtMoon1FCooltrainerF2Text` |
| 7, 22 | `MTMOON1F_YOUNGSTER2` | Fixe, sud | `TEXT_MTMOON1F_YOUNGSTER2` | `MtMoon1FYoungster2Text` |
| 30, 27 | `MTMOON1F_YOUNGSTER3` | Fixe, est | `TEXT_MTMOON1F_YOUNGSTER3` | `MtMoon1FYoungster3Text` |
| 2, 20 | `MTMOON1F_POTION1` · visible au départ (`TOGGLE_MT_MOON_1F_ITEM_1`) · objet `POTION` | Fixe, sans direction imposée | `TEXT_MTMOON1F_POTION1` | `PickUpItemText` |
| 2, 2 | `MTMOON1F_MOON_STONE` · visible au départ (`TOGGLE_MT_MOON_1F_ITEM_2`) · objet `MOON_STONE` | Fixe, sans direction imposée | `TEXT_MTMOON1F_MOON_STONE` | `PickUpItemText` |
| 35, 31 | `MTMOON1F_RARE_CANDY` · visible au départ (`TOGGLE_MT_MOON_1F_ITEM_3`) · objet `RARE_CANDY` | Fixe, sans direction imposée | `TEXT_MTMOON1F_RARE_CANDY` | `PickUpItemText` |
| 36, 23 | `MTMOON1F_ESCAPE_ROPE` · visible au départ (`TOGGLE_MT_MOON_1F_ITEM_4`) · objet `ESCAPE_ROPE` | Fixe, sans direction imposée | `TEXT_MTMOON1F_ESCAPE_ROPE` | `PickUpItemText` |
| 20, 33 | `MTMOON1F_POTION2` · visible au départ (`TOGGLE_MT_MOON_1F_ITEM_5`) · objet `POTION` | Fixe, sans direction imposée | `TEXT_MTMOON1F_POTION2` | `PickUpItemText` |
| 5, 32 | `MTMOON1F_TM_WATER_GUN` · visible au départ (`TOGGLE_MT_MOON_1F_ITEM_6`) · objet `TM_WATER_GUN` | Fixe, sans direction imposée | `TEXT_MTMOON1F_TM_WATER_GUN` | `PickUpItemText` |

### Équipes

Niveaux et numéros dans `data/trainers/parties.asm`.

| Dresseur | Classe et numéro | Équipe et niveaux |
| --- | --- | --- |
| `MTMOON1F_HIKER` | `OPP_HIKER` 1 | Geodude 10, Geodude 10, Onix 10 |
| `MTMOON1F_YOUNGSTER1` | `OPP_YOUNGSTER` 3 | Rattata 10, Rattata 10, Zubat 10 |
| `MTMOON1F_COOLTRAINER_F1` | `OPP_LASS` 5 | Oddish 11, Bellsprout 11 |
| `MTMOON1F_SUPER_NERD` | `OPP_SUPER_NERD` 1 | Magnemite 11, Voltorb 11 |
| `MTMOON1F_COOLTRAINER_F2` | `OPP_LASS` 6 | Clefairy 14 |
| `MTMOON1F_YOUNGSTER2` | `OPP_BUG_CATCHER` 7 | Weedle 11, Kakuna 11 |
| `MTMOON1F_YOUNGSTER3` | `OPP_BUG_CATCHER` 8 | Caterpie 10, Metapod 10, Caterpie 10 |

### Déclenchement des combats

Portée en cases dans la table des rencontres. Une portée nulle ne déclenche pas de combat à distance.

| Acteur | Portée | État | Avant | Fin du combat | Après |
| --- | --- | --- | --- | --- | --- |
| `MTMOON1F_HIKER` | 2 | `EVENT_BEAT_MT_MOON_1_TRAINER_0` | [`MtMoon1FHikerBattleText`](MtMoon1F.md#mtmoon1fhikerbattletext) | [`MtMoon1FHikerEndBattleText`](MtMoon1F.md#mtmoon1fhikerendbattletext) | [`MtMoon1FHikerAfterBattleText`](MtMoon1F.md#mtmoon1fhikerafterbattletext) |
| `MTMOON1F_YOUNGSTER1` | 3 | `EVENT_BEAT_MT_MOON_1_TRAINER_1` | [`MtMoon1FYoungster1BattleText`](MtMoon1F.md#mtmoon1fyoungster1battletext) | [`MtMoon1FYoungster1EndBattleText`](MtMoon1F.md#mtmoon1fyoungster1endbattletext) | [`MtMoon1FYoungster1AfterBattleText`](MtMoon1F.md#mtmoon1fyoungster1afterbattletext) |
| `MTMOON1F_COOLTRAINER_F1` | 3 | `EVENT_BEAT_MT_MOON_1_TRAINER_2` | [`MtMoon1FCooltrainerF1BattleText`](MtMoon1F.md#mtmoon1fcooltrainerf1battletext) | [`MtMoon1FCooltrainerF1EndBattleText`](MtMoon1F.md#mtmoon1fcooltrainerf1endbattletext) | [`MtMoon1FCooltrainerF1AfterBattleText`](MtMoon1F.md#mtmoon1fcooltrainerf1afterbattletext) |
| `MTMOON1F_SUPER_NERD` | 3 | `EVENT_BEAT_MT_MOON_1_TRAINER_3` | [`MtMoon1FSuperNerdBattleText`](MtMoon1F.md#mtmoon1fsupernerdbattletext) | [`MtMoon1FSuperNerdEndBattleText`](MtMoon1F.md#mtmoon1fsupernerdendbattletext) | [`MtMoon1FSuperNerdAfterBattleText`](MtMoon1F.md#mtmoon1fsupernerdafterbattletext) |
| `MTMOON1F_COOLTRAINER_F2` | 3 | `EVENT_BEAT_MT_MOON_1_TRAINER_4` | [`MtMoon1FCooltrainerF2BattleText`](MtMoon1F.md#mtmoon1fcooltrainerf2battletext) | [`MtMoon1FCooltrainerF2EndBattleText`](MtMoon1F.md#mtmoon1fcooltrainerf2endbattletext) | [`MtMoon1FCooltrainerF2AfterBattleText`](MtMoon1F.md#mtmoon1fcooltrainerf2afterbattletext) |
| `MTMOON1F_YOUNGSTER2` | 3 | `EVENT_BEAT_MT_MOON_1_TRAINER_5` | [`MtMoon1FYoungster2BattleText`](MtMoon1F.md#mtmoon1fyoungster2battletext) | [`MtMoon1FYoungster2EndBattleText`](MtMoon1F.md#mtmoon1fyoungster2endbattletext) | [`MtMoon1FYoungster2AfterBattleText`](MtMoon1F.md#mtmoon1fyoungster2afterbattletext) |
| `MTMOON1F_YOUNGSTER3` | 3 | `EVENT_BEAT_MT_MOON_1_TRAINER_6` | [`MtMoon1FYoungster3BattleText`](MtMoon1F.md#mtmoon1fyoungster3battletext) | [`MtMoon1FYoungster3EndBattleText`](MtMoon1F.md#mtmoon1fyoungster3endbattletext) | [`MtMoon1FYoungster3AfterBattleText`](MtMoon1F.md#mtmoon1fyoungster3afterbattletext) |

## Conditions et déroulement

### `scripts/MtMoon1F.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `MtMoon1TrainerHeader0` | 36 | `EVENT_BEAT_MT_MOON_1_TRAINER_0` · portée 2 · ouverture, fin, après combat → [`_MtMoon1FHikerBattleText`](MtMoon1F.md#mtmoon1fhikerbattletext) / [`_MtMoon1FHikerEndBattleText`](MtMoon1F.md#mtmoon1fhikerendbattletext) / [`_MtMoon1FHikerAfterBattleText`](MtMoon1F.md#mtmoon1fhikerafterbattletext) |
| `MtMoon1TrainerHeader1` | 38 | `EVENT_BEAT_MT_MOON_1_TRAINER_1` · portée 3 · ouverture, fin, après combat → [`_MtMoon1FYoungster1BattleText`](MtMoon1F.md#mtmoon1fyoungster1battletext) / [`_MtMoon1FYoungster1EndBattleText`](MtMoon1F.md#mtmoon1fyoungster1endbattletext) / [`_MtMoon1FYoungster1AfterBattleText`](MtMoon1F.md#mtmoon1fyoungster1afterbattletext) |
| `MtMoon1TrainerHeader2` | 40 | `EVENT_BEAT_MT_MOON_1_TRAINER_2` · portée 3 · ouverture, fin, après combat → [`_MtMoon1FCooltrainerF1BattleText`](MtMoon1F.md#mtmoon1fcooltrainerf1battletext) / [`_MtMoon1FCooltrainerF1EndBattleText`](MtMoon1F.md#mtmoon1fcooltrainerf1endbattletext) / [`_MtMoon1FCooltrainerF1AfterBattleText`](MtMoon1F.md#mtmoon1fcooltrainerf1afterbattletext) |
| `MtMoon1TrainerHeader3` | 42 | `EVENT_BEAT_MT_MOON_1_TRAINER_3` · portée 3 · ouverture, fin, après combat → [`_MtMoon1FSuperNerdBattleText`](MtMoon1F.md#mtmoon1fsupernerdbattletext) / [`_MtMoon1FSuperNerdEndBattleText`](MtMoon1F.md#mtmoon1fsupernerdendbattletext) / [`_MtMoon1FSuperNerdAfterBattleText`](MtMoon1F.md#mtmoon1fsupernerdafterbattletext) |
| `MtMoon1TrainerHeader4` | 44 | `EVENT_BEAT_MT_MOON_1_TRAINER_4` · portée 3 · ouverture, fin, après combat → [`_MtMoon1FCooltrainerF2BattleText`](MtMoon1F.md#mtmoon1fcooltrainerf2battletext) / [`_MtMoon1FCooltrainerF2EndBattleText`](MtMoon1F.md#mtmoon1fcooltrainerf2endbattletext) / [`_MtMoon1FCooltrainerF2AfterBattleText`](MtMoon1F.md#mtmoon1fcooltrainerf2afterbattletext) |
| `MtMoon1TrainerHeader5` | 46 | `EVENT_BEAT_MT_MOON_1_TRAINER_5` · portée 3 · ouverture, fin, après combat → [`_MtMoon1FYoungster2BattleText`](MtMoon1F.md#mtmoon1fyoungster2battletext) / [`_MtMoon1FYoungster2EndBattleText`](MtMoon1F.md#mtmoon1fyoungster2endbattletext) / [`_MtMoon1FYoungster2AfterBattleText`](MtMoon1F.md#mtmoon1fyoungster2afterbattletext) |
| `MtMoon1TrainerHeader6` | 48–49 | `EVENT_BEAT_MT_MOON_1_TRAINER_6` · portée 3 · ouverture, fin, après combat → [`_MtMoon1FYoungster3BattleText`](MtMoon1F.md#mtmoon1fyoungster3battletext) / [`_MtMoon1FYoungster3EndBattleText`](MtMoon1F.md#mtmoon1fyoungster3endbattletext) / [`_MtMoon1FYoungster3AfterBattleText`](MtMoon1F.md#mtmoon1fyoungster3afterbattletext) |

## Dialogues anglais

### MtMoon1FHikerBattleText

`_MtMoon1FHikerBattleText` · [text/MtMoon1F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoon1F.asm#L1) · `MtMoon1FHikerBattleText`

~~~text
WHOA! You shocked
me! Oh, you're
just a kid!
~~~

### MtMoon1FHikerEndBattleText

`_MtMoon1FHikerEndBattleText` · [text/MtMoon1F.asm:7](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoon1F.asm#L7) · `MtMoon1FHikerEndBattleText`

~~~text
Wow!
Shocked again!
~~~

### MtMoon1FHikerAfterBattleText

`_MtMoon1FHikerAfterBattleText` · [text/MtMoon1F.asm:12](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoon1F.asm#L12) · `MtMoon1FHikerAfterBattleText`

~~~text
Kids like you
shouldn't be
here!
~~~

### MtMoon1FYoungster1BattleText

`_MtMoon1FYoungster1BattleText` · [text/MtMoon1F.asm:18](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoon1F.asm#L18) · `MtMoon1FYoungster1BattleText`

~~~text
Did you come to
explore too?
~~~

### MtMoon1FYoungster1EndBattleText

`_MtMoon1FYoungster1EndBattleText` · [text/MtMoon1F.asm:23](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoon1F.asm#L23) · `MtMoon1FYoungster1EndBattleText`

~~~text
Losing
stinks!
~~~

### MtMoon1FYoungster1AfterBattleText

`_MtMoon1FYoungster1AfterBattleText` · [text/MtMoon1F.asm:28](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoon1F.asm#L28) · `MtMoon1FYoungster1AfterBattleText`

~~~text
I came down here
to show off to
girls.
~~~

### MtMoon1FCooltrainerF1BattleText

`_MtMoon1FCooltrainerF1BattleText` · [text/MtMoon1F.asm:34](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoon1F.asm#L34) · `MtMoon1FCooltrainerF1BattleText`

~~~text
Wow! It's way
bigger in here
than I thought!
~~~

### MtMoon1FCooltrainerF1EndBattleText

`_MtMoon1FCooltrainerF1EndBattleText` · [text/MtMoon1F.asm:40](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoon1F.asm#L40) · `MtMoon1FCooltrainerF1EndBattleText`

~~~text
Oh!
I lost it!
~~~

### MtMoon1FCooltrainerF1AfterBattleText

`_MtMoon1FCooltrainerF1AfterBattleText` · [text/MtMoon1F.asm:45](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoon1F.asm#L45) · `MtMoon1FCooltrainerF1AfterBattleText`

~~~text
How do you get
out of here?
~~~

### MtMoon1FSuperNerdBattleText

`_MtMoon1FSuperNerdBattleText` · [text/MtMoon1F.asm:50](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoon1F.asm#L50) · `MtMoon1FSuperNerdBattleText`

~~~text
What! Don't sneak
up on me!
~~~

### MtMoon1FSuperNerdEndBattleText

`_MtMoon1FSuperNerdEndBattleText` · [text/MtMoon1F.asm:55](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoon1F.asm#L55) · `MtMoon1FSuperNerdEndBattleText`

~~~text
My
POKéMON won't do!
~~~

### MtMoon1FSuperNerdAfterBattleText

`_MtMoon1FSuperNerdAfterBattleText` · [text/MtMoon1F.asm:60](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoon1F.asm#L60) · `MtMoon1FSuperNerdAfterBattleText`

~~~text
I have to find
stronger POKéMON.
~~~

### MtMoon1FCooltrainerF2BattleText

`_MtMoon1FCooltrainerF2BattleText` · [text/MtMoon1F.asm:65](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoon1F.asm#L65) · `MtMoon1FCooltrainerF2BattleText`

~~~text
What? I'm waiting
for my friends to
find me here.
~~~

### MtMoon1FCooltrainerF2EndBattleText

`_MtMoon1FCooltrainerF2EndBattleText` · [text/MtMoon1F.asm:71](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoon1F.asm#L71) · `MtMoon1FCooltrainerF2EndBattleText`

~~~text
I lost?
~~~

### MtMoon1FCooltrainerF2AfterBattleText

`_MtMoon1FCooltrainerF2AfterBattleText` · [text/MtMoon1F.asm:75](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoon1F.asm#L75) · `MtMoon1FCooltrainerF2AfterBattleText`

~~~text
I heard there are
some very rare
fossils here.
~~~

### MtMoon1FYoungster2BattleText

`_MtMoon1FYoungster2BattleText` · [text/MtMoon1F.asm:81](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoon1F.asm#L81) · `MtMoon1FYoungster2BattleText`

~~~text
Suspicious men
are in the cave.
What about you?
~~~

### MtMoon1FYoungster2EndBattleText

`_MtMoon1FYoungster2EndBattleText` · [text/MtMoon1F.asm:87](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoon1F.asm#L87) · `MtMoon1FYoungster2EndBattleText`

~~~text
You
got me!
~~~

### MtMoon1FYoungster2AfterBattleText

`_MtMoon1FYoungster2AfterBattleText` · [text/MtMoon1F.asm:92](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoon1F.asm#L92) · `MtMoon1FYoungster2AfterBattleText`

~~~text
I saw them! I'm
sure they're from
TEAM ROCKET!
~~~

### MtMoon1FYoungster3BattleText

`_MtMoon1FYoungster3BattleText` · [text/MtMoon1F.asm:98](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoon1F.asm#L98) · `MtMoon1FYoungster3BattleText`

~~~text
Go through this
cave to get to
CERULEAN CITY!
~~~

### MtMoon1FYoungster3EndBattleText

`_MtMoon1FYoungster3EndBattleText` · [text/MtMoon1F.asm:104](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoon1F.asm#L104) · `MtMoon1FYoungster3EndBattleText`

~~~text
I
lost.
~~~

### MtMoon1FYoungster3AfterBattleText

`_MtMoon1FYoungster3AfterBattleText` · [text/MtMoon1F.asm:109](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoon1F.asm#L109) · `MtMoon1FYoungster3AfterBattleText`

~~~text
ZUBAT is tough!
But, it can be
useful if you
catch one.
~~~

### MtMoon1FBewareZubatSign

`_MtMoon1FBewareZubatSign` · [text/MtMoon1F.asm:116](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoon1F.asm#L116) · `MtMoon1FBewareZubatSign`

~~~text
Beware! ZUBAT is
a blood sucker!
~~~

## Accès et passages

Sources · `data/maps/objects/MtMoon1F.asm` et `data/maps/headers/MtMoon1F.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 14, 35 | Retour dynamique (`LAST_MAP`) | 2 |
| 2 | 15, 35 | Retour dynamique (`LAST_MAP`) | 2 |
| 3 | 5, 5 | [MtMoonB1F](MtMoonB1F.md) | 1 |
| 4 | 17, 11 | [MtMoonB1F](MtMoonB1F.md) | 3 |
| 5 | 25, 15 | [MtMoonB1F](MtMoonB1F.md) | 4 |
