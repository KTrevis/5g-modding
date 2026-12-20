# CeladonHotel

[Céladopole](../celadopole.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 3, 1 | `CELADONHOTEL_GRANNY` | Fixe, sud | `TEXT_CELADONHOTEL_GRANNY` | [`CeladonHotelGrannyText`](CeladonHotel.md#celadonhotelgrannytext) |
| 2, 4 | `CELADONHOTEL_BEAUTY` | Fixe, sans direction imposée | `TEXT_CELADONHOTEL_BEAUTY` | [`CeladonHotelBeautyText`](CeladonHotel.md#celadonhotelbeautytext) |
| 8, 4 | `CELADONHOTEL_SUPER_NERD` | Marche, axe est–ouest | `TEXT_CELADONHOTEL_SUPER_NERD` | [`CeladonHotelSuperNerdText`](CeladonHotel.md#celadonhotelsupernerdtext) |

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 13, 3 | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` |
| 0, 4 | `PrintBenchGuyText` | `SPRITE_FACING_LEFT` |

## Conditions et déroulement

Aucun changement d’état ni déplacement particulier repéré dans le script local. Consulter les interactions et services partagés.

## Dialogues anglais

### CeladonHotelGrannyText

`_CeladonHotelGrannyText` · [text/CeladonHotel.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonHotel.asm#L1) · `CeladonHotelGrannyText`

~~~text
POKéMON? No, this
is a hotel for
people.

We're full up.
~~~

### CeladonHotelBeautyText

`_CeladonHotelBeautyText` · [text/CeladonHotel.asm:9](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonHotel.asm#L9) · `CeladonHotelBeautyText`

~~~text
I'm on vacation
with my brother
and boy friend.

CELADON is such a
pretty city!
~~~

### CeladonHotelSuperNerdText

`_CeladonHotelSuperNerdText` · [text/CeladonHotel.asm:18](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonHotel.asm#L18) · `CeladonHotelSuperNerdText`

~~~text
Why did she bring
her brother?
~~~

## Accès et passages

Sources · `data/maps/objects/CeladonHotel.asm` et `data/maps/headers/CeladonHotel.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 3, 7 | Retour dynamique (`LAST_MAP`) | 13 |
| 2 | 4, 7 | Retour dynamique (`LAST_MAP`) | 13 |
