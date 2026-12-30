/*
 * sdk/new_game_professor.c -- see new_game_professor.h.
 */
#include "new_game_professor.h"

#include <stdio.h>
#include <string.h>

#include "port.h"
#include "trainer_class.h"

/* Command tags of the intro (gIntroCmdCommandTable, ov204). */
enum {
    TAG_WAIT = 0x07, TAG_BGM = 0x0C, TAG_TEXT = 0x15,
    TAG_ADD = 0x17, TAG_ANIM = 0x19, TAG_ANIM_ENDED = 0x1A, TAG_ANIM_CLEAR = 0x1B, TAG_ALPHA = 0x1D,
    TAG_TALK = 0x1E, TAG_SAVE_NOTE = 0x2B, TAG_SAVE_WAIT = 0x2C, TAG_BAND_IN = 0x2D, TAG_BAND_OUT = 0x2E
};

/* The game's lines the professor says: 6 to 26 of text bank 44, without the
 * answers of the yes/no (19 and 20), which stay in the player's language. */
enum { FIRST_LINE = 6, YES = 19, NO = 20, LAST_LINE = 26 };

enum { SCENARIOS = 11, ROWS = 20 };

static struct {
    u32 professor, friend, rival, scale, pokemon, music, lines;
    int has_backdrop;
    u8 backdrop[BW_PROFESSOR_BACKDROP];
} g_mod;

/* The rows of each scenario. An answer of No reaches the ones after the jump
 * to the next scene, so all of them are copied. */
static const u8 ROW_COUNT[SCENARIOS] = { 3, 10, 1, 19, 7, 11, 5, 13, 4, 18, 4 };

static BwIntroRow g_rows[SCENARIOS][ROWS];
static u8 g_made[SCENARIOS];

static int read_backdrop(const char *name)
{
    char path[1024], extra;
    FILE *f;
    int ok;

    if (bw_data_path(path, sizeof path, name) != 0 || (f = fopen(path, "rb")) == NULL)
        return 0;
    ok = fread(g_mod.backdrop, 1, sizeof g_mod.backdrop, f) == sizeof g_mod.backdrop &&
         fread(&extra, 1, 1, f) == 0;
    fclose(f);
    return ok;
}

static int read_file(FILE *f)
{
    char line[256];

    g_mod.scale = 100;
    while (fgets(line, sizeof line, f)) {
        char key[32], text[64], rest;
        unsigned value;

        line[strcspn(line, "#\r\n")] = 0;
        if (!line[strspn(line, " \t")])
            continue;
        if (sscanf(line, " %31[a-z] = %63s %c", key, text, &rest) != 2)
            return 0;
        if (!strcmp(key, "backdrop")) {
            /* The game's backdrop is the fallback: the pack comes from the player's own ROM. */
            g_mod.has_backdrop = read_backdrop(text);
            if (!g_mod.has_backdrop)
                fprintf(stderr, "eidos: new-game-professor.txt: no valid backdrop %s\n", text);
            continue;
        }
        if (sscanf(text, "%u%c", &value, &rest) != 1 || value == 0 || value > 65535)
            return 0;
        if (!strcmp(key, "professor")) g_mod.professor = value;
        else if (!strcmp(key, "friend")) g_mod.friend = value;
        else if (!strcmp(key, "rival")) g_mod.rival = value;
        else if (!strcmp(key, "scale")) g_mod.scale = value;
        else if (!strcmp(key, "pokemon")) g_mod.pokemon = value;
        else if (!strcmp(key, "music")) g_mod.music = value;
        else if (!strcmp(key, "lines")) g_mod.lines = value;
        else return 0;
    }
    return g_mod.professor && g_mod.friend && g_mod.rival && g_mod.pokemon && g_mod.lines > LAST_LINE && g_mod.scale <= 400 &&
           bw_trainer_class_valid(g_mod.professor) && bw_trainer_class_valid(g_mod.friend) && bw_trainer_class_valid(g_mod.rival);
}

void bw_professor_end(void)
{
    memset(&g_mod, 0, sizeof g_mod);
    memset(g_made, 0, sizeof g_made);
}

void bw_professor_begin(void)
{
    char path[1024];
    FILE *f;

    bw_professor_end();
    if (bw_data_path(path, sizeof path, "new-game-professor.txt") != 0 || (f = fopen(path, "rb")) == NULL)
        return;
    if (!read_file(f)) {
        fprintf(stderr, "eidos: invalid new-game-professor.txt, using the original intro\n");
        bw_professor_end();
    }
    fclose(f);
}

u32 bw_professor_class(void) { return g_mod.professor; }
u32 bw_professor_friend(void) { return g_mod.friend; }
u32 bw_professor_rival(void) { return g_mod.rival; }
u32 bw_professor_scale(void) { return g_mod.scale; }
u32 bw_professor_pokemon(void) { return g_mod.pokemon; }
const u8 *bw_professor_backdrop(void) { return g_mod.has_backdrop ? g_mod.backdrop : NULL; }

static void set(BwIntroRow *row, u32 tag, u32 a, u32 b)
{
    row->tag = tag;
    row->data[0] = a;
    row->data[1] = b;
    row->data[2] = row->data[3] = 0;
    row->tail = 0;
}

/* A wait of -1 frames ends at once. Rows keep their places: a question picks
 * one of the two rows after it, and the shortened intro counts them. */
static void skip(BwIntroRow *row) { set(row, TAG_WAIT, (u32)-1, 0); }

static void say(BwIntroRow *row, u32 line) { set(row, TAG_TEXT, g_mod.lines + line - FIRST_LINE, 1); }

/* The professor's picture has a single pose: no animation, no moving lips. */
static void adapt(BwIntroRow *row)
{
    u32 tail = row->tail;

    switch (row->tag) {
    case TAG_BGM:
        if (g_mod.music) row->data[0] = g_mod.music;
        break;
    case TAG_ADD:
        if (row->data[1]) row->data[1] = g_mod.pokemon;
        break;
    case TAG_ANIM:
    case TAG_ANIM_ENDED:
    case TAG_ANIM_CLEAR:
        if (row->data[0] == 0) skip(row);
        break;
    case TAG_TALK:
        if (row->data[0] >= FIRST_LINE && row->data[0] <= LAST_LINE && row->data[0] != YES && row->data[0] != NO)
            say(row, row->data[0]);
        break;
    }
    row->tail = tail;
}

/* The throw of the ball belongs to the animation of the game's professor. Keep
 * a short breath, then the ball opens (row 11). */
static void throw_ball(BwIntroRow *row)
{
    set(row + 5, TAG_WAIT, 20, 0);
    for (int i = 6; i <= 9; i++) skip(row + i);
}

/* After the name: the game's band with two friends and the player between
 * them. All three are pictures of trainer classes: the game's actor of the
 * player has a white outline that such pictures lack. */
static void friends(BwIntroRow *row)
{
    static const u32 left = BW_PROFESSOR_FRIEND_SLOT, right = BW_PROFESSOR_RIVAL_SLOT,
                     player = BW_PROFESSOR_PLAYER_SLOT;

    row[19] = row[17];              /* on to the last scenario */
    say(row + 2, 22);
    set(row + 3, TAG_ALPHA, 0, 0);
    set(row + 4, TAG_BAND_IN, 0, 0);
    set(row + 5, TAG_ALPHA, left, 1);
    say(row + 6, 23);
    set(row + 7, TAG_ALPHA, right, 1);
    say(row + 8, 24);
    set(row + 9, TAG_ALPHA, player, 1);
    say(row + 10, 25);
    set(row + 11, TAG_ALPHA, left, 0);
    set(row + 12, TAG_ALPHA, right, 0);
    row[11].tail = row[12].tail = 1;    /* the three together */
    set(row + 13, TAG_ALPHA, player, 0);
    set(row + 14, TAG_BAND_OUT, 0, 0);
    set(row + 15, TAG_ALPHA, 0, 1);
    set(row + 16, TAG_SAVE_NOTE, 0, 0);
    set(row + 17, TAG_SAVE_WAIT, 0, 0);
    say(row + 18, 26);
}

const BwIntroRow *bw_professor_rows(u32 n, const BwIntroRow *game)
{
    BwIntroRow *rows;
    u32 i;

    if (!g_mod.professor || n >= SCENARIOS)
        return game;
    rows = g_rows[n];
    if (g_made[n])
        return rows;
    for (i = 0; i < ROW_COUNT[n]; i++) {
        rows[i] = game[i];
        adapt(&rows[i]);
    }
    if (n == 3) throw_ball(rows);
    if (n == 9) friends(rows);
    g_made[n] = 1;
    return rows;
}
