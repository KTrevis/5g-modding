# FightingDojo

[Safrania](../safrania.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [YES / NO](choix.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 5, 3 | `FIGHTINGDOJO_KARATE_MASTER` | Fixe, sud | `TEXT_FIGHTINGDOJO_KARATE_MASTER` | [`FightingDojoKarateMasterText`](FightingDojo.md#fightingdojokaratemastertext) |
| 3, 4 | `FIGHTINGDOJO_BLACKBELT1` | Fixe, est | `TEXT_FIGHTINGDOJO_BLACKBELT1` | `FightingDojoBlackbelt1Text` |
| 3, 6 | `FIGHTINGDOJO_BLACKBELT2` | Fixe, est | `TEXT_FIGHTINGDOJO_BLACKBELT2` | `FightingDojoBlackbelt2Text` |
| 5, 5 | `FIGHTINGDOJO_BLACKBELT3` | Fixe, ouest | `TEXT_FIGHTINGDOJO_BLACKBELT3` | `FightingDojoBlackbelt3Text` |
| 5, 7 | `FIGHTINGDOJO_BLACKBELT4` | Fixe, ouest | `TEXT_FIGHTINGDOJO_BLACKBELT4` | `FightingDojoBlackbelt4Text` |
| 4, 1 | `FIGHTINGDOJO_HITMONLEE_POKE_BALL` · visible au départ (`TOGGLE_FIGHTING_DOJO_GIFT_1`) | Fixe, sans direction imposée | `TEXT_FIGHTINGDOJO_HITMONLEE_POKE_BALL` | [`FightingDojoHitmonleePokeBallText`](FightingDojo.md#fightingdojohitmonleepokeballtext) |
| 5, 1 | `FIGHTINGDOJO_HITMONCHAN_POKE_BALL` · visible au départ (`TOGGLE_FIGHTING_DOJO_GIFT_2`) | Fixe, sans direction imposée | `TEXT_FIGHTINGDOJO_HITMONCHAN_POKE_BALL` | [`FightingDojoHitmonchanPokeBallText`](FightingDojo.md#fightingdojohitmonchanpokeballtext) |

### Équipes

Niveaux et numéros dans `data/trainers/parties.asm`.

| Dresseur | Classe et numéro | Équipe et niveaux |
| --- | --- | --- |
| `FIGHTINGDOJO_KARATE_MASTER` | `OPP_BLACKBELT` 1 | Hitmonlee 37, Hitmonchan 37 |
| `FIGHTINGDOJO_BLACKBELT1` | `OPP_BLACKBELT` 2 | Mankey 31, Mankey 31, Primeape 31 |
| `FIGHTINGDOJO_BLACKBELT2` | `OPP_BLACKBELT` 3 | Machop 32, Machoke 32 |
| `FIGHTINGDOJO_BLACKBELT3` | `OPP_BLACKBELT` 4 | Primeape 36 |
| `FIGHTINGDOJO_BLACKBELT4` | `OPP_BLACKBELT` 5 | Machop 31, Mankey 31, Primeape 31 |

### Déclenchement des combats

Portée en cases dans la table des rencontres. Une portée nulle ne déclenche pas de combat à distance.

| Acteur | Portée | État | Avant | Fin du combat | Après |
| --- | --- | --- | --- | --- | --- |
| `FIGHTINGDOJO_BLACKBELT1` | 4 | `EVENT_BEAT_FIGHTING_DOJO_TRAINER_0` | [`FightingDojoBlackbelt1BattleText`](FightingDojo.md#fightingdojoblackbelt1battletext) | [`FightingDojoBlackbelt1EndBattleText`](FightingDojo.md#fightingdojoblackbelt1endbattletext) | [`FightingDojoBlackbelt1AfterBattleText`](FightingDojo.md#fightingdojoblackbelt1afterbattletext) |
| `FIGHTINGDOJO_BLACKBELT2` | 4 | `EVENT_BEAT_FIGHTING_DOJO_TRAINER_1` | [`FightingDojoBlackbelt2BattleText`](FightingDojo.md#fightingdojoblackbelt2battletext) | [`FightingDojoBlackbelt2EndBattleText`](FightingDojo.md#fightingdojoblackbelt2endbattletext) | [`FightingDojoBlackbelt2AfterBattleText`](FightingDojo.md#fightingdojoblackbelt2afterbattletext) |
| `FIGHTINGDOJO_BLACKBELT3` | 3 | `EVENT_BEAT_FIGHTING_DOJO_TRAINER_2` | [`FightingDojoBlackbelt3BattleText`](FightingDojo.md#fightingdojoblackbelt3battletext) | [`FightingDojoBlackbelt3EndBattleText`](FightingDojo.md#fightingdojoblackbelt3endbattletext) | [`FightingDojoBlackbelt3AfterBattleText`](FightingDojo.md#fightingdojoblackbelt3afterbattletext) |
| `FIGHTINGDOJO_BLACKBELT4` | 3 | `EVENT_BEAT_FIGHTING_DOJO_TRAINER_3` | [`FightingDojoBlackbelt4BattleText`](FightingDojo.md#fightingdojoblackbelt4battletext) | [`FightingDojoBlackbelt4EndBattleText`](FightingDojo.md#fightingdojoblackbelt4endbattletext) | [`FightingDojoBlackbelt4AfterBattleText`](FightingDojo.md#fightingdojoblackbelt4afterbattletext) |

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 3, 9 | `PrintFightingDojoText` | `SPRITE_FACING_UP` |
| 6, 9 | `PrintFightingDojoText` | `SPRITE_FACING_UP` |
| 4, 0 | `PrintFightingDojoText2` | `SPRITE_FACING_UP` |
| 5, 0 | `PrintFightingDojoText3` | `SPRITE_FACING_UP` |

## Conditions et déroulement

### `scripts/FightingDojo.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `FightingDojoDefaultScript` | 25–54 | Tester `EVENT_DEFEATED_FIGHTING_DOJO` → actif au départ : retour · Tester `EVENT_BEAT_KARATE_MASTER` → actif au départ : retour · Comparer `wYCoord` à `3` → différent : retour · Comparer `wXCoord` à `4` → différent : retour · Orientation `PLAYER_DIR_RIGHT` · Orientation `SPRITE_FACING_LEFT` |
| `FightingDojoDefaultScript` | 25–54 | Texte [`FightingDojoKarateMasterText`](FightingDojo.md#fightingdojokaratemastertext) |
| `FightingDojoKarateMasterPostBattleScript` | 57–69 | Comparer `wIsInBattle` à `LOST_BATTLE` → égal : `FightingDojoResetScripts` · Si zéro → `.already_facing` · Orientation `PLAYER_DIR_RIGHT` · Orientation `SPRITE_FACING_LEFT` |
| `FightingDojoKarateMasterPostBattleScript.already_facing` | 71–81 | Activer `EVENT_BEAT_KARATE_MASTER` à `EVENT_BEAT_FIGHTING_DOJO_TRAINER_3` · Texte [`_FightingDojoKarateMasterIWillGiveYouAPokemonText`](FightingDojo.md#fightingdojokaratemasteriwillgiveyouapokemontext) |
| `FightingDojoTrainerHeader0` | 97 | `EVENT_BEAT_FIGHTING_DOJO_TRAINER_0` · portée 4 · ouverture, fin, après combat → [`_FightingDojoBlackbelt1BattleText`](FightingDojo.md#fightingdojoblackbelt1battletext) / [`_FightingDojoBlackbelt1EndBattleText`](FightingDojo.md#fightingdojoblackbelt1endbattletext) / [`_FightingDojoBlackbelt1AfterBattleText`](FightingDojo.md#fightingdojoblackbelt1afterbattletext) |
| `FightingDojoTrainerHeader1` | 99 | `EVENT_BEAT_FIGHTING_DOJO_TRAINER_1` · portée 4 · ouverture, fin, après combat → [`_FightingDojoBlackbelt2BattleText`](FightingDojo.md#fightingdojoblackbelt2battletext) / [`_FightingDojoBlackbelt2EndBattleText`](FightingDojo.md#fightingdojoblackbelt2endbattletext) / [`_FightingDojoBlackbelt2AfterBattleText`](FightingDojo.md#fightingdojoblackbelt2afterbattletext) |
| `FightingDojoTrainerHeader2` | 101 | `EVENT_BEAT_FIGHTING_DOJO_TRAINER_2` · portée 3 · ouverture, fin, après combat → [`_FightingDojoBlackbelt3BattleText`](FightingDojo.md#fightingdojoblackbelt3battletext) / [`_FightingDojoBlackbelt3EndBattleText`](FightingDojo.md#fightingdojoblackbelt3endbattletext) / [`_FightingDojoBlackbelt3AfterBattleText`](FightingDojo.md#fightingdojoblackbelt3afterbattletext) |
| `FightingDojoTrainerHeader3` | 103–104 | `EVENT_BEAT_FIGHTING_DOJO_TRAINER_3` · portée 3 · ouverture, fin, après combat → [`_FightingDojoBlackbelt4BattleText`](FightingDojo.md#fightingdojoblackbelt4battletext) / [`_FightingDojoBlackbelt4EndBattleText`](FightingDojo.md#fightingdojoblackbelt4endbattletext) / [`_FightingDojoBlackbelt4AfterBattleText`](FightingDojo.md#fightingdojoblackbelt4afterbattletext) |
| [`FightingDojoKarateMasterText`](FightingDojo.md#fightingdojokaratemastertext) | 107–127 | Tester `EVENT_DEFEATED_FIGHTING_DOJO` → actif au départ : `.defeated_dojo` · Tester `EVENT_BEAT_KARATE_MASTER` → actif au départ : `.defeated_master` · Texte [`_FightingDojoKarateMasterText`](FightingDojo.md#fightingdojokaratemastertext) · Texte [`_FightingDojoKarateMasterDefeatedText`](FightingDojo.md#fightingdojokaratemasterdefeatedtext) · Engager le combat · Suite → `FightingDojoKarateMasterPostBattleScript` |
| `FightingDojoKarateMasterText.defeated_dojo` | 129–131 | Texte [`_FightingDojoKarateMasterStayAndTrainWithUsText`](FightingDojo.md#fightingdojokaratemasterstayandtrainwithustext) |
| `FightingDojoKarateMasterText.defeated_master` | 133–134 | Texte [`_FightingDojoKarateMasterIWillGiveYouAPokemonText`](FightingDojo.md#fightingdojokaratemasteriwillgiveyouapokemontext) |
| [`FightingDojoHitmonleePokeBallText`](FightingDojo.md#fightingdojohitmonleepokeballtext) | 227–232 | Tester `EVENT_GOT_HITMONLEE` ou `EVENT_GOT_HITMONCHAN` → aucun : `.GetMon` · Texte [`_FightingDojoBetterNotGetGreedyText`](FightingDojo.md#fightingdojobetternotgetgreedytext) |
| `FightingDojoHitmonleePokeBallText.GetMon` | 234–252 | Texte [`_FightingDojoHitmonleePokeBallText`](FightingDojo.md#fightingdojohitmonleepokeballtext) · Choix oui/non · Lire `wCurrentMenuItem` · Si non nul → `.done` · Proposer Pokémon · Masquer `TOGGLE_FIGHTING_DOJO_GIFT_1` |
| `FightingDojoHitmonleePokeBallText.GetMon` | 234–252 | Activer `EVENT_GOT_HITMONLEE`, `EVENT_DEFEATED_FIGHTING_DOJO` |
| [`FightingDojoHitmonchanPokeBallText`](FightingDojo.md#fightingdojohitmonchanpokeballtext) | 261–266 | Tester `EVENT_GOT_HITMONLEE` ou `EVENT_GOT_HITMONCHAN` → aucun : `.GetMon` · Texte [`_FightingDojoBetterNotGetGreedyText`](FightingDojo.md#fightingdojobetternotgetgreedytext) |
| `FightingDojoHitmonchanPokeBallText.GetMon` | 268–286 | Texte [`_FightingDojoHitmonchanPokeBallText`](FightingDojo.md#fightingdojohitmonchanpokeballtext) · Choix oui/non · Lire `wCurrentMenuItem` · Si non nul → `.done` · Proposer Pokémon · Activer `EVENT_GOT_HITMONCHAN`, `EVENT_DEFEATED_FIGHTING_DOJO` |
| `FightingDojoHitmonchanPokeBallText.GetMon` | 268–286 | Masquer `TOGGLE_FIGHTING_DOJO_GIFT_2` |

## Dialogues anglais

### FightingDojoKarateMasterText

`_FightingDojoKarateMasterText` · [text/FightingDojo.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FightingDojo.asm#L1) · `FightingDojoKarateMasterText.Text`

~~~text
Grunt!

I am the KARATE
MASTER! I am the
LEADER here!

You wish to
challenge us?
Expect no mercy!

Fwaaa!
~~~

### FightingDojoKarateMasterDefeatedText

`_FightingDojoKarateMasterDefeatedText` · [text/FightingDojo.asm:15](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FightingDojo.asm#L15) · `FightingDojoKarateMasterText.DefeatedText`

~~~text
Hwa!
Arrgh! Beaten!
~~~

### FightingDojoKarateMasterIWillGiveYouAPokemonText

`_FightingDojoKarateMasterIWillGiveYouAPokemonText` · [text/FightingDojo.asm:20](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FightingDojo.asm#L20) · `FightingDojoKarateMasterText.IWillGiveYouAPokemonText`

~~~text
Indeed, I have
lost!

But, I beseech
you, do not take
our emblem as
your trophy!

In return, I will
give you a prized
fighting POKéMON!

Choose whichever
one you like!
~~~

### FightingDojoKarateMasterStayAndTrainWithUsText

`_FightingDojoKarateMasterStayAndTrainWithUsText` · [text/FightingDojo.asm:37](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FightingDojo.asm#L37) · `FightingDojoKarateMasterText.StayAndTrainWithUsText`

~~~text
Ho!

Stay and train at
Karate with us!
~~~

### FightingDojoBlackbelt1BattleText

`_FightingDojoBlackbelt1BattleText` · [text/FightingDojo.asm:44](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FightingDojo.asm#L44) · `FightingDojoBlackbelt1BattleText`

~~~text
Hoargh! Take your
shoes off!
~~~

### FightingDojoBlackbelt1EndBattleText

`_FightingDojoBlackbelt1EndBattleText` · [text/FightingDojo.asm:49](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FightingDojo.asm#L49) · `FightingDojoBlackbelt1EndBattleText`

~~~text
I give
up!
~~~

### FightingDojoBlackbelt1AfterBattleText

`_FightingDojoBlackbelt1AfterBattleText` · [text/FightingDojo.asm:54](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FightingDojo.asm#L54) · `FightingDojoBlackbelt1AfterBattleText`

~~~text
You wait 'til you
see our Master!

I'm a small fry
compared to him!
~~~

### FightingDojoBlackbelt2BattleText

`_FightingDojoBlackbelt2BattleText` · [text/FightingDojo.asm:62](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FightingDojo.asm#L62) · `FightingDojoBlackbelt2BattleText`

~~~text
I hear you're
good! Show me!
~~~

### FightingDojoBlackbelt2EndBattleText

`_FightingDojoBlackbelt2EndBattleText` · [text/FightingDojo.asm:67](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FightingDojo.asm#L67) · `FightingDojoBlackbelt2EndBattleText`

~~~text
Judge!
1 point!
~~~

### FightingDojoBlackbelt2AfterBattleText

`_FightingDojoBlackbelt2AfterBattleText` · [text/FightingDojo.asm:72](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FightingDojo.asm#L72) · `FightingDojoBlackbelt2AfterBattleText`

~~~text
Our Master is a
pro fighter!
~~~

### FightingDojoBlackbelt3BattleText

`_FightingDojoBlackbelt3BattleText` · [text/FightingDojo.asm:77](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FightingDojo.asm#L77) · `FightingDojoBlackbelt3BattleText`

~~~text
Nothing tough
frightens me!

I break boulders
for training!
~~~

### FightingDojoBlackbelt3EndBattleText

`_FightingDojoBlackbelt3EndBattleText` · [text/FightingDojo.asm:85](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FightingDojo.asm#L85) · `FightingDojoBlackbelt3EndBattleText`

~~~text
Yow!
Stubbed fingers!
~~~

### FightingDojoBlackbelt3AfterBattleText

`_FightingDojoBlackbelt3AfterBattleText` · [text/FightingDojo.asm:90](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FightingDojo.asm#L90) · `FightingDojoBlackbelt3AfterBattleText`

~~~text
The only thing
that frightens us
is psychic power!
~~~

### FightingDojoBlackbelt4BattleText

`_FightingDojoBlackbelt4BattleText` · [text/FightingDojo.asm:96](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FightingDojo.asm#L96) · `FightingDojoBlackbelt4BattleText`

~~~text
Hoohah!

You're trespassing
in our FIGHTING
DOJO!
~~~

### FightingDojoBlackbelt4EndBattleText

`_FightingDojoBlackbelt4EndBattleText` · [text/FightingDojo.asm:104](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FightingDojo.asm#L104) · `FightingDojoBlackbelt4EndBattleText`

~~~text
Oof!
I give up!
~~~

### FightingDojoBlackbelt4AfterBattleText

`_FightingDojoBlackbelt4AfterBattleText` · [text/FightingDojo.asm:109](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FightingDojo.asm#L109) · `FightingDojoBlackbelt4AfterBattleText`

~~~text
The prime fighters
across the land
train here.
~~~

### FightingDojoHitmonleePokeBallText

`_FightingDojoHitmonleePokeBallText` · [text/FightingDojo.asm:115](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FightingDojo.asm#L115) · `FightingDojoHitmonleePokeBallText.Text`

~~~text
You want the
hard kicking
HITMONLEE?
~~~

### FightingDojoHitmonchanPokeBallText

`_FightingDojoHitmonchanPokeBallText` · [text/FightingDojo.asm:121](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FightingDojo.asm#L121) · `FightingDojoHitmonchanPokeBallText.Text`

~~~text
You want the
piston punching
HITMONCHAN?
~~~

### FightingDojoBetterNotGetGreedyText

`_FightingDojoBetterNotGetGreedyText` · [text/FightingDojo.asm:127](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FightingDojo.asm#L127) · `FightingDojoBetterNotGetGreedyText`

~~~text
Better not get
greedy...
~~~

## Accès et passages

Sources · `data/maps/objects/FightingDojo.asm` et `data/maps/headers/FightingDojo.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 4, 11 | Retour dynamique (`LAST_MAP`) | 2 |
| 2 | 5, 11 | Retour dynamique (`LAST_MAP`) | 2 |
