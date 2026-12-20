# MtMoonB2F

[Routes 3 et 4](../mont-selenite.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [`_FoundItemText`](text_1.md#founditemtext) · [YES / NO](choix.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 12, 8 | `MTMOONB2F_SUPER_NERD` | Fixe, est | `TEXT_MTMOONB2F_SUPER_NERD` | `MtMoonB2FSuperNerdText` |
| 11, 16 | `MTMOONB2F_ROCKET1` | Fixe, sud | `TEXT_MTMOONB2F_ROCKET1` | `MtMoonB2FRocket1Text` |
| 15, 22 | `MTMOONB2F_ROCKET2` | Fixe, sud | `TEXT_MTMOONB2F_ROCKET2` | `MtMoonB2FRocket2Text` |
| 29, 11 | `MTMOONB2F_ROCKET3` | Fixe, nord | `TEXT_MTMOONB2F_ROCKET3` | `MtMoonB2FRocket3Text` |
| 29, 17 | `MTMOONB2F_ROCKET4` | Fixe, ouest | `TEXT_MTMOONB2F_ROCKET4` | `MtMoonB2FRocket4Text` |
| 12, 6 | `MTMOONB2F_DOME_FOSSIL` · visible au départ (`TOGGLE_MT_MOON_B2F_FOSSIL_1`) | Fixe, sans direction imposée | `TEXT_MTMOONB2F_DOME_FOSSIL` | [`MtMoonB2FDomeFossilText`](MtMoonB2F.md#mtmoonb2fdomefossilyouwanttext) |
| 13, 6 | `MTMOONB2F_HELIX_FOSSIL` · visible au départ (`TOGGLE_MT_MOON_B2F_FOSSIL_2`) | Fixe, sans direction imposée | `TEXT_MTMOONB2F_HELIX_FOSSIL` | [`MtMoonB2FHelixFossilText`](MtMoonB2F.md#mtmoonb2fhelixfossilyouwanttext) |
| 25, 21 | `MTMOONB2F_HP_UP` · visible au départ (`TOGGLE_MT_MOON_B2F_ITEM_1`) · objet `HP_UP` | Fixe, sans direction imposée | `TEXT_MTMOONB2F_HP_UP` | `PickUpItemText` |
| 29, 5 | `MTMOONB2F_TM_MEGA_PUNCH` · visible au départ (`TOGGLE_MT_MOON_B2F_ITEM_2`) · objet `TM_MEGA_PUNCH` | Fixe, sans direction imposée | `TEXT_MTMOONB2F_TM_MEGA_PUNCH` | `PickUpItemText` |

### Équipes

Niveaux et numéros dans `data/trainers/parties.asm`.

| Dresseur | Classe et numéro | Équipe et niveaux |
| --- | --- | --- |
| `MTMOONB2F_SUPER_NERD` | `OPP_SUPER_NERD` 2 | Grimer 12, Voltorb 12, Koffing 12 |
| `MTMOONB2F_ROCKET1` | `OPP_ROCKET` 1 | Rattata 13, Zubat 13 |
| `MTMOONB2F_ROCKET2` | `OPP_ROCKET` 2 | Sandshrew 11, Rattata 11, Zubat 11 |
| `MTMOONB2F_ROCKET3` | `OPP_ROCKET` 3 | Zubat 12, Ekans 12 |
| `MTMOONB2F_ROCKET4` | `OPP_ROCKET` 4 | Raticate 16 |

### Déclenchement des combats

Portée en cases dans la table des rencontres. Une portée nulle ne déclenche pas de combat à distance.

| Acteur | Portée | État | Avant | Fin du combat | Après |
| --- | --- | --- | --- | --- | --- |
| `MTMOONB2F_ROCKET1` | 4 | `EVENT_BEAT_MT_MOON_3_TRAINER_0` | [`MtMoonB2FRocket1BattleText`](MtMoonB2F.md#mtmoonb2frocket1battletext) | [`MtMoonB2FRocket1EndBattleText`](MtMoonB2F.md#mtmoonb2frocket1endbattletext) | [`MtMoonB2FRocket1AfterBattleText`](MtMoonB2F.md#mtmoonb2frocket1afterbattletext) |
| `MTMOONB2F_ROCKET2` | 4 | `EVENT_BEAT_MT_MOON_3_TRAINER_1` | [`MtMoonB2FRocket2BattleText`](MtMoonB2F.md#mtmoonb2frocket2battletext) | [`MtMoonB2FRocket2EndBattleText`](MtMoonB2F.md#mtmoonb2frocket2endbattletext) | [`MtMoonB2FRocket2AfterBattleText`](MtMoonB2F.md#mtmoonb2frocket2afterbattletext) |
| `MTMOONB2F_ROCKET3` | 4 | `EVENT_BEAT_MT_MOON_3_TRAINER_2` | [`MtMoonB2FRocket3BattleText`](MtMoonB2F.md#mtmoonb2frocket3battletext) | [`MtMoonB2FRocket3EndBattleText`](MtMoonB2F.md#mtmoonb2frocket3endbattletext) | [`MtMoonB2FRocket3AfterBattleText`](MtMoonB2F.md#mtmoonb2frocket3afterbattletext) |
| `MTMOONB2F_ROCKET4` | 4 | `EVENT_BEAT_MT_MOON_3_TRAINER_3` | [`MtMoonB2FRocket4BattleText`](MtMoonB2F.md#mtmoonb2frocket4battletext) | [`MtMoonB2FRocket4EndBattleText`](MtMoonB2F.md#mtmoonb2frocket4endbattletext) | [`MtMoonB2FRocket4AfterBattleText`](MtMoonB2F.md#mtmoonb2frocket4afterbattletext) |

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 18, 12 | `HiddenItems` | `MOON_STONE` |
| 33, 9 | `HiddenItems` | `ETHER` |

## Conditions et déroulement

### `scripts/MtMoonB2F.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `MtMoonB2F_Script` | 2–15 | Tester `EVENT_BEAT_MT_MOON_EXIT_SUPER_NERD` → inactif au départ : retour · Voir `MtMoonB2FFossilAreaCoords` · Tester la position → hors zone : `.enable_battles` · Activer `BIT_NO_BATTLES` |
| `MtMoonB2F_Script.enable_battles` | 17–19 | Effacer `BIT_NO_BATTLES` |
| `MtMoonB2FFossilAreaCoords` | 22–38 | Cases (11, 5), (12, 5), (13, 5), (14, 5), (11, 6), (12, 6), (13, 6), (14, 6), (11, 7), (12, 7), (13, 7), (14, 7), (11, 8), (12, 8), (13, 8), (14, 8) |
| `MtMoonB2FDefaultScript` | 57–69 | Tester `EVENT_BEAT_MT_MOON_EXIT_SUPER_NERD` → actif au départ : `MtMoonB2FCheckGotAFossil` · Comparer `wYCoord` à `8` → différent : `MtMoonB2FCheckGotAFossil` · Comparer `wXCoord` à `13` → différent : `MtMoonB2FCheckGotAFossil` · Texte `MtMoonB2FSuperNerdText` |
| `MtMoonB2FCheckGotAFossil` | 72–74 | Tester `EVENT_GOT_DOME_FOSSIL` ou `EVENT_GOT_HELIX_FOSSIL` → aucun : `CheckFightingMapTrainers` |
| `MtMoonB2FDefeatedSuperNerdScript` | 77–88 | Comparer `wIsInBattle` à `LOST_BATTLE` → égal : `MtMoonB2FResetScripts` · Activer `EVENT_BEAT_MT_MOON_EXIT_SUPER_NERD` · Suite → `MtMoonB2FDefaultScript` |
| `MtMoonB2FMoveSuperNerdScript` | 91–101 | Voir `MtMoonB2FPlayerNearDomeFossilCoords` · Tester la position → sur la zone : `.player_near_dome_fossil` · Voir `MtMoonB2FPlayerNearHelixFossilCoords` · Tester la position → hors zone : `CheckFightingMapTrainers` · Voir `MtMoonB2FSuperNerdMoveUpMovementData` · Vers `.continue` |
| `MtMoonB2FMoveSuperNerdScript.player_near_dome_fossil` | 103 | Voir `MtMoonB2FSuperNerdMoveRightMovementData` |
| `MtMoonB2FMoveSuperNerdScript.continue` | 105–111 | Déplacer le PNJ · Suite → `MtMoonB2FSuperNerdTakesOtherFossilScript` |
| `MtMoonB2FPlayerNearDomeFossilCoords` | 114–117 | Cases (12, 7), (11, 6), (12, 5) |
| `MtMoonB2FPlayerNearHelixFossilCoords` | 120–123 | Cases (13, 7), (14, 6), (14, 5) |
| `MtMoonB2FSuperNerdMoveRightMovementData` | 126 | PNJ → |
| `MtMoonB2FSuperNerdMoveUpMovementData` | 128–129 | PNJ ↑ |
| `MtMoonB2FSuperNerdTakesOtherFossilScript` | 132–145 | Texte [`_MtMoonB2FSuperNerdThenThisIsMineText`](MtMoonB2F.md#mtmoonb2fsupernerdthenthisisminetext) · Tester `EVENT_GOT_DOME_FOSSIL` → inactif au départ : `.got_dome_fossil` · Présence de `TOGGLE_MT_MOON_B2F_FOSSIL_2` · Vers `.continue` |
| `MtMoonB2FSuperNerdTakesOtherFossilScript.got_dome_fossil` | 147 | Présence de `TOGGLE_MT_MOON_B2F_FOSSIL_1` |
| `MtMoonB2FSuperNerdTakesOtherFossilScript.continue` | 149–156 | Suite → `MtMoonB2FDefaultScript` |
| `MtMoon3TrainerHeader0` | 174 | `EVENT_BEAT_MT_MOON_3_TRAINER_0` · portée 4 · ouverture, fin, après combat → [`_MtMoonB2FRocket1BattleText`](MtMoonB2F.md#mtmoonb2frocket1battletext) / [`_MtMoonB2FRocket1EndBattleText`](MtMoonB2F.md#mtmoonb2frocket1endbattletext) / [`_MtMoonB2FRocket1AfterBattleText`](MtMoonB2F.md#mtmoonb2frocket1afterbattletext) |
| `MtMoon3TrainerHeader1` | 176 | `EVENT_BEAT_MT_MOON_3_TRAINER_1` · portée 4 · ouverture, fin, après combat → [`_MtMoonB2FRocket2BattleText`](MtMoonB2F.md#mtmoonb2frocket2battletext) / [`_MtMoonB2FRocket2EndBattleText`](MtMoonB2F.md#mtmoonb2frocket2endbattletext) / [`_MtMoonB2FRocket2AfterBattleText`](MtMoonB2F.md#mtmoonb2frocket2afterbattletext) |
| `MtMoon3TrainerHeader2` | 178 | `EVENT_BEAT_MT_MOON_3_TRAINER_2` · portée 4 · ouverture, fin, après combat → [`_MtMoonB2FRocket3BattleText`](MtMoonB2F.md#mtmoonb2frocket3battletext) / [`_MtMoonB2FRocket3EndBattleText`](MtMoonB2F.md#mtmoonb2frocket3endbattletext) / [`_MtMoonB2FRocket3AfterBattleText`](MtMoonB2F.md#mtmoonb2frocket3afterbattletext) |
| `MtMoon3TrainerHeader3` | 180–181 | `EVENT_BEAT_MT_MOON_3_TRAINER_3` · portée 4 · ouverture, fin, après combat → [`_MtMoonB2FRocket4BattleText`](MtMoonB2F.md#mtmoonb2frocket4battletext) / [`_MtMoonB2FRocket4EndBattleText`](MtMoonB2F.md#mtmoonb2frocket4endbattletext) / [`_MtMoonB2FRocket4AfterBattleText`](MtMoonB2F.md#mtmoonb2frocket4afterbattletext) |
| `MtMoonB2FSuperNerdText` | 184–191 | Tester `EVENT_BEAT_MT_MOON_EXIT_SUPER_NERD` → inactif au départ : `.beat_super_nerd` · Tester `EVENT_GOT_DOME_FOSSIL` ou `EVENT_GOT_HELIX_FOSSIL` → au moins un : `.got_a_fossil` · Texte [`_MtMoonB2fSuperNerdEachTakeOneText`](MtMoonB2F.md#mtmoonb2fsupernerdeachtakeonetext) |
| `MtMoonB2FSuperNerdText.beat_super_nerd` | 193–208 | Texte [`_MtMoonB2FSuperNerdTheyreBothMineText`](MtMoonB2F.md#mtmoonb2fsupernerdtheyrebothminetext) · Texte [`_MtMoonB2FSuperNerdOkIllShareText`](MtMoonB2F.md#mtmoonb2fsupernerdokillsharetext) · Engager le combat · Suite → `MtMoonB2FDefeatedSuperNerdScript` |
| `MtMoonB2FSuperNerdText.got_a_fossil` | 210–211 | Texte [`_MtMoonB2FSuperNerdTheresAPokemonLabText`](MtMoonB2F.md#mtmoonb2fsupernerdtheresapokemonlabtext) |
| [`MtMoonB2FDomeFossilText`](MtMoonB2F.md#mtmoonb2fdomefossilyouwanttext) | 240–259 | Texte [`_MtMoonB2FDomeFossilYouWantText`](MtMoonB2F.md#mtmoonb2fdomefossilyouwanttext) · Choix oui/non · Lire `wCurrentMenuItem` · Si non nul → `.done` · Proposer `DOME_FOSSIL` × 1 → échec : [`MtMoonB2FYouHaveNoRoomText`](MtMoonB2F.md#mtmoonb2fyouhavenoroomtext) · Masquer `TOGGLE_MT_MOON_B2F_FOSSIL_1` |
| [`MtMoonB2FDomeFossilText`](MtMoonB2F.md#mtmoonb2fdomefossilyouwanttext) | 240–259 | Activer `EVENT_GOT_DOME_FOSSIL` · Suite → `MtMoonB2FMoveSuperNerdScript` |
| [`MtMoonB2FHelixFossilText`](MtMoonB2F.md#mtmoonb2fhelixfossilyouwanttext) | 268–287 | Texte [`_MtMoonB2FHelixFossilYouWantText`](MtMoonB2F.md#mtmoonb2fhelixfossilyouwanttext) · Choix oui/non · Lire `wCurrentMenuItem` · Si non nul → `.done` · Proposer `HELIX_FOSSIL` × 1 → échec : [`MtMoonB2FYouHaveNoRoomText`](MtMoonB2F.md#mtmoonb2fyouhavenoroomtext) · Masquer `TOGGLE_MT_MOON_B2F_FOSSIL_2` |
| [`MtMoonB2FHelixFossilText`](MtMoonB2F.md#mtmoonb2fhelixfossilyouwanttext) | 268–287 | Activer `EVENT_GOT_HELIX_FOSSIL` · Suite → `MtMoonB2FMoveSuperNerdScript` |
| [`MtMoonB2FReceivedFossilText`](MtMoonB2F.md#mtmoonb2freceivedfossiltext) | 296–297 | Texte [`_MtMoonB2FReceivedFossilText`](MtMoonB2F.md#mtmoonb2freceivedfossiltext) |
| [`MtMoonB2FYouHaveNoRoomText`](MtMoonB2F.md#mtmoonb2fyouhavenoroomtext) | 306–308 | Texte [`_MtMoonB2FYouHaveNoRoomText`](MtMoonB2F.md#mtmoonb2fyouhavenoroomtext) |

## Dialogues anglais

### MtMoonB2FDomeFossilYouWantText

`_MtMoonB2FDomeFossilYouWantText` · [text/MtMoonB2F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoonB2F.asm#L1) · `MtMoonB2FDomeFossilText.YouWantText`

~~~text
You want the
DOME FOSSIL?
~~~

### MtMoonB2FHelixFossilYouWantText

`_MtMoonB2FHelixFossilYouWantText` · [text/MtMoonB2F.asm:6](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoonB2F.asm#L6) · `MtMoonB2FHelixFossilText.YouWantText`

~~~text
You want the
HELIX FOSSIL?
~~~

### MtMoonB2FReceivedFossilText

`_MtMoonB2FReceivedFossilText` · [text/MtMoonB2F.asm:11](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoonB2F.asm#L11) · `MtMoonB2FReceivedFossilText.Text`

~~~text
<PLAYER> got the
<wStringBuffer>!
~~~

### MtMoonB2FYouHaveNoRoomText

`_MtMoonB2FYouHaveNoRoomText` · [text/MtMoonB2F.asm:18](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoonB2F.asm#L18) · `MtMoonB2FYouHaveNoRoomText.Text`

~~~text
Look, you've got
no room for this.
~~~

### MtMoonB2FSuperNerdTheyreBothMineText

`_MtMoonB2FSuperNerdTheyreBothMineText` · [text/MtMoonB2F.asm:23](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoonB2F.asm#L23) · `MtMoonB2FSuperNerdTheyreBothMineText`

~~~text
Hey, stop!

I found these
fossils! They're
both mine!
~~~

### MtMoonB2FSuperNerdOkIllShareText

`_MtMoonB2FSuperNerdOkIllShareText` · [text/MtMoonB2F.asm:31](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoonB2F.asm#L31) · `MtMoonB2FSuperNerdOkIllShareText`

~~~text
OK!
I'll share!
~~~

### MtMoonB2fSuperNerdEachTakeOneText

`_MtMoonB2fSuperNerdEachTakeOneText` · [text/MtMoonB2F.asm:36](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoonB2F.asm#L36) · `MtMoonB2fSuperNerdEachTakeOneText`

~~~text
We'll each take
one!
No being greedy!
~~~

### MtMoonB2FSuperNerdTheresAPokemonLabText

`_MtMoonB2FSuperNerdTheresAPokemonLabText` · [text/MtMoonB2F.asm:42](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoonB2F.asm#L42) · `MtMoonB2FSuperNerdTheresAPokemonLabText`

~~~text
Far away, on
CINNABAR ISLAND,
there's a POKéMON
LAB.

They do research
on regenerating
fossils.
~~~

### MtMoonB2FSuperNerdThenThisIsMineText

`_MtMoonB2FSuperNerdThenThisIsMineText` · [text/MtMoonB2F.asm:53](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoonB2F.asm#L53) · `MtMoonB2FSuperNerdThenThisIsMineText`

~~~text
All right. Then
this is mine!
~~~

### MtMoonB2FRocket1BattleText

`_MtMoonB2FRocket1BattleText` · [text/MtMoonB2F.asm:58](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoonB2F.asm#L58) · `MtMoonB2FRocket1BattleText`

~~~text
TEAM ROCKET will
find the fossils,
revive and sell
them for cash!
~~~

### MtMoonB2FRocket1EndBattleText

`_MtMoonB2FRocket1EndBattleText` · [text/MtMoonB2F.asm:65](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoonB2F.asm#L65) · `MtMoonB2FRocket1EndBattleText`

~~~text
Urgh!
Now I'm mad!
~~~

### MtMoonB2FRocket1AfterBattleText

`_MtMoonB2FRocket1AfterBattleText` · [text/MtMoonB2F.asm:70](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoonB2F.asm#L70) · `MtMoonB2FRocket1AfterBattleText`

~~~text
You made me mad!
TEAM ROCKET will
blacklist you!
~~~

### MtMoonB2FRocket2BattleText

`_MtMoonB2FRocket2BattleText` · [text/MtMoonB2F.asm:76](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoonB2F.asm#L76) · `MtMoonB2FRocket2BattleText`

~~~text
We, TEAM ROCKET,
are POKéMON
gangsters!
~~~

### MtMoonB2FRocket2EndBattleText

`_MtMoonB2FRocket2EndBattleText` · [text/MtMoonB2F.asm:82](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoonB2F.asm#L82) · `MtMoonB2FRocket2EndBattleText`

~~~text
I blew
it!
~~~

### MtMoonB2FRocket2AfterBattleText

`_MtMoonB2FRocket2AfterBattleText` · [text/MtMoonB2F.asm:87](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoonB2F.asm#L87) · `MtMoonB2FRocket2AfterBattleText`

~~~text
Darn it all! My
associates won't
stand for this!
~~~

### MtMoonB2FRocket3BattleText

`_MtMoonB2FRocket3BattleText` · [text/MtMoonB2F.asm:93](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoonB2F.asm#L93) · `MtMoonB2FRocket3BattleText`

~~~text
We're pulling a
big job here!
Get lost, kid!
~~~

### MtMoonB2FRocket3EndBattleText

`_MtMoonB2FRocket3EndBattleText` · [text/MtMoonB2F.asm:99](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoonB2F.asm#L99) · `MtMoonB2FRocket3EndBattleText`

~~~text
So, you
are good.
~~~

### MtMoonB2FRocket3AfterBattleText

`_MtMoonB2FRocket3AfterBattleText` · [text/MtMoonB2F.asm:104](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoonB2F.asm#L104) · `MtMoonB2FRocket3AfterBattleText`

~~~text
If you find a
fossil, give it
to me and scram!
~~~

### MtMoonB2FRocket4BattleText

`_MtMoonB2FRocket4BattleText` · [text/MtMoonB2F.asm:110](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoonB2F.asm#L110) · `MtMoonB2FRocket4BattleText`

~~~text
Little kids
should leave
grown-ups alone!
~~~

### MtMoonB2FRocket4EndBattleText

`_MtMoonB2FRocket4EndBattleText` · [text/MtMoonB2F.asm:116](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoonB2F.asm#L116) · `MtMoonB2FRocket4EndBattleText`

~~~text
I'm
steamed!
~~~

### MtMoonB2FRocket4AfterBattleText

`_MtMoonB2FRocket4AfterBattleText` · [text/MtMoonB2F.asm:121](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoonB2F.asm#L121) · `MtMoonB2FRocket4AfterBattleText`

~~~text
POKéMON lived
here long before
people came.
~~~

## Accès et passages

Sources · `data/maps/objects/MtMoonB2F.asm` et `data/maps/headers/MtMoonB2F.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 25, 9 | [MtMoonB1F](MtMoonB1F.md) | 2 |
| 2 | 21, 17 | [MtMoonB1F](MtMoonB1F.md) | 5 |
| 3 | 15, 27 | [MtMoonB1F](MtMoonB1F.md) | 6 |
| 4 | 5, 7 | [MtMoonB1F](MtMoonB1F.md) | 7 |
