#ifndef BW_BATTLE_PROFILE_H
#define BW_BATTLE_PROFILE_H

/* Profiles are copied before the field task yields. A zeroed profile
 * leaves action selection, party entry, capture and presentation native. */
enum { BW_BATTLE_COMMANDS = 4, BW_BATTLE_LAST_BALL = 16, BW_NEAR_TRAINER = 8 };
enum { BW_STAY, BW_PLAYER_LEAVES, BW_OPPONENT_LEAVES };
enum { BW_NO_MASK, BW_FIXED_MASK, BW_TIMED_MASK };
typedef char BwBattleText[128];
typedef struct {
    BwBattleText label, message;
    int icon, impact, escape;
} BwBattleCommand;
typedef struct BwBattleProfile {
    BwBattleCommand commands[BW_BATTLE_COMMANDS];
    BwBattleText stock, status[4], intro[2];
    int markSeen, frames, ball, release;
    int mask, demo, instructor, instructorRig, stockCount, maskColor;
    int releaseFrame, flightFrames, throwFrames;
    int trainer, commandsEnabled, interactive, originalBackdrop;
} BwBattleProfile;
extern BwBattleProfile bw_battle_profile;

/* A ball is resolved before the optional escape. The client can resolve
 * a command immediately or wait for the owner to supply the turn. */
typedef struct { int ball, escape; } BwScriptedTurn;
/* Each temporary partner brings one Pokemon and four single-target moves. */
typedef struct { unsigned short species, level, moves[4]; } BwRivalMon;
/* Two partners and up to three opposing names, in portrait order. */
typedef struct { char label[5][33]; } BwVsNames;
typedef struct { char name[49]; BwRivalMon allies[2]; BwVsNames vs; } BwRivalDuel;
typedef struct {
    int rivalTriple, vsFrame, vsHold;
    BwVsNames vs;
    BwRivalMon allies[2]; /* zero for the standalone demo, which supplies its own party */
    /* Projected release points in particle coordinates, by near lane. */
    struct { int x, y, frames; } throwHand[3];
    int active, stock, choice, ready, delay, body, throwFrame, reacting;
    int caught, shakes, flee, mood, attached;
    int level, species, reaction, timer, revealed, music;
    BwScriptedTurn turn;
    unsigned owner; /* One-based mod slot. Cleared with the encounter. */
} BwBattleState;
extern BwBattleState bw_battle;

static inline int bw_opponent_masked(void)
{
    return bw_battle_profile.mask != BW_NO_MASK && !bw_battle.revealed;
}

static inline BwScriptedTurn *bw_scripted_turn(void)
{
    return bw_battle_profile.commandsEnabled ? &bw_battle.turn : 0;
}

static inline const BwBattleCommand *bw_scripted_command(int choice)
{
    if (!bw_battle_profile.commandsEnabled || choice < 1 || choice > BW_BATTLE_COMMANDS) return 0;
    return &bw_battle_profile.commands[choice-1];
}

#endif
