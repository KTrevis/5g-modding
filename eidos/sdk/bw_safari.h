#ifndef BW_SAFARI_H
#define BW_SAFARI_H
/* One scripted single battle or native fishing encounter. The client posts a choice, the quest resolves
 * it on the next frame and the server emits the normal capture/escape commands. */
enum { SAFARI_TRAINER = 8 }; /* MCSS near-side trainer slot */
enum { SAFARI_BALL = 1, SAFARI_BAIT, SAFARI_ROCK, SAFARI_RUN };
enum { SAFARI_RELEASE_FRAME = 36, SAFARI_FLIGHT_FRAMES = 26, SAFARI_THROW_FRAMES = 72 };
typedef struct {
    int active, balls, choice, ready, delay, body, throwFrame, reacting;
    int caught, shakes, flee, mood, fishing;
} BwSafari;
extern BwSafari bw_safari;
/* Scripted field encounters share the wild task lifetime. */
typedef struct {
    int tutorial, instructor, ghost, level, species, reaction, timer, revealed, music;
} BwEncounter;
extern BwEncounter bw_encounter;
#endif
