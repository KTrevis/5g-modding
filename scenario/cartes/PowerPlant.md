# PowerPlant

[Route 11, Cave Taupiqueur et traversée de la Grotte](../grotte.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [`_FoundItemText`](text_1.md#founditemtext)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 9, 20 | `POWERPLANT_VOLTORB1` · visible au départ (`TOGGLE_VOLTORB_1`) · `VOLTORB` niv. 40 | Fixe, sans direction imposée | `TEXT_POWERPLANT_VOLTORB1` | `PowerPlantVoltorb1Text` |
| 32, 18 | `POWERPLANT_VOLTORB2` · visible au départ (`TOGGLE_VOLTORB_2`) · `VOLTORB` niv. 40 | Fixe, sans direction imposée | `TEXT_POWERPLANT_VOLTORB2` | `PowerPlantVoltorb2Text` |
| 21, 25 | `POWERPLANT_VOLTORB3` · visible au départ (`TOGGLE_VOLTORB_3`) · `VOLTORB` niv. 40 | Fixe, sans direction imposée | `TEXT_POWERPLANT_VOLTORB3` | `PowerPlantVoltorb3Text` |
| 25, 18 | `POWERPLANT_ELECTRODE1` · visible au départ (`TOGGLE_ELECTRODE_1`) · `ELECTRODE` niv. 43 | Fixe, sans direction imposée | `TEXT_POWERPLANT_ELECTRODE1` | `PowerPlantElectrode1Text` |
| 23, 34 | `POWERPLANT_VOLTORB4` · visible au départ (`TOGGLE_VOLTORB_4`) · `VOLTORB` niv. 40 | Fixe, sans direction imposée | `TEXT_POWERPLANT_VOLTORB4` | `PowerPlantVoltorb4Text` |
| 26, 28 | `POWERPLANT_VOLTORB5` · visible au départ (`TOGGLE_VOLTORB_5`) · `VOLTORB` niv. 40 | Fixe, sans direction imposée | `TEXT_POWERPLANT_VOLTORB5` | `PowerPlantVoltorb5Text` |
| 21, 14 | `POWERPLANT_ELECTRODE2` · visible au départ (`TOGGLE_ELECTRODE_2`) · `ELECTRODE` niv. 43 | Fixe, sans direction imposée | `TEXT_POWERPLANT_ELECTRODE2` | `PowerPlantElectrode2Text` |
| 37, 32 | `POWERPLANT_VOLTORB6` · visible au départ (`TOGGLE_VOLTORB_6`) · `VOLTORB` niv. 40 | Fixe, sans direction imposée | `TEXT_POWERPLANT_VOLTORB6` | `PowerPlantVoltorb6Text` |
| 4, 9 | `POWERPLANT_ZAPDOS` · visible au départ (`TOGGLE_ZAPDOS`) · `ZAPDOS` niv. 50 | Fixe, nord | `TEXT_POWERPLANT_ZAPDOS` | `PowerPlantZapdosText` |
| 7, 25 | `POWERPLANT_CARBOS` · visible au départ (`TOGGLE_POWER_PLANT_ITEM_1`) · objet `CARBOS` | Fixe, sans direction imposée | `TEXT_POWERPLANT_CARBOS` | `PickUpItemText` |
| 28, 3 | `POWERPLANT_HP_UP` · visible au départ (`TOGGLE_POWER_PLANT_ITEM_2`) · objet `HP_UP` | Fixe, sans direction imposée | `TEXT_POWERPLANT_HP_UP` | `PickUpItemText` |
| 34, 3 | `POWERPLANT_RARE_CANDY` · visible au départ (`TOGGLE_POWER_PLANT_ITEM_3`) · objet `RARE_CANDY` | Fixe, sans direction imposée | `TEXT_POWERPLANT_RARE_CANDY` | `PickUpItemText` |
| 26, 32 | `POWERPLANT_TM_THUNDER` · visible au départ (`TOGGLE_POWER_PLANT_ITEM_4`) · objet `TM_THUNDER` | Fixe, sans direction imposée | `TEXT_POWERPLANT_TM_THUNDER` | `PickUpItemText` |
| 20, 32 | `POWERPLANT_TM_REFLECT` · visible au départ (`TOGGLE_POWER_PLANT_ITEM_5`) · objet `TM_REFLECT` | Fixe, sans direction imposée | `TEXT_POWERPLANT_TM_REFLECT` | `PickUpItemText` |

### Déclenchement des combats

Portée en cases dans la table des rencontres. Une portée nulle ne déclenche pas de combat à distance.

| Acteur | Portée | État | Avant | Fin du combat | Après |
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

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 17, 16 | `HiddenItems` | `MAX_ELIXER` |
| 12, 1 | `HiddenItems` | `PP_UP` |

## Conditions et déroulement

### `scripts/PowerPlant.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `Voltorb0TrainerHeader` | 36 | `EVENT_BEAT_POWER_PLANT_VOLTORB_0` · portée 0 · ouverture, fin, après combat → [`_PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) / [`_PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) / [`_PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) |
| `Voltorb1TrainerHeader` | 38 | `EVENT_BEAT_POWER_PLANT_VOLTORB_1` · portée 0 · ouverture, fin, après combat → [`_PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) / [`_PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) / [`_PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) |
| `Voltorb2TrainerHeader` | 40 | `EVENT_BEAT_POWER_PLANT_VOLTORB_2` · portée 0 · ouverture, fin, après combat → [`_PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) / [`_PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) / [`_PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) |
| `Voltorb3TrainerHeader` | 42 | `EVENT_BEAT_POWER_PLANT_VOLTORB_3` · portée 0 · ouverture, fin, après combat → [`_PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) / [`_PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) / [`_PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) |
| `Voltorb4TrainerHeader` | 44 | `EVENT_BEAT_POWER_PLANT_VOLTORB_4` · portée 0 · ouverture, fin, après combat → [`_PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) / [`_PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) / [`_PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) |
| `Voltorb5TrainerHeader` | 46 | `EVENT_BEAT_POWER_PLANT_VOLTORB_5` · portée 0 · ouverture, fin, après combat → [`_PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) / [`_PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) / [`_PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) |
| `Voltorb6TrainerHeader` | 48 | `EVENT_BEAT_POWER_PLANT_VOLTORB_6` · portée 0 · ouverture, fin, après combat → [`_PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) / [`_PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) / [`_PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) |
| `Voltorb7TrainerHeader` | 50 | `EVENT_BEAT_POWER_PLANT_VOLTORB_7` · portée 0 · ouverture, fin, après combat → [`_PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) / [`_PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) / [`_PowerPlantVoltorbBattleText`](PowerPlant.md#powerplantvoltorbbattletext) |
| `ZapdosTrainerHeader` | 52–53 | `EVENT_BEAT_ZAPDOS` · portée 0 · ouverture, fin, après combat → [`_PowerPlantZapdosBattleText`](PowerPlant.md#powerplantzapdosbattletext) / [`_PowerPlantZapdosBattleText`](PowerPlant.md#powerplantzapdosbattletext) / [`_PowerPlantZapdosBattleText`](PowerPlant.md#powerplantzapdosbattletext) |
| `PowerPlantVoltorb1Text` | 62–64 | Vers `PowerPlantInitBattleScript` |
| `PowerPlantVoltorb2Text` | 67–69 | Vers `PowerPlantInitBattleScript` |
| `PowerPlantVoltorb3Text` | 72–74 | Vers `PowerPlantInitBattleScript` |
| `PowerPlantElectrode1Text` | 77–79 | Vers `PowerPlantInitBattleScript` |
| `PowerPlantVoltorb4Text` | 82–84 | Vers `PowerPlantInitBattleScript` |
| `PowerPlantVoltorb5Text` | 87–89 | Vers `PowerPlantInitBattleScript` |
| `PowerPlantElectrode2Text` | 92–94 | Vers `PowerPlantInitBattleScript` |
| `PowerPlantVoltorb6Text` | 97–99 | Vers `PowerPlantInitBattleScript` |
| `PowerPlantZapdosText` | 102–104 | Vers `PowerPlantInitBattleScript` |

## Dialogues anglais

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

## Accès et passages

Sources · `data/maps/objects/PowerPlant.asm` et `data/maps/headers/PowerPlant.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 4, 35 | Retour dynamique (`LAST_MAP`) | 4 |
| 2 | 5, 35 | Retour dynamique (`LAST_MAP`) | 4 |
| 3 | 0, 11 | Retour dynamique (`LAST_MAP`) | 4 |
