#ifndef EIDOS_NEW_GAME_CAMERA_H
#define EIDOS_NEW_GAME_CAMERA_H

#include <stdio.h>

/* A track blends three map anchors per sample. Only one new game can be
 * active. Keep the samples outside the DS event heap. */
typedef struct { double a, b, c, zoom; } CameraSample;
typedef struct {
    unsigned count, fade_in, fade_out, hide_player;
    CameraSample samples[1801];
} CameraTrack;

static int read_camera_track(FILE *file, CameraTrack *track)
{
    if (fscanf(file, "CAM1 %5u %2u %2u %2u", &track->count, &track->fade_in,
               &track->fade_out, &track->hide_player) != 4 ||
        track->count < 2 || track->count > sizeof track->samples / sizeof track->samples[0] ||
        track->fade_in > 1 || track->fade_out > 1 || track->hide_player > 1)
        return 0;
    for (unsigned i = 0; i < track->count; ++i) {
        CameraSample *s = &track->samples[i];
        if (fscanf(file, "%25lf %25lf %25lf %25lf", &s->a, &s->b, &s->c, &s->zoom) != 4 ||
            !(s->a >= 0 && s->b >= 0 && s->c >= 0 && s->zoom >= 0.25 && s->zoom <= 4))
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

#endif
