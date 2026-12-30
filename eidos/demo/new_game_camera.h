#ifndef EIDOS_NEW_GAME_CAMERA_H
#define EIDOS_NEW_GAME_CAMERA_H

#include <stdio.h>

/* A track blends three map anchors per sample. CAM2 adds a yaw and a pitch in
 * degrees, relative to the field camera. Only one new game can be active.
 * Keep the samples outside the DS event heap. */
typedef struct { double a, b, c, zoom, yaw, pitch; } CameraSample;
typedef struct {
    unsigned count, fade_in, fade_out, hide_player;
    CameraSample samples[1801];
} CameraTrack;

static int read_camera_track(FILE *file, CameraTrack *track)
{
    unsigned version;
    if (fscanf(file, "CAM%1u %5u %2u %2u %2u", &version, &track->count, &track->fade_in,
               &track->fade_out, &track->hide_player) != 5 ||
        version < 1 || version > 2 ||
        track->count < 2 || track->count > sizeof track->samples / sizeof track->samples[0] ||
        track->fade_in > 1 || track->fade_out > 1 || track->hide_player > 1)
        return 0;
    for (unsigned i = 0; i < track->count; ++i) {
        CameraSample *s = &track->samples[i];
        if (fscanf(file, "%25lf %25lf %25lf %25lf", &s->a, &s->b, &s->c, &s->zoom) != 4 ||
            !(s->a >= 0 && s->b >= 0 && s->c >= 0 && s->zoom >= 0.25 && s->zoom <= 4))
            return 0;
        s->yaw = s->pitch = 0;
        if (version == 2 &&
            (fscanf(file, "%25lf %25lf", &s->yaw, &s->pitch) != 2 ||
             !(s->yaw >= -180 && s->yaw <= 180 && s->pitch >= -90 && s->pitch <= 90)))
            return 0;
        double sum = s->a + s->b + s->c;
        if (!(sum >= 0.999999 && sum <= 1.000001))
            return 0;
    }
    char extra;
    return fscanf(file, " %c", &extra) == EOF && !ferror(file);
}

static int coordinate(int origin, const int *p, const CameraSample *s)
{
    double tiles = s->a * p[0] + s->b * p[2] + s->c * p[4];
    return origin + 32768 + (int)(65536 * tiles);
}

/* DS angles use 65536 units per turn. */
static unsigned short camera_yaw(unsigned origin, const CameraSample *s)
{
    return (unsigned short)((int)origin + (int)(s->yaw * 65536 / 360));
}

/* Keep the camera above the ground and short of straight down. */
static unsigned short camera_pitch(unsigned origin, const CameraSample *s)
{
    int pitch = (int)origin + (int)(s->pitch * 65536 / 360);
    return (unsigned short)(pitch < 1024 ? 1024 : pitch > 15360 ? 15360 : pitch);
}

#endif
