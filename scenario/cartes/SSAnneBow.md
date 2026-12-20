# SSAnneBow

[Carmin sur Mer](../carmin.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 5, 2 | `SSANNEBOW_SUPER_NERD` | Fixe, nord | `TEXT_SSANNEBOW_SUPER_NERD` | [`SSAnneBowSuperNerdText`](SSAnneBow.md#ssannebowsupernerdtext) |
| 4, 9 | `SSANNEBOW_SAILOR1` | Fixe, sans direction imposée | `TEXT_SSANNEBOW_SAILOR1` | [`SSAnneBowSailor1Text`](SSAnneBow.md#ssannebowsailor1text) |
| 7, 11 | `SSANNEBOW_COOLTRAINER_M` | Fixe, sans direction imposée | `TEXT_SSANNEBOW_COOLTRAINER_M` | [`SSAnneBowCooltrainerMText`](SSAnneBow.md#ssannebowcooltrainermtext) |
| 4, 4 | `SSANNEBOW_SAILOR2` | Fixe, sud | `TEXT_SSANNEBOW_SAILOR2` | `SSAnneBowSailor2Text` |
| 10, 8 | `SSANNEBOW_SAILOR3` | Fixe, nord | `TEXT_SSANNEBOW_SAILOR3` | `SSAnneBowSailor3Text` |

### Équipes

Niveaux et numéros dans `data/trainers/parties.asm`.

| Dresseur | Classe et numéro | Équipe et niveaux |
| --- | --- | --- |
| `SSANNEBOW_SAILOR2` | `OPP_SAILOR` 1 | Machop 18, Shellder 18 |
| `SSANNEBOW_SAILOR3` | `OPP_SAILOR` 2 | Machop 17, Tentacool 17 |

### Déclenchement des combats

Portée en cases dans la table des rencontres. Une portée nulle ne déclenche pas de combat à distance.

| Acteur | Portée | État | Avant | Fin du combat | Après |
| --- | --- | --- | --- | --- | --- |
| `SSANNEBOW_SAILOR2` | 3 | `EVENT_BEAT_SS_ANNE_5_TRAINER_0` | [`SSAnneBowSailor2BattleText`](SSAnneBow.md#ssannebowsailor2battletext) | [`SSAnneBowSailor2EndBattleText`](SSAnneBow.md#ssannebowsailor2endbattletext) | [`SSAnneBowSailor2AfterBattleText`](SSAnneBow.md#ssannebowsailor2afterbattletext) |
| `SSANNEBOW_SAILOR3` | 3 | `EVENT_BEAT_SS_ANNE_5_TRAINER_1` | [`SSAnneBowSailor3BattleText`](SSAnneBow.md#ssannebowsailor3battletext) | [`SSAnneBowSailor3EndBattleText`](SSAnneBow.md#ssannebowsailor3endbattletext) | [`SSAnneBowSailor3AfterBattleText`](SSAnneBow.md#ssannebowsailor3afterbattletext) |

## Conditions et déroulement

### `scripts/SSAnneBow.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `SSAnne5TrainerHeader0` | 27 | `EVENT_BEAT_SS_ANNE_5_TRAINER_0` · portée 3 · ouverture, fin, après combat → [`_SSAnneBowSailor2BattleText`](SSAnneBow.md#ssannebowsailor2battletext) / [`_SSAnneBowSailor2EndBattleText`](SSAnneBow.md#ssannebowsailor2endbattletext) / [`_SSAnneBowSailor2AfterBattleText`](SSAnneBow.md#ssannebowsailor2afterbattletext) |
| `SSAnne5TrainerHeader1` | 29–30 | `EVENT_BEAT_SS_ANNE_5_TRAINER_1` · portée 3 · ouverture, fin, après combat → [`_SSAnneBowSailor3BattleText`](SSAnneBow.md#ssannebowsailor3battletext) / [`_SSAnneBowSailor3EndBattleText`](SSAnneBow.md#ssannebowsailor3endbattletext) / [`_SSAnneBowSailor3AfterBattleText`](SSAnneBow.md#ssannebowsailor3afterbattletext) |

## Dialogues anglais

### SSAnneBowSuperNerdText

`_SSAnneBowSuperNerdText` · [text/SSAnneBow.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnneBow.asm#L1) · `SSAnneBowSuperNerdText`

~~~text
The party's over.
The ship will be
departing soon.
~~~

### SSAnneBowSailor1Text

`_SSAnneBowSailor1Text` · [text/SSAnneBow.asm:7](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnneBow.asm#L7) · `SSAnneBowSailor1Text`

~~~text
Scrubbing decks
is hard work!
~~~

### SSAnneBowCooltrainerMText

`_SSAnneBowCooltrainerMText` · [text/SSAnneBow.asm:12](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnneBow.asm#L12) · `SSAnneBowCooltrainerMText`

~~~text
Urf. I feel ill.

I stepped out to
get some air.
~~~

### SSAnneBowSailor2BattleText

`_SSAnneBowSailor2BattleText` · [text/SSAnneBow.asm:19](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnneBow.asm#L19) · `SSAnneBowSailor2BattleText`

~~~text
Hey matey!

Let's do a little
jig!
~~~

### SSAnneBowSailor2EndBattleText

`_SSAnneBowSailor2EndBattleText` · [text/SSAnneBow.asm:26](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnneBow.asm#L26) · `SSAnneBowSailor2EndBattleText`

~~~text
You're
impressive!
~~~

### SSAnneBowSailor2AfterBattleText

`_SSAnneBowSailor2AfterBattleText` · [text/SSAnneBow.asm:31](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnneBow.asm#L31) · `SSAnneBowSailor2AfterBattleText`

~~~text
How many kinds of
POKéMON do you
think there are?
~~~

### SSAnneBowSailor3BattleText

`_SSAnneBowSailor3BattleText` · [text/SSAnneBow.asm:37](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnneBow.asm#L37) · `SSAnneBowSailor3BattleText`

~~~text
Ahoy there!
Are you seasick?
~~~

### SSAnneBowSailor3EndBattleText

`_SSAnneBowSailor3EndBattleText` · [text/SSAnneBow.asm:42](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnneBow.asm#L42) · `SSAnneBowSailor3EndBattleText`

~~~text
I was
just careless!
~~~

### SSAnneBowSailor3AfterBattleText

`_SSAnneBowSailor3AfterBattleText` · [text/SSAnneBow.asm:47](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnneBow.asm#L47) · `SSAnneBowSailor3AfterBattleText`

~~~text
My Pa said there
are 100 kinds of
POKéMON. I think
there are more.
~~~

## Accès et passages

Sources · `data/maps/objects/SSAnneBow.asm` et `data/maps/headers/SSAnneBow.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 13, 6 | [SSAnne3F](SSAnne3F.md) | 1 |
| 2 | 13, 7 | [SSAnne3F](SSAnne3F.md) | 1 |
