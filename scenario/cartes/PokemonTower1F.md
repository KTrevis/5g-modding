# PokemonTower1F

[Lavanville](../lavanville.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 15, 13 | `POKEMONTOWER1F_RECEPTIONIST` | Fixe, nord | `TEXT_POKEMONTOWER1F_RECEPTIONIST` | [`PokemonTower1FReceptionistText`](PokemonTower1F.md#pokemontower1freceptionisttext) |
| 6, 8 | `POKEMONTOWER1F_MIDDLE_AGED_WOMAN` | Fixe, sans direction imposée | `TEXT_POKEMONTOWER1F_MIDDLE_AGED_WOMAN` | [`PokemonTower1FMiddleAgedWomanText`](PokemonTower1F.md#pokemontower1fmiddleagedwomantext) |
| 8, 12 | `POKEMONTOWER1F_BALDING_GUY` | Fixe, sans direction imposée | `TEXT_POKEMONTOWER1F_BALDING_GUY` | [`PokemonTower1FBaldingGuyText`](PokemonTower1F.md#pokemontower1fbaldingguytext) |
| 13, 7 | `POKEMONTOWER1F_GIRL` | Fixe, sans direction imposée | `TEXT_POKEMONTOWER1F_GIRL` | [`PokemonTower1FGirlText`](PokemonTower1F.md#pokemontower1fgirltext) |
| 17, 7 | `POKEMONTOWER1F_CHANNELER` | Fixe, ouest | `TEXT_POKEMONTOWER1F_CHANNELER` | [`PokemonTower1FChannelerText`](PokemonTower1F.md#pokemontower1fchannelertext) |

## Conditions et déroulement

Aucun changement d’état ni déplacement particulier repéré dans le script local. Consulter les interactions et services partagés.

## Dialogues anglais

### PokemonTower1FReceptionistText

`_PokemonTower1FReceptionistText` · [text/PokemonTower1F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower1F.asm#L1) · `PokemonTower1FReceptionistText`

~~~text
POKéMON TOWER was
erected in the
memory of POKéMON
that had died.
~~~

### PokemonTower1FMiddleAgedWomanText

`_PokemonTower1FMiddleAgedWomanText` · [text/PokemonTower1F.asm:8](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower1F.asm#L8) · `PokemonTower1FMiddleAgedWomanText`

~~~text
Did you come to
pay respects?
Bless you!
~~~

### PokemonTower1FBaldingGuyText

`_PokemonTower1FBaldingGuyText` · [text/PokemonTower1F.asm:14](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower1F.asm#L14) · `PokemonTower1FBaldingGuyText`

~~~text
I came to pray
for my CLEFAIRY.

Sniff! I can't
stop crying...
~~~

### PokemonTower1FGirlText

`_PokemonTower1FGirlText` · [text/PokemonTower1F.asm:22](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower1F.asm#L22) · `PokemonTower1FGirlText`

~~~text
My GROWLITHE...
Why did you die?
~~~

### PokemonTower1FChannelerText

`_PokemonTower1FChannelerText` · [text/PokemonTower1F.asm:27](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower1F.asm#L27) · `PokemonTower1FChannelerText`

~~~text
I am a CHANNELER!
There are spirits
up to mischief!
~~~

## Accès et passages

Sources · `data/maps/objects/PokemonTower1F.asm` et `data/maps/headers/PokemonTower1F.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 10, 17 | Retour dynamique (`LAST_MAP`) | 2 |
| 2 | 11, 17 | Retour dynamique (`LAST_MAP`) | 2 |
| 3 | 18, 9 | [PokemonTower2F](PokemonTower2F.md) | 2 |
