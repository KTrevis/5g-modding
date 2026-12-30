/*
 * patches: src/game/ov010/fldmmdl.c FLDMMDL_SysDeleteZoneChangeMmdl FLDMMDL_UpdateSysProc FLDMMDL_ExecMove
 * keeps declarations
 *
 * The player walked into another zone: the game deletes every person not
 * marked to stay (MMDL_STABIT_ZONE_DEL_OFF).  In the one-screen layout the
 * people of the zone left behind are still in view: sdk/zone_people.c first
 * turns the ones the zone lists into copies, marked to stay.  The loop is
 * the game's own.
 *
 * The follower moves after everyone else and before the sprites are placed.
 * Moved any later, it would be drawn one update behind the player.
 *
 * symbols:
 *   FLDMMDL_BLACT_Update  0x0219C5FC  thumb  ov021
 */

struct MmdlSys;
struct Mmdl;

extern void eidos_zone_people_leave(void *sys);         /* sdk/zone_people.c */
extern int FLDMMDL_SysSearchUseMmdl(const struct MmdlSys *sys, struct Mmdl **out, unsigned *iter);
extern unsigned FLDMMDL_CheckStatusBit(struct Mmdl *mmdl, unsigned bit);
extern unsigned short FLDMMDL_GetObjId(struct Mmdl *mmdl);
extern void FLDMMDL_DeleteMmdl(struct Mmdl *mmdl);
extern struct TcbSys *FLDMMDL_SysGetTcbSys(struct MmdlSys *sys);
extern struct MmdlSys *FLDMMDL_GetMmdlSys(struct Mmdl *mmdl);
extern int FLDMMDL_CheckStatusBitUse(struct Mmdl *mmdl);
extern void FLDMMDL_UpdateMove(struct Mmdl *mmdl);
extern void FLDMMDL_UpdateDraw(struct Mmdl *mmdl);
extern void FLDMMDL_BLACT_Update(struct MmdlSys *sys);
extern void TCB_Main(struct TcbSys *sys);
extern struct Mmdl *eidos_follower_model(void);         /* sdk/follower.inc */
extern void eidos_follower_load(void);
extern void eidos_follower_begin(void);
extern void eidos_follower_end(void);

#define MMDL_STABIT_ZONE_DEL_OFF 0x0020u    /* kept on zone change (fldmmdl_types.h) */

void FLDMMDL_SysDeleteZoneChangeMmdl(struct MmdlSys *sys)
{
    unsigned iter;
    struct Mmdl *mmdl;
    unsigned zoneDelOff = MMDL_STABIT_ZONE_DEL_OFF;

    eidos_zone_people_leave(sys);
    iter = 0;
    while (FLDMMDL_SysSearchUseMmdl(sys, &mmdl, &iter)) {
        if (FLDMMDL_CheckStatusBit(mmdl, zoneDelOff) == 0) {
            FLDMMDL_GetObjId(mmdl);
            FLDMMDL_DeleteMmdl(mmdl);
        }
    }
}

static void exec_move(struct Mmdl *mmdl)
{
    FLDMMDL_UpdateMove(mmdl);
    if (mmdl == eidos_follower_model())
        eidos_follower_end();
    if (FLDMMDL_CheckStatusBitUse(mmdl) == 1)
        FLDMMDL_UpdateDraw(mmdl);
}

void FLDMMDL_ExecMove(struct Mmdl *mmdl)
{
    if (mmdl != eidos_follower_model())
        exec_move(mmdl);
}

void FLDMMDL_UpdateSysProc(struct MmdlSys *sys)
{
    struct Mmdl *follower;

    eidos_follower_load();
    TCB_Main(FLDMMDL_SysGetTcbSys(sys));
    follower = eidos_follower_model();
    if (follower != 0 && FLDMMDL_GetMmdlSys(follower) == sys) {
        eidos_follower_begin();
        follower = eidos_follower_model();      /* a warp deletes it */
        if (follower != 0)
            exec_move(follower);
    }
    FLDMMDL_BLACT_Update(sys);
}
