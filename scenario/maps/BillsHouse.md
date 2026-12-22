# BillsHouse

[Cap of Cerulean City](../cerulean-cape.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [YES / NO](choices.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 6, 5 | `BILLSHOUSE_BILL_POKEMON` · initially visible (`TOGGLE_BILL_POKEMON`) | Stationary, any direction | `TEXT_BILLSHOUSE_BILL_POKEMON` | [`BillsHouseBillPokemonText`](BillsHouse.md#billshousebillimnotapokemontext) |
| 4, 4 | `BILLSHOUSE_BILL1` · initially hidden (`TOGGLE_BILL_1`) | Stationary, any direction | `TEXT_BILLSHOUSE_BILL_SS_TICKET` | [`BillsHouseBillSSTicketText`](BillsHouse.md#billshousebillthankyoutext) |
| 6, 5 | `BILLSHOUSE_BILL2` · initially hidden (`TOGGLE_BILL_2`) | Stationary, any direction | `TEXT_BILLSHOUSE_BILL_CHECK_OUT_MY_RARE_POKEMON` | [`BillsHouseBillCheckOutMyRarePokemonText`](BillsHouse.md#billshousebillcheckoutmyrarepokemontext) |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 1, 4 | `BillsHousePC` | `SPRITE_FACING_UP` |

## Conditions and sequence

### `scripts/BillsHouse.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `BillsHousePokemonWalkToMachineScript` | 20–24 | Read `wSpritePlayerStateData1FacingDirection` · See `.PokemonWalkToMachineMovement` · See `.PokemonWalkAroundPlayerMovement` |
| `BillsHousePokemonWalkToMachineScript.notDown` | 26–31 | Move NPC · Next → `BillsHousePokemonEntersMachineScript` |
| `BillsHousePokemonWalkToMachineScript.PokemonWalkToMachineMovement` | 34–37 | PNJ ↑×3 |
| `BillsHousePokemonWalkToMachineScript.PokemonWalkAroundPlayerMovement` | 41–46 | PNJ → ↑×2 ← ↑ |
| `BillsHousePokemonEntersMachineScript` | 49–60 | Hide `TOGGLE_BILL_POKEMON` · Set `EVENT_BILL_SAID_USE_CELL_SEPARATOR` · Next → `BillsHouseBillExitsMachineScript` |
| `BillsHouseBillExitsMachineScript` | 63–89 | Check `EVENT_USED_CELL_SEPARATOR_ON_BILL` → inactive at departure: return · Show `TOGGLE_BILL_1` · See `.BillExitMachineMovement` · Move NPC · Next → `BillsHouseCleanupScript` |
| `BillsHouseBillExitsMachineScript.BillExitMachineMovement` | 92–97 | PNJ ↓ →×3 ↓ |
| `BillsHouseCleanupScript` | 100–109 | Set `EVENT_MET_BILL_2` · Set `EVENT_MET_BILL` · Next → `BillsHouseDefaultScript` |
| `BillsHousePCScript` | 112–117 | Text `BillsHouseActivatePCScript` · Next → `BillsHouseDefaultScript` |
| `BillsHouseActivatePCScript` | 127 | Shared service `script_bills_pc` |
| [`BillsHouseBillPokemonText`](BillsHouse.md#billshousebillimnotapokemontext) | 130–136 | Text [`_BillsHouseBillImNotAPokemonText`](BillsHouse.md#billshousebillimnotapokemontext) · Choice yes/no · Read `wCurrentMenuItem` · If not zero → `.answered_no` |
| `BillsHouseBillPokemonText.use_machine` | 138–142 | Text [`_BillsHouseBillUseSeparationSystemText`](BillsHouse.md#billshousebilluseseparationsystemtext) · Next → `BillsHousePokemonWalkToMachineScript` |
| `BillsHouseBillPokemonText.answered_no` | 144–146 | Text [`_BillsHouseBillNoYouGottaHelpText`](BillsHouse.md#billshousebillnoyougottahelptext) · To `.use_machine` |
| [`BillsHouseBillSSTicketText`](BillsHouse.md#billshousebillthankyoutext) | 163–179 | Check `EVENT_GOT_SS_TICKET` → initially set: `.got_ss_ticket` · Text [`_BillsHouseBillThankYouText`](BillsHouse.md#billshousebillthankyoutext) · Offer `S_S_TICKET` × 1 → failure: `.bag_full` · Text [`_SSTicketReceivedText`](BillsHouse.md#ssticketreceivedtext) · Set `EVENT_GOT_SS_TICKET` · Show `TOGGLE_CERULEAN_GUARD_1` |
| [`BillsHouseBillSSTicketText`](BillsHouse.md#billshousebillthankyoutext) | 163–179 | Hide `TOGGLE_CERULEAN_GUARD_2` |
| `BillsHouseBillSSTicketText.got_ss_ticket` | 181–183 | Text [`_BillsHouseBillWhyDontYouGoInsteadOfMeText`](BillsHouse.md#billshousebillwhydontyougoinsteadofmetext) |
| `BillsHouseBillSSTicketText.bag_full` | 185–186 | Text [`_SSTicketNoRoomText`](BillsHouse.md#ssticketnoroomtext) |
| [`BillsHouseBillCheckOutMyRarePokemonText`](BillsHouse.md#billshousebillcheckoutmyrarepokemontext) | 209–212 | Text [`_BillsHouseBillCheckOutMyRarePokemonText`](BillsHouse.md#billshousebillcheckoutmyrarepokemontext) |

## English dialogue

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

## Exits and connections

Sources · `data/maps/objects/BillsHouse.asm` and `data/maps/headers/BillsHouse.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 2, 7 | Dynamic return (`LAST_MAP`) | 1 |
| 2 | 3, 7 | Dynamic return (`LAST_MAP`) | 1 |
