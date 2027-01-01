/* A missing animation must leave the previous sequence intact. */
#include <assert.h>
#include "nns_g2d_cell_animation.c"

BOOL NNS_G2dTickAnimCtrl(AnimCtrl *ctrl, fx32 frames) { return 0; }

int main(void)
{
    AnimFrameData frame = {.frames = 1};
    AnimSequenceData seq = {.numFrames = 1, .pAnmFrameArray = &frame};
    AnimSequenceData bad = {.numFrames = 1, .loopStartFrameIdx = 1, .pAnmFrameArray = &frame};
    CellAnim anim = {0};
    anim.animCtrl.speed = 4096;
    NNS_G2dSetCellAnimationBank(&anim, &seq);
    assert(anim.animCtrl.pActiveCurrent == &frame);
    NNS_G2dSetCellAnimationBank(&anim, &bad);
    NNS_G2dSetCellAnimationBank(&anim, 0);
    assert(anim.animCtrl.pAnimSequence == &seq && anim.animCtrl.pActiveCurrent == &frame);
    return 0;
}
