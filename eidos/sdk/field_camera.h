/* sdk/field_camera.h -- the field's camera as the frame was drawn with it, in map units (sdk/field_clouds.c). */
#ifndef EIDOS_FIELD_CAMERA_H
#define EIDOS_FIELD_CAMERA_H

typedef struct EidosFieldCam {
    float eye[3], up[3], target[3];
    float fsin, fcos, aspect, znear, zfar;
    float kx, ky, sx;           /* the wide screen's view scale and shift (engine/g3d/mtx.c g3d_mtx_stack_clip) */
} EidosFieldCam;

/* The field while it runs, and how many steps it has taken (sdk/map_edges.c). */
void *eidos_map_edges_field(unsigned *steps);
/* 0: no perspective camera. */
int eidos_field_camera(void *field, EidosFieldCam *c);

#endif
