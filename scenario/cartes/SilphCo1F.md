# SilphCo1F

[Safrania](../safrania.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 4, 2 | `SILPHCO1F_LINK_RECEPTIONIST` · masqué au départ (`TOGGLE_SILPH_CO_1F_RECEPTIONIST`) | Fixe, sud | `TEXT_SILPHCO1F_LINK_RECEPTIONIST` | [`SilphCo1FLinkReceptionistText`](SilphCo1F.md#silphco1flinkreceptionisttext) |

## Conditions et déroulement

### `scripts/SilphCo1F.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `SilphCo1F_Script` | 2–9 | Tester `EVENT_BEAT_SILPH_CO_GIOVANNI` → inactif au départ : retour · Tester puis activer `EVENT_SILPH_CO_RECEPTIONIST_AT_DESK` → actif au départ : retour · Montrer `TOGGLE_SILPH_CO_1F_RECEPTIONIST` |

## Dialogues anglais

### SilphCo1FLinkReceptionistText

`_SilphCo1FLinkReceptionistText` · [text/SilphCo1F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo1F.asm#L1) · `SilphCo1FLinkReceptionistText`

~~~text
Welcome!

The PRESIDENT is
in the boardroom
on 11F!
~~~

## Accès et passages

Sources · `data/maps/objects/SilphCo1F.asm` et `data/maps/headers/SilphCo1F.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 10, 17 | Retour dynamique (`LAST_MAP`) | 6 |
| 2 | 11, 17 | Retour dynamique (`LAST_MAP`) | 6 |
| 3 | 26, 0 | [SilphCo2F](SilphCo2F.md) | 1 |
| 4 | 20, 0 | [SilphCoElevator](SilphCoElevator.md) | 1 |
| 5 | 16, 10 | [SilphCo3F](SilphCo3F.md) | 7 |
