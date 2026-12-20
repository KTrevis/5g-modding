# MrFujisHouse

[Lavanville](../lavanville.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 3, 5 | `MRFUJISHOUSE_SUPER_NERD` | Fixe, sans direction imposée | `TEXT_MRFUJISHOUSE_SUPER_NERD` | [`MrFujisHouseSuperNerdText`](MrFujisHouse.md#mrfujishousesupernerdmrfujiisntheretext) |
| 6, 3 | `MRFUJISHOUSE_LITTLE_GIRL` | Fixe, sud | `TEXT_MRFUJISHOUSE_LITTLE_GIRL` | [`MrFujisHouseLittleGirlText`](MrFujisHouse.md#mrfujishouselittlegirlthisismrfujishousetext) |
| 6, 4 | `MRFUJISHOUSE_PSYDUCK` | Fixe, nord | `TEXT_MRFUJISHOUSE_PSYDUCK` | [`MrFujisHousePsyduckText`](MrFujisHouse.md#mrfujishousepsyducktext) |
| 1, 3 | `MRFUJISHOUSE_NIDORINO` | Fixe, sans direction imposée | `TEXT_MRFUJISHOUSE_NIDORINO` | [`MrFujisHouseNidorinoText`](MrFujisHouse.md#mrfujishousenidorinotext) |
| 3, 1 | `MRFUJISHOUSE_MR_FUJI` · masqué au départ (`TOGGLE_MR_FUJIS_HOUSE_MR_FUJI`) | Fixe, sans direction imposée | `TEXT_MRFUJISHOUSE_MR_FUJI` | [`MrFujisHouseMrFujiText`](MrFujisHouse.md#mrfujishousemrfujiithinkthismayhelpyourquesttext) |
| 3, 3 | `MRFUJISHOUSE_POKEDEX` | Fixe, sans direction imposée | `TEXT_MRFUJISHOUSE_POKEDEX` | [`MrFujisHouseMrFujiPokedexText`](MrFujisHouse.md#mrfujishousemrfujipokedextext) |

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 0, 1 | `PrintMagazinesText` | `SPRITE_FACING_DOWN` |
| 1, 1 | `PrintMagazinesText` | `SPRITE_FACING_DOWN` |
| 7, 1 | `PrintMagazinesText` | `SPRITE_FACING_DOWN` |

## Conditions et déroulement

### `scripts/MrFujisHouse.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| [`MrFujisHouseSuperNerdText`](MrFujisHouse.md#mrfujishousesupernerdmrfujiisntheretext) | 15–20 | Tester `EVENT_RESCUED_MR_FUJI` → actif au départ : `.rescued_mr_fuji` · Texte [`_MrFujisHouseSuperNerdMrFujiIsntHereText`](MrFujisHouse.md#mrfujishousesupernerdmrfujiisntheretext) |
| `MrFujisHouseSuperNerdText.rescued_mr_fuji` | 22–23 | Texte [`_MrFujisHouseSuperNerdMrFujiHadBeenPrayingText`](MrFujisHouse.md#mrfujishousesupernerdmrfujihadbeenprayingtext) |
| [`MrFujisHouseLittleGirlText`](MrFujisHouse.md#mrfujishouselittlegirlthisismrfujishousetext) | 36–41 | Tester `EVENT_RESCUED_MR_FUJI` → actif au départ : `.rescued_mr_fuji` · Texte [`_MrFujisHouseLittleGirlThisIsMrFujisHouseText`](MrFujisHouse.md#mrfujishouselittlegirlthisismrfujishousetext) |
| `MrFujisHouseLittleGirlText.rescued_mr_fuji` | 43–44 | Texte [`_MrFujisHouseLittleGirlPokemonAreNiceToHugText`](MrFujisHouse.md#mrfujishouselittlegirlpokemonarenicetohugtext) |
| [`MrFujisHouseMrFujiText`](MrFujisHouse.md#mrfujishousemrfujiithinkthismayhelpyourquesttext) | 71–82 | Tester `EVENT_GOT_POKE_FLUTE` → actif au départ : `.got_item` · Texte [`_MrFujisHouseMrFujiIThinkThisMayHelpYourQuestText`](MrFujisHouse.md#mrfujishousemrfujiithinkthismayhelpyourquesttext) · Proposer `POKE_FLUTE` × 1 → échec : `.bag_full` · Texte [`_MrFujisHouseMrFujiReceivedPokeFluteText`](MrFujisHouse.md#mrfujishousemrfujireceivedpokeflutetext) + [`_MrFujisHouseMrFujiPokeFluteExplanationText`](MrFujisHouse.md#mrfujishousemrfujipokefluteexplanationtext) · Activer `EVENT_GOT_POKE_FLUTE` |
| `MrFujisHouseMrFujiText.bag_full` | 84–86 | Texte [`_MrFujisHouseMrFujiPokeFluteNoRoomText`](MrFujisHouse.md#mrfujishousemrfujipokeflutenoroomtext) |
| `MrFujisHouseMrFujiText.got_item` | 88–89 | Texte [`_MrFujisHouseMrFujiHasMyFluteHelpedYouText`](MrFujisHouse.md#mrfujishousemrfujihasmyflutehelpedyoutext) |

## Dialogues anglais

### MrFujisHouseSuperNerdMrFujiIsntHereText

`_MrFujisHouseSuperNerdMrFujiIsntHereText` · [text/MrFujisHouse.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MrFujisHouse.asm#L1) · `MrFujisHouseSuperNerdText.MrFujiIsntHereText`

~~~text
That's odd, MR.FUJI
isn't here.
Where'd he go?
~~~

### MrFujisHouseSuperNerdMrFujiHadBeenPrayingText

`_MrFujisHouseSuperNerdMrFujiHadBeenPrayingText` · [text/MrFujisHouse.asm:7](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MrFujisHouse.asm#L7) · `MrFujisHouseSuperNerdText.MrFujiHadBeenPrayingText`

~~~text
MR.FUJI had been
praying alone for
CUBONE's mother.
~~~

### MrFujisHouseLittleGirlThisIsMrFujisHouseText

`_MrFujisHouseLittleGirlThisIsMrFujisHouseText` · [text/MrFujisHouse.asm:13](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MrFujisHouse.asm#L13) · `MrFujisHouseLittleGirlText.ThisIsMrFujisHouseText`

~~~text
This is really
MR.FUJI's house.

He's really kind!

He looks after
abandoned and
orphaned POKéMON!
~~~

### MrFujisHouseLittleGirlPokemonAreNiceToHugText

`_MrFujisHouseLittleGirlPokemonAreNiceToHugText` · [text/MrFujisHouse.asm:24](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MrFujisHouse.asm#L24) · `MrFujisHouseLittleGirlText.PokemonAreNiceToHugText`

~~~text
It's so warm!
POKéMON are so
nice to hug!
~~~

### MrFujisHousePsyduckText

`_MrFujisHousePsyduckText` · [text/MrFujisHouse.asm:30](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MrFujisHouse.asm#L30) · `MrFujisHousePsyduckText`

~~~text
PSYDUCK: Gwappa!
~~~

### MrFujisHouseNidorinoText

`_MrFujisHouseNidorinoText` · [text/MrFujisHouse.asm:34](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MrFujisHouse.asm#L34) · `MrFujisHouseNidorinoText`

~~~text
NIDORINO: Gaoo!
~~~

### MrFujisHouseMrFujiIThinkThisMayHelpYourQuestText

`_MrFujisHouseMrFujiIThinkThisMayHelpYourQuestText` · [text/MrFujisHouse.asm:38](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MrFujisHouse.asm#L38) · `MrFujisHouseMrFujiText.IThinkThisMayHelpYourQuestText`

~~~text
MR.FUJI: <PLAYER>.

Your POKéDEX quest
may fail without
love for your
POKéMON.

I think this may
help your quest.
~~~

### MrFujisHouseMrFujiReceivedPokeFluteText

`_MrFujisHouseMrFujiReceivedPokeFluteText` · [text/MrFujisHouse.asm:50](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MrFujisHouse.asm#L50) · `MrFujisHouseMrFujiText.ReceivedPokeFluteText`

~~~text
<PLAYER> received
a <wStringBuffer>!
~~~

### MrFujisHouseMrFujiPokeFluteExplanationText

`_MrFujisHouseMrFujiPokeFluteExplanationText` · [text/MrFujisHouse.asm:57](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MrFujisHouse.asm#L57) · `MrFujisHouseMrFujiText.ReceivedPokeFluteText`

~~~text
Upon hearing POKé
FLUTE, sleeping
POKéMON will
spring awake.

It works on all
sleeping POKéMON.
~~~

### MrFujisHouseMrFujiPokeFluteNoRoomText

`_MrFujisHouseMrFujiPokeFluteNoRoomText` · [text/MrFujisHouse.asm:69](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MrFujisHouse.asm#L69) · `MrFujisHouseMrFujiText.PokeFluteNoRoomText`

~~~text
You must make
room for this!
~~~

### MrFujisHouseMrFujiHasMyFluteHelpedYouText

`_MrFujisHouseMrFujiHasMyFluteHelpedYouText` · [text/MrFujisHouse.asm:74](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MrFujisHouse.asm#L74) · `MrFujisHouseMrFujiText.HasMyFluteHelpedYouText`

~~~text
MR.FUJI: Has my
FLUTE helped you?
~~~

### MrFujisHouseMrFujiPokedexText

`_MrFujisHouseMrFujiPokedexText` · [text/MrFujisHouse.asm:79](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MrFujisHouse.asm#L79) · `MrFujisHouseMrFujiPokedexText`

~~~text
POKéMON Monthly
Grand Prize
Drawing!

The application
form is...

Gone! It's been
clipped out!
~~~

## Accès et passages

Sources · `data/maps/objects/MrFujisHouse.asm` et `data/maps/headers/MrFujisHouse.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 2, 7 | Retour dynamique (`LAST_MAP`) | 3 |
| 2 | 3, 7 | Retour dynamique (`LAST_MAP`) | 3 |
