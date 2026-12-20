# BillsHouse

[Cap d'Azuria](../cap-azuria.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [YES / NO](choix.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 6, 5 | `BILLSHOUSE_BILL_POKEMON` · visible au départ (`TOGGLE_BILL_POKEMON`) | Fixe, sans direction imposée | `TEXT_BILLSHOUSE_BILL_POKEMON` | [`BillsHouseBillPokemonText`](BillsHouse.md#billshousebillimnotapokemontext) |
| 4, 4 | `BILLSHOUSE_BILL1` · masqué au départ (`TOGGLE_BILL_1`) | Fixe, sans direction imposée | `TEXT_BILLSHOUSE_BILL_SS_TICKET` | [`BillsHouseBillSSTicketText`](BillsHouse.md#billshousebillthankyoutext) |
| 6, 5 | `BILLSHOUSE_BILL2` · masqué au départ (`TOGGLE_BILL_2`) | Fixe, sans direction imposée | `TEXT_BILLSHOUSE_BILL_CHECK_OUT_MY_RARE_POKEMON` | [`BillsHouseBillCheckOutMyRarePokemonText`](BillsHouse.md#billshousebillcheckoutmyrarepokemontext) |

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 1, 4 | `BillsHousePC` | `SPRITE_FACING_UP` |

## Conditions et déroulement

### `scripts/BillsHouse.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `BillsHousePokemonWalkToMachineScript` | 20–24 | Lire `wSpritePlayerStateData1FacingDirection` · Voir `.PokemonWalkToMachineMovement` · Voir `.PokemonWalkAroundPlayerMovement` |
| `BillsHousePokemonWalkToMachineScript.notDown` | 26–31 | Déplacer le PNJ · Suite → `BillsHousePokemonEntersMachineScript` |
| `BillsHousePokemonWalkToMachineScript.PokemonWalkToMachineMovement` | 34–37 | PNJ ↑×3 |
| `BillsHousePokemonWalkToMachineScript.PokemonWalkAroundPlayerMovement` | 41–46 | PNJ → ↑×2 ← ↑ |
| `BillsHousePokemonEntersMachineScript` | 49–60 | Masquer `TOGGLE_BILL_POKEMON` · Activer `EVENT_BILL_SAID_USE_CELL_SEPARATOR` · Suite → `BillsHouseBillExitsMachineScript` |
| `BillsHouseBillExitsMachineScript` | 63–89 | Tester `EVENT_USED_CELL_SEPARATOR_ON_BILL` → inactif au départ : retour · Montrer `TOGGLE_BILL_1` · Voir `.BillExitMachineMovement` · Déplacer le PNJ · Suite → `BillsHouseCleanupScript` |
| `BillsHouseBillExitsMachineScript.BillExitMachineMovement` | 92–97 | PNJ ↓ →×3 ↓ |
| `BillsHouseCleanupScript` | 100–109 | Activer `EVENT_MET_BILL_2` · Activer `EVENT_MET_BILL` · Suite → `BillsHouseDefaultScript` |
| `BillsHousePCScript` | 112–117 | Texte `BillsHouseActivatePCScript` · Suite → `BillsHouseDefaultScript` |
| `BillsHouseActivatePCScript` | 127 | Service partagé `script_bills_pc` |
| [`BillsHouseBillPokemonText`](BillsHouse.md#billshousebillimnotapokemontext) | 130–136 | Texte [`_BillsHouseBillImNotAPokemonText`](BillsHouse.md#billshousebillimnotapokemontext) · Choix oui/non · Lire `wCurrentMenuItem` · Si non nul → `.answered_no` |
| `BillsHouseBillPokemonText.use_machine` | 138–142 | Texte [`_BillsHouseBillUseSeparationSystemText`](BillsHouse.md#billshousebilluseseparationsystemtext) · Suite → `BillsHousePokemonWalkToMachineScript` |
| `BillsHouseBillPokemonText.answered_no` | 144–146 | Texte [`_BillsHouseBillNoYouGottaHelpText`](BillsHouse.md#billshousebillnoyougottahelptext) · Vers `.use_machine` |
| [`BillsHouseBillSSTicketText`](BillsHouse.md#billshousebillthankyoutext) | 163–179 | Tester `EVENT_GOT_SS_TICKET` → actif au départ : `.got_ss_ticket` · Texte [`_BillsHouseBillThankYouText`](BillsHouse.md#billshousebillthankyoutext) · Proposer `S_S_TICKET` × 1 → échec : `.bag_full` · Texte [`_SSTicketReceivedText`](BillsHouse.md#ssticketreceivedtext) · Activer `EVENT_GOT_SS_TICKET` · Montrer `TOGGLE_CERULEAN_GUARD_1` |
| [`BillsHouseBillSSTicketText`](BillsHouse.md#billshousebillthankyoutext) | 163–179 | Masquer `TOGGLE_CERULEAN_GUARD_2` |
| `BillsHouseBillSSTicketText.got_ss_ticket` | 181–183 | Texte [`_BillsHouseBillWhyDontYouGoInsteadOfMeText`](BillsHouse.md#billshousebillwhydontyougoinsteadofmetext) |
| `BillsHouseBillSSTicketText.bag_full` | 185–186 | Texte [`_SSTicketNoRoomText`](BillsHouse.md#ssticketnoroomtext) |
| [`BillsHouseBillCheckOutMyRarePokemonText`](BillsHouse.md#billshousebillcheckoutmyrarepokemontext) | 209–212 | Texte [`_BillsHouseBillCheckOutMyRarePokemonText`](BillsHouse.md#billshousebillcheckoutmyrarepokemontext) |

## Dialogues anglais

### BillsHouseBillImNotAPokemonText

`_BillsHouseBillImNotAPokemonText` · [text/BillsHouse.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/BillsHouse.asm#L1) · `BillsHouseBillPokemonText.ImNotAPokemonText`

~~~text
Hiya! I'm a
POKéMON...
...No I'm not!

Call me BILL!
I'm a true blue
POKéMANIAC! Hey!
What's with that
skeptical look?

I'm not joshing
you, I screwed up
an experiment and
got combined with
a POKéMON!

So, how about it?
Help me out here!
~~~

### BillsHouseBillUseSeparationSystemText

`_BillsHouseBillUseSeparationSystemText` · [text/BillsHouse.asm:22](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/BillsHouse.asm#L22) · `BillsHouseBillPokemonText.UseSeparationSystemText`

~~~text
When I'm in the
TELEPORTER, go to
my PC and run the
Cell Separation
System!
~~~

### BillsHouseBillNoYouGottaHelpText

`_BillsHouseBillNoYouGottaHelpText` · [text/BillsHouse.asm:30](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/BillsHouse.asm#L30) · `BillsHouseBillPokemonText.NoYouGottaHelpText`

~~~text
No!? Come on, you
gotta help a guy
in deep trouble!

What do you say,
chief? Please?
OK? All right!
~~~

### BillsHouseBillThankYouText

`_BillsHouseBillThankYouText` · [text/BillsHouse.asm:40](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/BillsHouse.asm#L40) · `BillsHouseBillSSTicketText.ThankYouText`

~~~text
BILL: Yeehah!
Thanks, bud! I
owe you one!

So, did you come
to see my POKéMON
collection?
You didn't?
That's a bummer.

I've got to thank
you... Oh here,
maybe this'll do.
~~~

### SSTicketReceivedText

`_SSTicketReceivedText` · [text/BillsHouse.asm:56](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/BillsHouse.asm#L56) · `BillsHouseBillSSTicketText.SSTicketReceivedText`

~~~text
<PLAYER> received
an <wStringBuffer>!
~~~

### SSTicketNoRoomText

`_SSTicketNoRoomText` · [text/BillsHouse.asm:63](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/BillsHouse.asm#L63) · `BillsHouseBillSSTicketText.SSTicketNoRoomText`

~~~text
You've got too
much stuff, bud!
~~~

### BillsHouseBillWhyDontYouGoInsteadOfMeText

`_BillsHouseBillWhyDontYouGoInsteadOfMeText` · [text/BillsHouse.asm:68](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/BillsHouse.asm#L68) · `BillsHouseBillSSTicketText.WhyDontYouGoInsteadOfMeText`

~~~text
That cruise ship,
S.S.ANNE, is in
VERMILION CITY.
Its passengers
are all trainers!

They invited me
to their party,
but I can't stand
fancy do's. Why
don't you go
instead of me?
~~~

### BillsHouseBillCheckOutMyRarePokemonText

`_BillsHouseBillCheckOutMyRarePokemonText` · [text/BillsHouse.asm:83](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/BillsHouse.asm#L83) · `BillsHouseBillCheckOutMyRarePokemonText.Text`

~~~text
BILL: Look, bud,
just check out
some of my rare
POKéMON on my PC!
~~~

## Accès et passages

Sources · `data/maps/objects/BillsHouse.asm` et `data/maps/headers/BillsHouse.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 2, 7 | Retour dynamique (`LAST_MAP`) | 1 |
| 2 | 3, 7 | Retour dynamique (`LAST_MAP`) | 1 |
