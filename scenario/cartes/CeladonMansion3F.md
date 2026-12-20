# CeladonMansion3F

[Céladopole](../celadopole.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 1, 3 | Décor | — | `TEXT_CELADONMANSION3F_GAME_PROGRAM_PC` | [`CeladonMansion3FGameProgramPCText`](CeladonMansion3F.md#celadonmansion3fgameprogrampctext) |
| 4, 3 | Décor | — | `TEXT_CELADONMANSION3F_PLAYING_GAME_PC` | [`CeladonMansion3FPlayingGamePCText`](CeladonMansion3F.md#celadonmansion3fplayinggamepctext) |
| 1, 6 | Décor | — | `TEXT_CELADONMANSION3F_GAME_SCRIPT_PC` | [`CeladonMansion3FGameScriptPCText`](CeladonMansion3F.md#celadonmansion3fgamescriptpctext) |
| 4, 9 | Décor | — | `TEXT_CELADONMANSION3F_DEV_ROOM_SIGN` | [`CeladonMansion3FDevRoomSignText`](CeladonMansion3F.md#celadonmansion3fdevroomsigntext) |
| 0, 4 | `CELADONMANSION3F_PROGRAMMER` | Fixe, nord | `TEXT_CELADONMANSION3F_PROGRAMMER` | [`CeladonMansion3FProgrammerText`](CeladonMansion3F.md#celadonmansion3fprogrammertext) |
| 3, 4 | `CELADONMANSION3F_GRAPHIC_ARTIST` | Fixe, nord | `TEXT_CELADONMANSION3F_GRAPHIC_ARTIST` | [`CeladonMansion3FGraphicArtistText`](CeladonMansion3F.md#celadonmansion3fgraphicartisttext) |
| 0, 7 | `CELADONMANSION3F_WRITER` | Fixe, nord | `TEXT_CELADONMANSION3F_WRITER` | [`CeladonMansion3FWriterText`](CeladonMansion3F.md#celadonmansion3fwritertext) |
| 2, 3 | `CELADONMANSION3F_GAME_DESIGNER` | Fixe, sans direction imposée | `TEXT_CELADONMANSION3F_GAME_DESIGNER` | [`CeladonMansion3FGameDesignerText`](CeladonMansion3F.md#celadonmansion3fgamedesignertext) |

## Conditions et déroulement

### `scripts/CeladonMansion3F.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| [`CeladonMansion3FGameDesignerText`](CeladonMansion3F.md#celadonmansion3fgamedesignertext) | 28–36 | Compter les indicateurs · Comparer `wNumSetBits` à `NUM_POKEMON - 1` → supérieur ou égal : `.completed_dex` · Texte [`_CeladonMansion3FGameDesignerText`](CeladonMansion3F.md#celadonmansion3fgamedesignertext) |
| `CeladonMansion3FGameDesignerText.completed_dex` | 38 | Texte [`_CeladonMansion3FGameDesignerCompletedDexText`](CeladonMansion3F.md#celadonmansion3fgamedesignercompleteddextext) |
| `CeladonMansion3FGameDesignerText.CompletedDexText` | 48–54 | Afficher le diplôme |

## Dialogues anglais

### CeladonMansion3FProgrammerText

`_CeladonMansion3FProgrammerText` · [text/CeladonMansion3F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMansion3F.asm#L1) · `CeladonMansion3FProgrammerText`

~~~text
Me? I'm the
programmer!
~~~

### CeladonMansion3FGraphicArtistText

`_CeladonMansion3FGraphicArtistText` · [text/CeladonMansion3F.asm:6](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMansion3F.asm#L6) · `CeladonMansion3FGraphicArtistText`

~~~text
I'm the graphic
artist!
I drew you!
~~~

### CeladonMansion3FWriterText

`_CeladonMansion3FWriterText` · [text/CeladonMansion3F.asm:12](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMansion3F.asm#L12) · `CeladonMansion3FWriterText`

~~~text
I wrote the story!
Isn't ERIKA cute?

I like MISTY a
lot too!

Oh, and SABRINA,
I like her!
~~~

### CeladonMansion3FGameDesignerText

`_CeladonMansion3FGameDesignerText` · [text/CeladonMansion3F.asm:23](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMansion3F.asm#L23) · `CeladonMansion3FGameDesignerText.Text`

~~~text
Is that right?

I'm the game
designer!

Filling up your
POKéDEX is tough,
but don't quit!

When you finish,
come tell me!
~~~

### CeladonMansion3FGameDesignerCompletedDexText

`_CeladonMansion3FGameDesignerCompletedDexText` · [text/CeladonMansion3F.asm:37](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMansion3F.asm#L37) · `CeladonMansion3FGameDesignerText.CompletedDexText`

~~~text
Wow! Excellent!
You completed
your POKéDEX!
Congratulations!
...
~~~

### CeladonMansion3FGameProgramPCText

`_CeladonMansion3FGameProgramPCText` · [text/CeladonMansion3F.asm:45](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMansion3F.asm#L45) · `CeladonMansion3FGameProgramPCText`

~~~text
It's the game
program! Messing
with it could bug
out the game!
~~~

### CeladonMansion3FPlayingGamePCText

`_CeladonMansion3FPlayingGamePCText` · [text/CeladonMansion3F.asm:52](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMansion3F.asm#L52) · `CeladonMansion3FPlayingGamePCText`

~~~text
Someone's playing
a game instead of
working!
~~~

### CeladonMansion3FGameScriptPCText

`_CeladonMansion3FGameScriptPCText` · [text/CeladonMansion3F.asm:58](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMansion3F.asm#L58) · `CeladonMansion3FGameScriptPCText`

~~~text
It's the script!
Better not look
at the ending!
~~~

### CeladonMansion3FDevRoomSignText

`_CeladonMansion3FDevRoomSignText` · [text/CeladonMansion3F.asm:64](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMansion3F.asm#L64) · `CeladonMansion3FDevRoomSignText`

~~~text
GAME FREAK
Development Room
~~~

## Accès et passages

Sources · `data/maps/objects/CeladonMansion3F.asm` et `data/maps/headers/CeladonMansion3F.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 6, 1 | [CeladonMansion2F](CeladonMansion2F.md) | 1 |
| 2 | 7, 1 | [CeladonMansionRoof](CeladonMansionRoof.md) | 1 |
| 3 | 2, 1 | [CeladonMansionRoof](CeladonMansionRoof.md) | 2 |
| 4 | 4, 1 | [CeladonMansion2F](CeladonMansion2F.md) | 4 |
