/*
 * patches: src/game/ov074/fld3d_ci_name.c FLD3D_CI_GetNameRow
 *
 * The versus cut-in of a trainer class that a mod adds (sdk/trainer_class.c)
 * takes its picture and name from the class, in the layout of the row the
 * game chose. The game's classes keep their row.
 *
 * symbols:
 *   g_Fld3dCiNameRows  0x021F54F0  data  ov074  a4
 */

typedef unsigned int u32;

typedef struct Fld3dCiNameRow {
    u32 sequenceId;
    u32 chrFile;
    u32 plttFile;
    u32 nameMsgId;
    u32 nameLayout;
} Fld3dCiNameRow;

extern const Fld3dCiNameRow g_Fld3dCiNameRows[];
extern const Fld3dCiNameRow *bw_trainer_class_row(const Fld3dCiNameRow *row);

const Fld3dCiNameRow *FLD3D_CI_GetNameRow(int index)
{
    return bw_trainer_class_row(&g_Fld3dCiNameRows[index]);
}
