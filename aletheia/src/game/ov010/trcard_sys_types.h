#ifndef GAME_OV010_TRCARD_SYS_TYPES_H
#define GAME_OV010_TRCARD_SYS_TYPES_H

#include "../types.h"

/* Parameter block of the trainer card proc (24 bytes, copied into the work). */
typedef struct TrainerCardParam {
    struct TrainerCardProfile *profile;/* 0x00: caller's game data on entry, profile buffer in the work copy */
    void *saveData;                 /* 0x04 */
    u32 linkFlag;                   /* 0x08 */
    u32 nextScreen;                 /* 0x0C: set by the card proc, selects the next state */
    u32 result;                     /* 0x10 */
    u32 startScreen;                /* 0x14 */
} TrainerCardParam;

typedef struct TrainerCardWork {
    u32 heapId;                     /* 0x00 */
    u8 pad04[4];
    struct ProcSys *childProc;      /* 0x08 */
    void *playerSave;               /* 0x0C: parameter slot of the edit and badge procs */
    u8 pad10[4];
    u16 *editedBeacon;              /* 0x14 */
    TrainerCardParam *param;        /* 0x18 */
    int outfit;                     /* 0x1C */
} TrainerCardWork;

#endif
