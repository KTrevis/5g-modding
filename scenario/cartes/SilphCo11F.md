# SilphCo11F

[Safrania](../safrania.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 7, 5 | `SILPHCO11F_SILPH_PRESIDENT` | Fixe, sud | `TEXT_SILPHCO11F_SILPH_PRESIDENT` | [`SilphCo11FSilphPresidentText`](SilphCo11F.md#silphco11fsilphpresidenttext) |
| 10, 5 | `SILPHCO11F_BEAUTY` | Fixe, sud | `TEXT_SILPHCO11F_BEAUTY` | [`SilphCo11FBeautyText`](SilphCo11F.md#silphco11fbeautytext) |
| 6, 9 | `SILPHCO11F_GIOVANNI` · visible au départ (`TOGGLE_SILPH_CO_11F_1`) | Fixe, sud | `TEXT_SILPHCO11F_GIOVANNI` | [`SilphCo11FGiovanniText`](SilphCo11F.md#silphco11fgiovannitext) |
| 3, 16 | `SILPHCO11F_ROCKET1` · visible au départ (`TOGGLE_SILPH_CO_11F_2`) | Fixe, nord | `TEXT_SILPHCO11F_ROCKET1` | `SilphCo11FRocket1Text` |
| 15, 9 | `SILPHCO11F_ROCKET2` · visible au départ (`TOGGLE_SILPH_CO_11F_3`) | Fixe, nord | `TEXT_SILPHCO11F_ROCKET2` | `SilphCo11FRocket2Text` |

### Équipes

Niveaux et numéros dans `data/trainers/parties.asm`.

| Dresseur | Classe et numéro | Équipe et niveaux |
| --- | --- | --- |
| `SILPHCO11F_GIOVANNI` | `OPP_GIOVANNI` 2 | Nidorino 37, Kangaskhan 35, Rhyhorn 37, Nidoqueen 41 |
| `SILPHCO11F_ROCKET1` | `OPP_ROCKET` 41 | Cubone 32, Drowzee 32, Marowak 32 |
| `SILPHCO11F_ROCKET2` | `OPP_ROCKET` 40 | Rattata 25, Rattata 25, Zubat 25, Rattata 25, Ekans 25 |

### Déclenchement des combats

Portée en cases dans la table des rencontres. Une portée nulle ne déclenche pas de combat à distance.

| Acteur | Portée | État | Avant | Fin du combat | Après |
| --- | --- | --- | --- | --- | --- |
| `SILPHCO11F_ROCKET1` | 4 | `EVENT_BEAT_SILPH_CO_11F_TRAINER_0` | [`SilphCo11FRocket1BattleText`](SilphCo11F.md#silphco11frocket1battletext) | [`SilphCo11FRocket1EndBattleText`](SilphCo11F.md#silphco11frocket1endbattletext) | [`SilphCo11FRocket1AfterBattleText`](SilphCo11F.md#silphco11frocket1afterbattletext) |
| `SILPHCO11F_ROCKET2` | 3 | `EVENT_BEAT_SILPH_CO_11F_TRAINER_1` | [`SilphCo11FRocket2BattleText`](SilphCo11F.md#silphco11frocket2battletext) | [`SilphCo11FRocket2EndBattleText`](SilphCo11F.md#silphco11frocket2endbattletext) | [`SilphCo11FRocket2AfterBattleText`](SilphCo11F.md#silphco11frocket2afterbattletext) |

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 10, 12 | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` |

## Conditions et déroulement

### `scripts/SilphCo11F.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `SilphCo11F_Script` | 2–9 | Vers `SilphCo11FGateCallbackScript` |
| `SilphCo11FGateCallbackScript` | 12–24 | Voir `SilphCo11GateCoords` · Vers `SilphCo11F_SetCardKeyDoorYScript` · Vers `SilphCo11FSetUnlockedDoorEventScript` · Tester `EVENT_SILPH_CO_11_UNLOCKED_DOOR` → actif au départ : retour · Modifier le décor |
| `SilphCo11GateCoords` | 27–28 | Cases (3, 6) |
| `SilphCo11F_SetCardKeyDoorYScript.loop_check_doors` | 41–51 | Comparer `hli` à `$ff` → égal : `.exit_loop` · Vers `.loop_check_doors` |
| `SilphCo11FSetUnlockedDoorEventScript` | 67–71 | Activer `EVENT_SILPH_CO_11_UNLOCKED_DOOR` |
| `SilphCo11FTeamRocketLeavesScript.hide_loop` | 76–83 | Comparer `hli` à `$ff` → égal : `.done_hiding` · Vers `.hide_loop` |
| `SilphCo11FTeamRocketLeavesScript.show_loop` | 87–94 | Comparer `hli` à `-1` → égal : retour · Vers `.show_loop` |
| `SilphCo11FDefaultScript` | 167–187 | Tester `EVENT_BEAT_SILPH_CO_GIOVANNI` → actif au départ : retour · Voir `.PlayerCoordsArray` · Tester la position → hors zone : `CheckFightingMapTrainers` · Texte [`_SilphCo11FGiovanniText`](SilphCo11F.md#silphco11fgiovannitext) · Voir `.GiovanniMovement` · Déplacer le PNJ |
| `SilphCo11FDefaultScript` | 167–187 | Suite → `SilphCo11FGiovanniBattleFacingScript` · Vers `SilphCo11FSetCurScript` |
| `SilphCo11FDefaultScript.PlayerCoordsArray` | 190–192 | Cases (6, 13), (7, 12) |
| `SilphCo11FDefaultScript.GiovanniMovement` | 195–198 | PNJ ↓×3 |
| `SilphCo11FGiovanniAfterBattleScript` | 209–217 | Comparer `wIsInBattle` à `LOST_BATTLE` → égal : `SilphCo11FResetCurScript` · Comparer `wSavedCoordIndex` à `1` → égal : `.face_player_up` · Orientation `PLAYER_DIR_LEFT` · Orientation `SPRITE_FACING_RIGHT` · Vers `.continue` |
| `SilphCo11FGiovanniAfterBattleScript.face_player_up` | 219–220 | Orientation `PLAYER_DIR_UP` · Orientation `SPRITE_FACING_DOWN` |
| `SilphCo11FGiovanniAfterBattleScript.continue` | 222–236 | Vers `SilphCo11FSetPlayerAndSpriteFacingDirectionScript` · Texte [`_SilphCo11FGiovanniYouRuinedOurPlansText`](SilphCo11F.md#silphco11fgiovanniyouruinedourplanstext) · Vers `SilphCo11FTeamRocketLeavesScript` · Activer `EVENT_BEAT_SILPH_CO_GIOVANNI` · Vers `SilphCo11FSetCurScript` |
| `SilphCo11FGiovanniBattleFacingScript` | 239–250 | Comparer `wSavedCoordIndex` à `1` → égal : `.face_player_up` · Orientation `PLAYER_DIR_LEFT` · Orientation `SPRITE_FACING_RIGHT` · Vers `.continue` |
| `SilphCo11FGiovanniBattleFacingScript.face_player_up` | 252–253 | Orientation `PLAYER_DIR_UP` · Orientation `SPRITE_FACING_DOWN` |
| `SilphCo11FGiovanniBattleFacingScript.continue` | 255–258 | Vers `SilphCo11FSetPlayerAndSpriteFacingDirectionScript` · Suite → `SilphCo11FGiovanniStartBattleScript` · Vers `SilphCo11FSetCurScript` |
| `SilphCo11FGiovanniStartBattleScript` | 261–274 | Texte [`_SilphCo11FGiovanniILostAgainText`](SilphCo11F.md#silphco11fgiovanniilostagaintext) · Engager le combat · Suite → `SilphCo11FGiovanniAfterBattleScript` · Vers `SilphCo11FSetCurScript` |
| `SilphCo11TrainerHeader0` | 288 | `EVENT_BEAT_SILPH_CO_11F_TRAINER_0` · portée 4 · ouverture, fin, après combat → [`_SilphCo11FRocket1BattleText`](SilphCo11F.md#silphco11frocket1battletext) / [`_SilphCo11FRocket1EndBattleText`](SilphCo11F.md#silphco11frocket1endbattletext) / [`_SilphCo11FRocket1AfterBattleText`](SilphCo11F.md#silphco11frocket1afterbattletext) |
| `SilphCo11TrainerHeader1` | 290–291 | `EVENT_BEAT_SILPH_CO_11F_TRAINER_1` · portée 3 · ouverture, fin, après combat → [`_SilphCo11FRocket2BattleText`](SilphCo11F.md#silphco11frocket2battletext) / [`_SilphCo11FRocket2EndBattleText`](SilphCo11F.md#silphco11frocket2endbattletext) / [`_SilphCo11FRocket2AfterBattleText`](SilphCo11F.md#silphco11frocket2afterbattletext) |
| [`SilphCo11FSilphPresidentText`](SilphCo11F.md#silphco11fsilphpresidenttext) | 294–305 | Tester `EVENT_GOT_MASTER_BALL` → actif au départ : `.got_item` · Texte [`_SilphCo11FSilphPresidentText`](SilphCo11F.md#silphco11fsilphpresidenttext) · Proposer `MASTER_BALL` × 1 → échec : `.bag_full` · Texte [`_SilphCo11FSilphPresidentReceivedMasterBallText`](SilphCo11F.md#silphco11fsilphpresidentreceivedmasterballtext) · Activer `EVENT_GOT_MASTER_BALL` |
| `SilphCo11FSilphPresidentText.bag_full` | 307–309 | Texte [`_SilphCo11FSilphPresidentNoRoomText`](SilphCo11F.md#silphco11fsilphpresidentnoroomtext) |
| `SilphCo11FSilphPresidentText.got_item` | 311–312 | Texte [`_SilphCo11FSilphPresidentMasterBallDescriptionText`](SilphCo11F.md#silphco11fsilphpresidentmasterballdescriptiontext) |
| [`SilphCo11FPorygonText`](SilphCo11F.md#silphco11fporygontext) | 386–391 | Texte [`_SilphCo11FPorygonText`](SilphCo11F.md#silphco11fporygontext) |

## Dialogues anglais

### SilphCo11FSilphPresidentText

`_SilphCo11FSilphPresidentText` · [text/SilphCo11F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo11F.asm#L1) · `SilphCo11FSilphPresidentText.Text`

~~~text
PRESIDENT: Thank
you for saving
SILPH!

I will never
forget you saved
us in our moment
of peril!

I have to thank
you in some way!

Because I am rich,
I can give you
anything!

Here, maybe this
will do!
~~~

### SilphCo11FSilphPresidentReceivedMasterBallText

`_SilphCo11FSilphPresidentReceivedMasterBallText` · [text/SilphCo11F.asm:22](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo11F.asm#L22) · `SilphCo11FSilphPresidentText.ReceivedMasterBallText`

~~~text
<PLAYER> got a
<wStringBuffer>!
~~~

### SilphCo11FSilphPresidentMasterBallDescriptionText

`_SilphCo11FSilphPresidentMasterBallDescriptionText` · [text/SilphCo11F.asm:29](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo11F.asm#L29) · `SilphCo11FSilphPresidentText.MasterBallDescriptionText`

~~~text
PRESIDENT: You
can't buy that
anywhere!

It's our secret
prototype MASTER
BALL!

It will catch any
POKéMON without
fail!

You should be
quiet about using
it, though.
~~~

### SilphCo11FSilphPresidentNoRoomText

`_SilphCo11FSilphPresidentNoRoomText` · [text/SilphCo11F.asm:47](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo11F.asm#L47) · `SilphCo11FSilphPresidentText.NoRoomText`

~~~text
You have no
room for this.
~~~

### SilphCo11FBeautyText

`_SilphCo11FBeautyText` · [text/SilphCo11F.asm:52](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo11F.asm#L52) · `SilphCo11FBeautyText`

~~~text
SECRETARY: Thank
you for rescuing
all of us!

We admire your
courage.
~~~

### SilphCo11FGiovanniText

`_SilphCo11FGiovanniText` · [text/SilphCo11F.asm:61](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo11F.asm#L61) · `SilphCo11FGiovanniText`

~~~text
Ah <PLAYER>!
So we meet again!

The PRESIDENT and
I are discussing
a vital business
proposition.

Keep your nose
out of grown-up
matters...

Or, experience a
world of pain!
~~~

### SilphCo11FGiovanniILostAgainText

`_SilphCo11FGiovanniILostAgainText` · [text/SilphCo11F.asm:78](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo11F.asm#L78) · `SilphCo11FGiovanniILostAgainText`

~~~text
Arrgh!!
I lost again!?
~~~

### SilphCo11FGiovanniYouRuinedOurPlansText

`_SilphCo11FGiovanniYouRuinedOurPlansText` · [text/SilphCo11F.asm:83](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo11F.asm#L83) · `SilphCo11FGiovanniYouRuinedOurPlansText`

~~~text
Blast it all!
You ruined our
plans for SILPH!

But, TEAM ROCKET
will never fall!

<PLAYER>! Never
forget that all
POKéMON exist
for TEAM ROCKET!

I must go, but I
shall return!
~~~

### SilphCo11FRocket1BattleText

`_SilphCo11FRocket1BattleText` · [text/SilphCo11F.asm:100](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo11F.asm#L100) · `SilphCo11FRocket1BattleText`

~~~text
Stop right there!
Don't you move!
~~~

### SilphCo11FRocket1EndBattleText

`_SilphCo11FRocket1EndBattleText` · [text/SilphCo11F.asm:105](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo11F.asm#L105) · `SilphCo11FRocket1EndBattleText`

~~~text
Don't...
Please!
~~~

### SilphCo11FRocket1AfterBattleText

`_SilphCo11FRocket1AfterBattleText` · [text/SilphCo11F.asm:110](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo11F.asm#L110) · `SilphCo11FRocket1AfterBattleText`

~~~text
So, you want to
see my BOSS?
~~~

### SilphCo11FRocket2BattleText

`_SilphCo11FRocket2BattleText` · [text/SilphCo11F.asm:115](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo11F.asm#L115) · `SilphCo11FRocket2BattleText`

~~~text
Halt! Do you have
an appointment
with my BOSS?
~~~

### SilphCo11FRocket2EndBattleText

`_SilphCo11FRocket2EndBattleText` · [text/SilphCo11F.asm:121](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo11F.asm#L121) · `SilphCo11FRocket2EndBattleText`

~~~text
Gaah!
Demolished!
~~~

### SilphCo11FRocket2AfterBattleText

`_SilphCo11FRocket2AfterBattleText` · [text/SilphCo11F.asm:126](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo11F.asm#L126) · `SilphCo11FRocket2AfterBattleText`

~~~text
Watch your step,
my BOSS likes his
POKéMON tough!
~~~

### SilphCo11FPorygonText

`_SilphCo11FPorygonText` · [text/SilphCo11F.asm:132](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo11F.asm#L132) · `SilphCo11FPorygonText.Text`

~~~text
The monitor has
POKéMON on it!
~~~

## Accès et passages

Sources · `data/maps/objects/SilphCo11F.asm` et `data/maps/headers/SilphCo11F.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 9, 0 | [SilphCo10F](SilphCo10F.md) | 2 |
| 2 | 13, 0 | [SilphCoElevator](SilphCoElevator.md) | 1 |
| 3 | 5, 5 | Retour dynamique (`LAST_MAP`) | 10 |
| 4 | 3, 2 | [SilphCo7F](SilphCo7F.md) | 4 |
