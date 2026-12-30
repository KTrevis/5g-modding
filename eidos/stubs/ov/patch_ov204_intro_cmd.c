/*
 * patches: src/game/ov204/intro_cmd.c INTRO_CMD_GetScenarioRow INTRO_CMD_CmdAddSlot
 * keeps declarations
 *
 * port hook "mp_intro" (sdk/mp_trainer.h, docs/multiplayer.md): the
 * professor's scenes without the two questions, in a game of the
 * Multiplayer screen.  The intro runs twice (the title's new-game proc,
 * stubs/ov/patch_ov088_STARTMENU_NewGameIntroMain.c): phase 1 before the name entry and
 * phase 7 after it.  Its scenes are rows of commands (IntroCommand, 24
 * bytes) in the overlay's scenario tables; a row of tag 1 goes on in
 * another scenario, a row of tag 0x34 ends the proc.
 *
 *   phase 1  scenario 1, 3, then 4: Minccino fades, the professor steps
 *            back, line 10 ("Could you tell me about yourself?"), the
 *            professor fades; 5: the 3D boy and girl and the question
 *            (lines 11 to 13, the yes/no); 6: line 16 (the name), the save
 *            paused, the fade out.
 *   phase 7  scenario 7: the friends' actors and the player's, the
 *            professor, the save resumed, the fade in, the name in the word
 *            set, then line 17 or 18 ("Your name is X?") and the yes/no; 9:
 *            line 21 ("So your name's X"), then line 22 on (the friends,
 *            the player, the end of the intro).
 *
 * With the hook, scenario 4 keeps its first four rows (the fade, the step
 * back) and goes on at scenario 6's third row (the save paused, the fade
 * out), and scenario 7 keeps its first six rows, sets the retry flag to 0
 * as scenario 9's first row does, and goes on at scenario 9's line 22.  The
 * rows are copied from the game's own tables when the intro runs, so the
 * scenes, the lines and the timings stay the cartridge's.  Lines 10 to 21
 * never show.  The two places the scenes go on at are scenarios of the
 * port's own numbers (11 and 12), past the game's 0 to 10.
 *
 * A mod's own professor (sdk/new_game_professor.h): the rows come from its
 * copies, and INTRO_CMD_CmdAddSlot shows the mod's trainer classes in place
 * of the professor. The two friends and the player wait hidden in slots 2 to
 * 4 for the second part, where the band shows them.
 *
 * Without the hook and without such a mod these are the game's own functions.
 *
 * symbols:
 *   gIntroScenarioTables 0x021C0AB8 data a4
 *   gIntroMcssArg 0x021BFFE4 data a1
 *   INTRO_MCSS_AddSlot 0x021BF624 thumb ov204
 *   INTRO_G3D_AddPokemonSlot 0x021BF67C thumb ov204
 *   INTRO_G3D_SetSlotMepachi 0x021BF7CC thumb ov204
 *   INTRO_G3D_SetVanishFlag 0x021BF720 thumb ov204
 *   MCSS_TOOL_MakeAddWorkFromTrainer 0x02017214 thumb
 *   MCSS_SetScale 0x02015CAC thumb
 *   MYSTATUS_GetSex 0x02008550 thumb
 */

typedef unsigned int u32;

/* sdk/mp_trainer.h, spelled out (docs/hooks.md). */
extern int bw_mp_trainer_intro_skips(void);
extern void bw_mp_trainer_scene_seen(u32 scenario);

/* src/game/ov204/intro_types.h */
typedef struct IntroCommand {
    u32 tag;
    u32 data[4];
    u32 tail;                       /* bit 0: the next row starts with this one */
} IntroCommand;

extern IntroCommand *const gIntroScenarioTables[];

/* sdk/new_game_professor.h, spelled out the same way. */
extern const void *bw_professor_rows(u32 n, const void *game);
extern u32 bw_professor_class(void);
extern u32 bw_professor_friend(void);
extern u32 bw_professor_rival(void);
extern u32 bw_professor_scale(void);

/* the command tags of gIntroCmdCommandTable this file writes */
#define INTRO_TAG_SET_SCENARIO 1u

/* the port's own scenario numbers: where the shortened scenes go on */
#define SCENARIO_AFTER_QUESTION 11u     /* scenario 6 from its third row  */
#define SCENARIO_AFTER_NAME     12u     /* scenario 9 from line 22 (row 2) */

static IntroCommand g_scene4[5];        /* scenario 4: rows 0..3, then on   */
static IntroCommand g_scene7[8];        /* scenario 7: rows 0..5, 9's row 0, then on */

static void go_on(IntroCommand *row, u32 scenario)
{
    row->tag = INTRO_TAG_SET_SCENARIO;
    row->data[0] = scenario;
    row->data[1] = 0;
    row->data[2] = 0;
    row->data[3] = 0;
    row->tail = 0;
}

static IntroCommand *game_row(u32 n)
{
    return (IntroCommand *)bw_professor_rows(n, gIntroScenarioTables[n]);
}

IntroCommand *INTRO_CMD_GetScenarioRow(u32 n)
{
    int i;

    bw_mp_trainer_scene_seen(n);
    if (!bw_mp_trainer_intro_skips())
        return game_row(n);
    switch (n) {
    case 4:
        for (i = 0; i < 4; i++)
            g_scene4[i] = game_row(4)[i];
        go_on(&g_scene4[4], SCENARIO_AFTER_QUESTION);
        return g_scene4;
    case 7:
        for (i = 0; i < 6; i++)
            g_scene7[i] = game_row(7)[i];
        g_scene7[6] = game_row(9)[0];       /* the retry flag back to 0 */
        go_on(&g_scene7[7], SCENARIO_AFTER_NAME);
        return g_scene7;
    case SCENARIO_AFTER_QUESTION:
        return game_row(6) + 2;
    case SCENARIO_AFTER_NAME:
        return game_row(9) + 2;
    default:
        return game_row(n);
    }
}

/* src/game/ov204/intro_types.h, the fields this function reads */
typedef struct IntroSlotWork {
    void *object;
    u32 animFinished;
    u32 loopAnim;
} IntroSlotWork;
typedef struct IntroPictures {
    u32 heapId;
    void *sys;
    IntroSlotWork slots[8];
} IntroPictures;
typedef struct IntroWorkHead {
    u32 heapId;
    u32 *args;                      /* IntroArgs: the player's status is word 0, the mode word 2 */
    IntroPictures *mcss;
} IntroWorkHead;

extern const char gIntroMcssArg[];
extern void INTRO_MCSS_AddSlot(char *p, u32 x, u32 y, u32 z, void *work, unsigned char slot);
extern void INTRO_G3D_AddPokemonSlot(char *p, u32 x, u32 y, u32 z, u32 species, unsigned char slot);
extern void INTRO_G3D_SetSlotMepachi(unsigned char *p, unsigned char slot, int flag);
extern void INTRO_G3D_SetVanishFlag(unsigned char *p, int flag, unsigned char slot);
extern void MCSS_TOOL_MakeAddWorkFromTrainer(u32 trainerClass, void *out, u32 isBack);
extern u32 MYSTATUS_GetSex(void *myStatus);
extern void MCSS_SetScale(void *object, u32 *scale);

#define INTRO_SECOND_PART 7u
#define FRIEND_SLOT 2               /* BW_PROFESSOR_FRIEND_SLOT, _RIVAL_SLOT */
#define RIVAL_SLOT 3
#define PLAYER_SLOT 4               /* BW_PROFESSOR_PLAYER_SLOT */
#define PIXEL 0x400u                /* a quarter of a unit of the scene's camera */
#define FEET (0u - 46u * PIXEL)     /* the floor INTRO_CMD_CmdMoveVoice drops the Pokemon on */
#define BAND_FEET (0u - 15u * PIXEL)    /* where the game's actors stand on the band */
#define BAND_SIDE (64u * PIXEL)     /* from the player to each friend */

/* A trainer class's battle picture, its feet at (x, y). */
static void add_trainer(IntroPictures *mcss, unsigned char slot, u32 trainerClass, u32 percent, u32 x, u32 y)
{
    u32 work[9], scale[3];

    MCSS_TOOL_MakeAddWorkFromTrainer(trainerClass, work, 0);
    work[8] = 0;                    /* heapMode, as the game's professor */
    INTRO_MCSS_AddSlot((char *)mcss, x, y, 0, work, slot);
    scale[0] = scale[1] = 0x10000u * percent / 100u;
    scale[2] = 0x1000u;
    MCSS_SetScale(mcss->slots[slot].object, scale);
}

int INTRO_CMD_CmdAddSlot(char *p, int unused, unsigned *q)
{
    IntroWorkHead *work = (IntroWorkHead *)p;
    char *mcss = (char *)work->mcss;

    (void)unused;
    if (q[1] != 0) {
        INTRO_G3D_AddPokemonSlot(mcss, q[2], q[3], 0x1000, q[1], (unsigned char)q[0]);
    } else if (bw_professor_class() != 0) {
        add_trainer(work->mcss, (unsigned char)q[0], bw_professor_class(), bw_professor_scale(), 0, FEET);
        if (work->args[2] == INTRO_SECOND_PART) {
            add_trainer(work->mcss, FRIEND_SLOT, bw_professor_friend(), 100, 0u - BAND_SIDE, BAND_FEET);
            add_trainer(work->mcss, RIVAL_SLOT, bw_professor_rival(), 100, BAND_SIDE, BAND_FEET);
            /* the game's classes 0 and 1: the boy and the girl */
            add_trainer(work->mcss, PLAYER_SLOT, MYSTATUS_GetSex((void *)work->args[0]), 100, 0, BAND_FEET);
            INTRO_G3D_SetVanishFlag((unsigned char *)mcss, 0, PLAYER_SLOT);
            INTRO_G3D_SetVanishFlag((unsigned char *)mcss, 0, FRIEND_SLOT);
            INTRO_G3D_SetVanishFlag((unsigned char *)mcss, 0, RIVAL_SLOT);
        }
    } else {
        INTRO_MCSS_AddSlot(mcss, q[2], q[3], 0, (void *)gIntroMcssArg, (unsigned char)q[0]);
        INTRO_G3D_SetSlotMepachi((unsigned char *)mcss, (unsigned char)q[0], 1);
    }
    return 1;
}
