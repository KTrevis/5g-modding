/*
 * patches: src/game/ov021/field_encount.c FIELD_ENCOUNT_ApplyLeadAbility FIELD_ENCOUNT_CheckFishingEncount FIELD_ENCOUNT_PickFishingSlot FIELD_ENCOUNT_CheckEncountRoll FIELD_ENCOUNT_GetEncountRate
 * keeps declarations
 *
 * symbols:
 *   ARC_TOOL_GetMemberSize  0x020490A8  arm
 *   ARC_TOOL_ReadMember  0x02048F4C  arm
 *   FIELDMAP_GetZoneId  0x02188C9C  thumb  ov021
 *   FIELDMAP_GetWeather  0x02188C6C  thumb  ov021
 *   WEATHER_GetWeatherId  0x021A1BF4  thumb  ov021
 *   BTL_SETUP_Create  0x02013090  thumb
 *   BTL_SETUP_SetStatusFlag  0x02013144  thumb
 *   GAME_DATA_GetMyParty  0x02012934  thumb
 *   POKEPARTY_GetCount  0x0201AA18  thumb
 *
 * The lead Pokemon's ability outside battle: more or fewer wild Pokemon
 * (Illuminate, Arena Trap, No Guard; Stench, White Smoke, Quick Feet; Sand
 * Veil and Snow Cloak in their weather), more bites (Suction Cups, Sticky
 * Hold), a held item more often (Compoundeyes), the other gender (Cute
 * Charm), Steel or Electric Pokemon (Magnet Pull, Static), higher levels
 * (Pressure, Hustle, Vital Spirit), weak Pokemon kept away (Intimidate,
 * Keen Eye), its own nature (Synchronize).  A mod's ability that works like
 * one of them (sdk/battle_handlers.h, eidos/tables/ability_handlers.txt)
 * has its effect; an ability of several bases has each base's, in line
 * order.  With no table lines the function is the game's.
 */

typedef unsigned char u8;
typedef unsigned short u16;
typedef unsigned int u32;

struct GameData;
struct EncountSave;
struct MyStatus;

/* field_encount.c: the encounter parameters, filled from the lead Pokemon */
typedef struct FieldEncountParam {
    struct GameData *gameData;
    struct EncountSave *encountSave;
    int encountType;
    int triggerMode;
    u32 slotTableKind;
    u8 slotCount;
    u8 monCount;
    u16 leadSpecies;
    u16 leadItem;
    u8 leadIsEgg;
    u8 leadAbility;
    u8 leadGender;
    u8 leadNature;
    u8 leadLevel;
    u8 reserved1F;
    u32 ownerId;
    struct MyStatus *myStatus;
    u32 swarmEnabled : 1;
    u32 isFishing : 1;
    u32 repelActive : 1;
    u32 ignoreRepel : 1;
    u32 unusedFlag : 1;
    u32 isDoubleBattle : 1;
    u32 rateUp : 1;
    u32 rateDown : 1;
    u32 fishingRateUp : 1;
    u32 compoundEyes : 1;
    u32 syncNature : 1;
    u32 cuteCharm : 1;
    u32 magnetPull : 1;
    u32 staticElectric : 1;
    u32 highLevelBias : 1;
    u32 intimidate : 1;
} FieldEncountParam;

_Static_assert(sizeof(void *) != 4 || __builtin_offsetof(FieldEncountParam, leadAbility) == 0x1B, "FieldEncountParam.leadAbility");
_Static_assert(sizeof(void *) != 4 || sizeof(FieldEncountParam) == 0x2C, "FieldEncountParam");

extern u32 FIELD_ENCOUNT_RandPercent(void);

/* sdk/battle_handlers.c */
extern int bw_bh_parts(int type, int id);
extern int bw_bh_part_base(int type, int id, int part);
extern int bw_bh_ability_is(int ability, int builtin);

#define BW_BH_ABILITY 4
#define BW_BH_NAMED_FIRST 0x10000       /* eidos's own bases: no game id */

/* The game's lead effects of one built-in ability. */
static void apply_lead_ability(FieldEncountParam *param, u32 ability, u16 weather)
{
    switch (ability) {
    case 0x23:      /* Illuminate */
    case 0x47:      /* Arena Trap */
    case 0x63:      /* No Guard */
        param->rateUp = 1;
        return;
    case 0x01:      /* Stench */
    case 0x49:      /* White Smoke */
    case 0x5F:      /* Quick Feet */
        param->rateDown = 1;
        return;
    case 0x08:      /* Sand Veil */
        if (weather == 3 || weather == 12)
            param->rateDown = 1;
        return;
    case 0x51:      /* Snow Cloak */
        if (weather == 1 || weather == 4 || weather == 5)
            param->rateDown = 1;
        return;
    case 0x15:      /* Suction Cups */
    case 0x3C:      /* Sticky Hold */
        if (param->isFishing)
            param->fishingRateUp = 1;
        return;
    case 0x0E:      /* Compoundeyes */
        param->compoundEyes = 1;
        return;
    }
    if (ability == 0x38 && FIELD_ENCOUNT_RandPercent() < 0x43) {     /* Cute Charm */
        param->cuteCharm = 1;
        return;
    }
    if (FIELD_ENCOUNT_RandPercent() < 0x32)
        return;
    switch (ability) {
    case 0x2A:      /* Magnet Pull */
        param->magnetPull = 1;
        return;
    case 0x09:      /* Static */
        param->staticElectric = 1;
        return;
    case 0x2E:      /* Pressure */
    case 0x37:      /* Hustle */
    case 0x48:      /* Vital Spirit */
        param->highLevelBias = 1;
        return;
    case 0x16:      /* Intimidate */
    case 0x33:      /* Keen Eye */
        param->intimidate = 1;
        return;
    case 0x1C:      /* Synchronize */
        param->syncNature = 1;
        return;
    }
}

/* Lead Pokemon abilities that change the rate or the wild Pokemon: each
 * built-in ability the lead's works like. */
extern u32 bw_state_lead_ability(u32 low);       /* sdk/mod_state.c */

void FIELD_ENCOUNT_ApplyLeadAbility(FieldEncountParam *param, u16 weather)
{
    const u32 lead = bw_state_lead_ability(param->leadAbility);      /* (the work keeps a byte) */
    int k, n = bw_bh_parts(BW_BH_ABILITY, (int)lead);
    int base;

    for (k = 0; k < n; k++) {
        base = bw_bh_part_base(BW_BH_ABILITY, (int)lead, k);
        /* (eidos's own bases have no lead effect; for a game base the test
         * is always so, and says it in the log) */
        if (base > 0 && base < BW_BH_NAMED_FIRST && bw_bh_ability_is((int)lead, base)) {
            apply_lead_ability(param, (u32)base, weather);
        }
    }
}

#include "ov021/field_encount_types.h"
#include "arm9/btl_setup_types.h"
extern struct BattleSetupParam *BTL_SETUP_Create(u32 heap);
extern void BTL_SETUP_SetStatusFlag(struct BattleSetupParam *param, int flag);
extern void ARC_TOOL_ReadMember(void *dst, u32 archiveID, u32 memberIdx);
extern u32 ARC_TOOL_GetMemberSize(u32 archiveID, u32 memberIdx);

struct WeatherSys;
extern u16 FIELDMAP_GetZoneId(struct FieldMap *);
extern struct WeatherSys *FIELDMAP_GetWeather(struct FieldMap *);
extern u16 WEATHER_GetWeatherId(struct WeatherSys *);
extern void FIELD_ENCOUNT_SetupParam(FieldEncountParam *, struct GameData *, int, int, u16);
extern u32 FIELD_ENCOUNT_CalcEncountRate(FieldEncountParam *, struct GameData *, u32);
extern u32 FIELD_ENCOUNT_RandRatePercent(void);
extern int FIELD_ENCOUNT_CreateZoneWildMons(EncountData *, FieldEncountParam *, u16, void *);
extern void FIELD_ENCOUNT_SetupWildBattle(FieldEncount *, FieldEncountParam *, struct BattleSetupParam *, u16, void *);
extern int bw_fishing_member(u16, u16);
extern u16 bw_fishing_take_rod(void);
extern int bw_fishing_pick_slot(u16, u16, u32);
extern void *GAME_DATA_GetMyParty(const struct GameData *);
extern u32 POKEPARTY_GetCount(const struct Party *);

/* A campaign can expose tall grass before the player gets a partner.
 * SetupParam reads party slot zero even before the encounter roll. */
int FIELD_ENCOUNT_GetEncountRate(FieldEncount *encount, int encountType, int rateBonus)
{
    if ((unsigned)encountType >= 7) return 0;
    int rate = encount->encountData->rate[encountType];
    if (!rate || !POKEPARTY_GetCount(GAME_DATA_GetMyParty(encount->gameData))) return 0;
    rate += rateBonus;
    return rate < 0 ? 0 : rate;
}

/* The picker in sSlotPickFuncs takes only a slot count. Scope custom
 * weights to the synchronous roll, including any encounter.wild reroll. */
static u16 fishingRod, fishingZone;

u32 FIELD_ENCOUNT_PickFishingSlot(u8 slotCount)
{
    u32 roll = FIELD_ENCOUNT_RandPercent();
    (void)slotCount;
    if (fishingRod) {
        int selected = bw_fishing_pick_slot(fishingRod, fishingZone, roll);
        if (selected >= 0) return (u32)selected;
    }
    /* Black's original five slots. */
    return roll < 40 ? 0 : roll < 80 ? 1 : roll < 95 ? 2 : roll < 99 ? 3 : 4;
}

struct EncountStepWork;
extern u32 FIELD_ENCOUNT_GetStepCount(struct EncountStepWork *);
extern int bw_encounter_grace(u16);

/* The game's roll. A zone a mod gives a grace period (FireRed's pause after a
 * battle) only reaches it one step in twenty until that many steps are done. */
int FIELD_ENCOUNT_CheckEncountRoll(FieldEncount *encount, struct EncountStepWork *stepWork, u32 rate)
{
    u32 steps = FIELD_ENCOUNT_GetStepCount(stepWork);
    int grace;

    if (rate > 100)
        rate = 100;
    if (steps == 0)
        return 0;
    grace = bw_encounter_grace(FIELDMAP_GetZoneId(encount->fieldMap));
    if (grace > 0 && steps <= (u32)grace && FIELD_ENCOUNT_RandRatePercent() >= 5)
        return 0;
    if (steps == 1)
        rate = 1;
    return FIELD_ENCOUNT_RandRatePercent() <= rate;
}

/* The Super Rod uses the loaded zone table. Alternate rods use their own
 * native archive members for this cast. Never modify the live zone. */
struct BattleSetupParam *FIELD_ENCOUNT_CheckFishingEncount(FieldEncount *encount, int triggerMode)
{
    u16 rod = bw_fishing_take_rod();
    u16 zone = FIELDMAP_GetZoneId(encount->fieldMap);
    EncountData alternate;
    EncountData *data = encount->encountData;
    int type = triggerMode == 1 ? 6 : 5;
    if (rod != 447) {
        int member = bw_fishing_member(rod, zone);
        if (member < 0 || ARC_TOOL_GetMemberSize(126, member) != sizeof alternate)
            return 0;
        ARC_TOOL_ReadMember(&alternate, 126, member);
        alternate.enabled = 1;
        data = &alternate;
    }
    if (!data || !data->enabled || !data->rate[type] ||
        !POKEPARTY_GetCount(GAME_DATA_GetMyParty(encount->gameData))) return 0;

    FieldEncountParam param;
    FIELD_ENCOUNT_SetupParam(&param, encount->gameData, type, triggerMode,
                             WEATHER_GetWeatherId(FIELDMAP_GetWeather(encount->fieldMap)));
    if (triggerMode != 1) {
        u32 rate = FIELD_ENCOUNT_CalcEncountRate(&param, encount->gameData, data->rate[type]);
        if (FIELD_ENCOUNT_RandRatePercent() > rate) return 0;
    }
    u32 mons[10] = {0}; /* two EncountMon records, 0x14 bytes each */
    u16 previousRod = fishingRod, previousZone = fishingZone;
    /* A zone's weights belong to its ordinary fishing table. The Super Rod
     * reads a separate table in rippling water, with Black's own odds. */
    fishingRod = type == 6 && rod == 447 ? 0 : rod;
    fishingZone = zone;
    int count = FIELD_ENCOUNT_CreateZoneWildMons(data, &param, zone, mons);
    fishingRod = previousRod;
    fishingZone = previousZone;
    if (count < param.monCount) return 0;
    struct BattleSetupParam *setup = BTL_SETUP_Create(4);
    FIELD_ENCOUNT_SetupWildBattle(encount, &param, setup, 4, mons);
    BTL_SETUP_SetStatusFlag(setup, 1);
    setup->fieldSituation.bgAttr = 6;
    return setup;
}
