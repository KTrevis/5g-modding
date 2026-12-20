# RedsHouse1F

[Bourg Palette](../bourg-palette.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 3, 1 | Décor | — | `TEXT_REDSHOUSE1F_TV` | [`RedsHouse1FTVText`](RedsHouse1F.md#redshouse1ftvstandbymemovietext) |
| 5, 4 | `REDSHOUSE1F_MOM` | Fixe, ouest | `TEXT_REDSHOUSE1F_MOM` | [`RedsHouse1FMomText`](RedsHouse1F.md#redshouse1fmomwakeuptext) |

## Conditions et déroulement

### `scripts/RedsHouse1F.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| [`RedsHouse1FMomText`](RedsHouse1F.md#redshouse1fmomwakeuptext) | 10–16 | Tester `BIT_GOT_STARTER` → actif : `.heal` · Texte [`_RedsHouse1FMomWakeUpText`](RedsHouse1F.md#redshouse1fmomwakeuptext) |
| `RedsHouse1FMomText.heal` | 18 | Vers `RedsHouse1FMomHealScript` |
| `RedsHouse1FMomHealScript` | 27–34 | Texte [`_RedsHouse1FMomYouShouldRestText`](RedsHouse1F.md#redshouse1fmomyoushouldresttext) · Soigner l’équipe |
| `RedsHouse1FMomHealScript.next` | 36–44 | Comparer `wChannelSoundIDs` à `MUSIC_PKMN_HEALED` → égal : `.next` · Texte [`_RedsHouse1FMomLookingGreatText`](RedsHouse1F.md#redshouse1fmomlookinggreattext) |
| [`RedsHouse1FTVText`](RedsHouse1F.md#redshouse1ftvstandbymemovietext) | 54–59 | Texte [`_RedsHouse1FTVWrongSideText`](RedsHouse1F.md#redshouse1ftvwrongsidetext) · Texte [`_RedsHouse1FTVStandByMeMovieText`](RedsHouse1F.md#redshouse1ftvstandbymemovietext) |

## Dialogues anglais

### RedsHouse1FMomWakeUpText

`_RedsHouse1FMomWakeUpText` · [text/RedsHouse1F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RedsHouse1F.asm#L1) · `RedsHouse1FMomText.WakeUpText`

~~~text
MOM: Right.
All boys leave
home some day.
It said so on TV.

PROF.OAK, next
door, is looking
for you.
~~~

### RedsHouse1FMomYouShouldRestText

`_RedsHouse1FMomYouShouldRestText` · [text/RedsHouse1F.asm:12](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RedsHouse1F.asm#L12) · `RedsHouse1FMomYouShouldRestText`

~~~text
MOM: <PLAYER>!
You should take a
quick rest.
~~~

### RedsHouse1FMomLookingGreatText

`_RedsHouse1FMomLookingGreatText` · [text/RedsHouse1F.asm:18](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RedsHouse1F.asm#L18) · `RedsHouse1FMomLookingGreatText`

~~~text
MOM: Oh good!
You and your
POKéMON are
looking great!
Take care now!
~~~

### RedsHouse1FTVStandByMeMovieText

`_RedsHouse1FTVStandByMeMovieText` · [text/RedsHouse1F.asm:26](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RedsHouse1F.asm#L26) · `RedsHouse1FTVText.StandByMeMovieText`

~~~text
There's a movie
on TV. Four boys
are walking on
railroad tracks.

I better go too.
~~~

### RedsHouse1FTVWrongSideText

`_RedsHouse1FTVWrongSideText` · [text/RedsHouse1F.asm:35](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RedsHouse1F.asm#L35) · `RedsHouse1FTVText.WrongSideText`

~~~text
Oops, wrong side.
~~~

## Accès et passages

Sources · `data/maps/objects/RedsHouse1F.asm` et `data/maps/headers/RedsHouse1F.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 2, 7 | Retour dynamique (`LAST_MAP`) | 1 |
| 2 | 3, 7 | Retour dynamique (`LAST_MAP`) | 1 |
| 3 | 7, 1 | [RedsHouse2F](RedsHouse2F.md) | 1 |
