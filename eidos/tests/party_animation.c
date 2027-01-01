/* A recycled party cursor can still point into the previous sequence. */
#include <assert.h>
#include "nns_g2d_multi_cell_animation.c"

/* None of these may run before the first successful bind. */
BOOL NNS_G2dTickAnimCtrl(AnimCtrl *ctrl, fx32 frames) { assert(0); return 0; }
int NNSi_G2dSetCellAnimationCurrentFrame(void *ctrl, u32 index) { assert(0); return 0; }
void NNS_G2dResetCellAnimation(AnimCtrl *ctrl) { assert(0); }

struct NodeRec *NNSi_G2dGetCellAnimationCurrentSequence(AnimCtrl *ctrl) {
    return ctrl->pActiveCurrent->pContent;
}
void *NNS_G2dGetCellDataByIdx(CellDataBank *bank, u32 index) { return bank; }
void NNSi_G2dSrtcInitControl(SRTControl *ctrl, u32 mode) {}
void NNS_G2dSetSRTScale(SRTControl *ctrl, u32 x, u32 y) {}
void NNS_G2dSetSRTRotate(SRTControl *ctrl, u16 angle) {}
void NNS_G2dSetSRTTranslate(SRTControl *ctrl, s16 x, s16 y) {}
CellTransferState *NNSi_G2dRequestCellTransferState(u32 id, u32 off, u32 size) { return 0; }

int main(void)
{
    MultiCellAnim multi = {0};
    NNSi_G2dTickMCInstance(&multi.mc, 4096);
    NNS_G2dSetMCAnimationSpeed(&multi, 4096);
    NodeRec node = {0};
    AnimFrameData frames[2] = {{&node, 1, 0}, {&node, 1, 0}};
    AnimSequenceData seq = {.numFrames=1, .pAnmFrameArray=frames};
    CellDataBank bank = {0};
    CellAnim anim = {.pCellDataBank=&bank};
    anim.animCtrl.bActive = 1;
    NNS_G2dTickCellAnimation(&anim, 4096);
    NNS_G2dSetCellAnimationCurrentFrame(&anim, 0);
    NNS_G2dRestartCellAnimation(&anim);
    assert(!bw_cell_sequence_valid(0));
    seq.numFrames = 0;
    assert(!bw_cell_sequence_valid(&seq));
    seq.numFrames = 1;
    anim.animCtrl.pAnimSequence = &seq;
    anim.animCtrl.pCurrent = frames + 1;
    anim.animCtrl.pActiveCurrent = frames + 1;
    NNS_G2dTickCellAnimation(&anim, 4096);
    NNS_G2dSetCellAnimationCurrentFrame(&anim, 0);
    NNS_G2dRestartCellAnimation(&anim);
    anim.animCtrl.pCurrent = (void *)((char *)frames + 1);
    NNS_G2dTickCellAnimation(&anim, 4096);
    assert(!bw_cell_active_valid(&anim.animCtrl));
    NNSi_G2dRefreshCellAnimation(&anim);
    assert(!anim.pCurrentCell);
    anim.animCtrl.pActiveCurrent = 0;
    NNSi_G2dRefreshCellAnimation(&anim);
    anim.animCtrl.pActiveCurrent = frames;
    NNSi_G2dRefreshCellAnimation(&anim);
    assert((void *)anim.pCurrentCell == &bank);
    return 0;
}
