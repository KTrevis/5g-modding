# PowerPlant

[Route 11, Diglett's Cave and the Rock Tunnel](../rock-tunnel.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_FoundItemText`](text_1.md#founditemtext)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 9, 20 | `POWERPLANT_VOLTORB1` · initially visible (`TOGGLE_VOLTORB_1`) · `VOLTORB` niv. 40 | Stationary, any direction | `TEXT_POWERPLANT_VOLTORB1` | `PowerPlantVoltorb1Text` |
| 32, 18 | `POWERPLANT_VOLTORB2` · initially visible (`TOGGLE_VOLTORB_2`) · `VOLTORB` niv. 40 | Stationary, any direction | `TEXT_POWERPLANT_VOLTORB2` | `PowerPlantVoltorb2Text` |
| 21, 25 | `POWERPLANT_VOLTORB3` · initially visible (`TOGGLE_VOLTORB_3`) · `VOLTORB` niv. 40 | Stationary, any direction | `TEXT_POWERPLANT_VOLTORB3` | `PowerPlantVoltorb3Text` |
| 25, 18 | `POWERPLANT_ELECTRODE1` · initially visible (`TOGGLE_ELECTRODE_1`) · `ELECTRODE` niv. 43 | Stationary, any direction | `TEXT_POWERPLANT_ELECTRODE1` | `PowerPlantElectrode1Text` |
| 23, 34 | `POWERPLANT_VOLTORB4` · initially visible (`TOGGLE_VOLTORB_4`) · `VOLTORB` niv. 40 | Stationary, any direction | `TEXT_POWERPLANT_VOLTORB4` | `PowerPlantVoltorb4Text` |
| 26, 28 | `POWERPLANT_VOLTORB5` · initially visible (`TOGGLE_VOLTORB_5`) · `VOLTORB` niv. 40 | Stationary, any direction | `TEXT_POWERPLANT_VOLTORB5` | `PowerPlantVoltorb5Text` |
| 21, 14 | `POWERPLANT_ELECTRODE2` · initially visible (`TOGGLE_ELECTRODE_2`) · `ELECTRODE` niv. 43 | Stationary, any direction | `TEXT_POWERPLANT_ELECTRODE2` | `PowerPlantElectrode2Text` |
| 37, 32 | `POWERPLANT_VOLTORB6` · initially visible (`TOGGLE_VOLTORB_6`) · `VOLTORB` niv. 40 | Stationary, any direction | `TEXT_POWERPLANT_VOLTORB6` | `PowerPlantVoltorb6Text` |
| 4, 9 | `POWERPLANT_ZAPDOS` · initially visible (`TOGGLE_ZAPDOS`) · `ZAPDOS` niv. 50 | Stationary, facing north | `TEXT_POWERPLANT_ZAPDOS` | `PowerPlantZapdosText` |
| 7, 25 | `POWERPLANT_CARBOS` · initially visible (`TOGGLE_POWER_PLANT_ITEM_1`) · item `CARBOS` | Stationary, any direction | `TEXT_POWERPLANT_CARBOS` | `PickUpItemText` |
| 28, 3 | `POWERPLANT_HP_UP` · initially visible (`TOGGLE_POWER_PLANT_ITEM_2`) · item `HP_UP` | Stationary, any direction | `TEXT_POWERPLANT_HP_UP` | `PickUpItemText` |
| 34, 3 | `POWERPLANT_RARE_CANDY` · initially visible (`TOGGLE_POWER_PLANT_ITEM_3`) · item `RARE_CANDY` | Stationary, any direction | `TEXT_POWERPLANT_RARE_CANDY` | `PickUpItemText` |
| 26, 32 | `POWERPLANT_TM_THUNDER` · initially visible (`TOGGLE_POWER_PLANT_ITEM_4`) · item `TM_THUNDER` | Stationary, any direction | `TEXT_POWERPLANT_TM_THUNDER` | `PickUpItemText` |
| 20, 32 | `POWERPLANT_TM_REFLECT` · initially visible (`TOGGLE_POWER_PLANT_ITEM_5`) · item `TM_REFLECT` | Stationary, any direction | `TEXT_POWERPLANT_TM_REFLECT` | `PickUpItemText` |

### Battle triggers

Worn in tiles in the meeting table. A zero range does not trigger a distance fight.

| Actor | Range | State | Before | End of the fight | After |
| --- | --- | --- | --- | --- | --- |
| `POWERPLANT_VOLTORB1` | 0 | `EVENT_BEAT_POWER_PLANT_VOLTORB_0` | [`PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) | [`PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) | [`PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) |
| `POWERPLANT_VOLTORB2` | 0 | `EVENT_BEAT_POWER_PLANT_VOLTORB_1` | [`PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) | [`PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) | [`PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) |
| `POWERPLANT_VOLTORB3` | 0 | `EVENT_BEAT_POWER_PLANT_VOLTORB_2` | [`PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) | [`PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) | [`PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) |
| `POWERPLANT_ELECTRODE1` | 0 | `EVENT_BEAT_POWER_PLANT_VOLTORB_3` | [`PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) | [`PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) | [`PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) |
| `POWERPLANT_VOLTORB4` | 0 | `EVENT_BEAT_POWER_PLANT_VOLTORB_4` | [`PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) | [`PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) | [`PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) |
| `POWERPLANT_VOLTORB5` | 0 | `EVENT_BEAT_POWER_PLANT_VOLTORB_5` | [`PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) | [`PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) | [`PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) |
| `POWERPLANT_ELECTRODE2` | 0 | `EVENT_BEAT_POWER_PLANT_VOLTORB_6` | [`PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) | [`PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) | [`PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) |
| `POWERPLANT_VOLTORB6` | 0 | `EVENT_BEAT_POWER_PLANT_VOLTORB_7` | [`PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) | [`PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) | [`PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) |
| `POWERPLANT_ZAPDOS` | 0 | `EVENT_BEAT_ZAPDOS` | [`PowerPlantZapdosBattleText`](PowerPlant.md#powerplantzapdosbattletext) | [`PowerPlantZapdosBattleText`](PowerPlant.md#powerplantzapdosbattletext) | [`PowerPlantZapdosBattleText`](PowerPlant.md#powerplantzapdosbattletext) |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 17, 16 | `HiddenItems` | `MAX_ELIXER` |
| 12, 1 | `HiddenItems` | `PP_UP` |

## Conditions and sequence

### `scripts/PowerPlant.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `Voltorb0TrainerHeader` | 36 | `EVENT_BEAT_POWER_PLANT_VOLTORB_0` · range 0 · opening, defeat, after battle → [`_PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) / [`_PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) / [`_PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) |
| `Voltorb1TrainerHeader` | 38 | `EVENT_BEAT_POWER_PLANT_VOLTORB_1` · range 0 · opening, defeat, after battle → [`_PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) / [`_PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) / [`_PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) |
| `Voltorb2TrainerHeader` | 40 | `EVENT_BEAT_POWER_PLANT_VOLTORB_2` · range 0 · opening, defeat, after battle → [`_PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) / [`_PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) / [`_PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) |
| `Voltorb3TrainerHeader` | 42 | `EVENT_BEAT_POWER_PLANT_VOLTORB_3` · range 0 · opening, defeat, after battle → [`_PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) / [`_PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) / [`_PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) |
| `Voltorb4TrainerHeader` | 44 | `EVENT_BEAT_POWER_PLANT_VOLTORB_4` · range 0 · opening, defeat, after battle → [`_PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) / [`_PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) / [`_PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) |
| `Voltorb5TrainerHeader` | 46 | `EVENT_BEAT_POWER_PLANT_VOLTORB_5` · range 0 · opening, defeat, after battle → [`_PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) / [`_PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) / [`_PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) |
| `Voltorb6TrainerHeader` | 48 | `EVENT_BEAT_POWER_PLANT_VOLTORB_6` · range 0 · opening, defeat, after battle → [`_PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) / [`_PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) / [`_PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) |
| `Voltorb7TrainerHeader` | 50 | `EVENT_BEAT_POWER_PLANT_VOLTORB_7` · range 0 · opening, defeat, after battle → [`_PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) / [`_PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) / [`_PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) |
| `ZapdosTrainerHeader` | 52–53 | `EVENT_BEAT_ZAPDOS` · range 0 · opening, defeat, after battle → [`_PowerPlantZapdosBattleText`](PowerPlant.md#powerplantzapdosbattletext) / [`_PowerPlantZapdosBattleText`](PowerPlant.md#powerplantzapdosbattletext) / [`_PowerPlantZapdosBattleText`](PowerPlant.md#powerplantzapdosbattletext) |
| `PowerPlantVoltorb1Text` | 62–64 | To `PowerPlantInitBattleScript` |
| `PowerPlantVoltorb2Text` | 67–69 | To `PowerPlantInitBattleScript` |
| `PowerPlantVoltorb3Text` | 72–74 | To `PowerPlantInitBattleScript` |
| `PowerPlantElectrode1Text` | 77–79 | To `PowerPlantInitBattleScript` |
| `PowerPlantVoltorb4Text` | 82–84 | To `PowerPlantInitBattleScript` |
| `PowerPlantVoltorb5Text` | 87–89 | To `PowerPlantInitBattleScript` |
| `PowerPlantElectrode2Text` | 92–94 | To `PowerPlantInitBattleScript` |
| `PowerPlantVoltorb6Text` | 97–99 | To `PowerPlantInitBattleScript` |
| `PowerPlantZapdosText` | 102–104 | To `PowerPlantInitBattleScript` |

## English dialogue

### PowerPlantVoltorbBattleText

`_PowerPlantVoltorbBattleText` · [text/PowerPlant.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PowerPlant.asm#L1) · `PowerPlantVoltorbBattleText`

~~~text
Bzzzt!
~~~

### PowerPlantZapdosBattleText

`_PowerPlantZapdosBattleText` · [text/PowerPlant.asm:5](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PowerPlant.asm#L5) · `PowerPlantZapdosBattleText`

~~~text
Gyaoo!
~~~

## Exits and connections

Sources · `data/maps/objects/PowerPlant.asm` and `data/maps/headers/PowerPlant.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 4, 35 | Dynamic return (`LAST_MAP`) | 4 |
| 2 | 5, 35 | Dynamic return (`LAST_MAP`) | 4 |
| 3 | 0, 11 | Dynamic return (`LAST_MAP`) | 4 |
