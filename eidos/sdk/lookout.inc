/* A remote field view for indexed screens. The DS field, its actors and
 * its camera stay in the original zone. Only presentation changes. */
extern void GF_STANDARD_GetCachedTime(uint32_t *clock) WEAK;
static int lookout_gpu_available;
static struct {
    BmapScene map;
    G3dBackdrop camera;
    unsigned zone, frame;
    int x, z;
} lookout;

static void lookout_close(void)
{
    if (!lookout.camera.valid) return;
    g3d_hw_backdrop_forget(&lookout.map);
    bmap_free(&lookout.map);
    memset(&lookout, 0, sizeof lookout);
}

int bw_lookout_view(unsigned zone, int x, int z, int pan, int lift)
{
    G3dBackdrop *b = &lookout.camera;
    if (!lookout_gpu_available) return 0;
    if (battle_on() || g_job || g_prep.thread || x < 0 || z < 0) return 0;
    float px = x*16.0f+8, pz = z*16.0f+8;
    if (!b->valid || zone != lookout.zone || x != lookout.x || z != lookout.z) {
        lookout_close();
        /* The map loader shares archives and a texture cache with the
         * battle warm-up and the edge builder. Finish their reads first. */
        warm_wait();
        if (eidos_map_edges_ahead_wait) eidos_map_edges_ahead_wait();
        uintptr_t gs = bw_dsref__GameSystemGlobal ? (uintptr_t)*(void **)bw_dsref__GameSystemGlobal : 0;
        void *gd = gs ? *(void **)(gs + 0x1C) : NULL;
        int season = gd && GAME_DATA_GetSeason ? GAME_DATA_GetSeason(gd) & 3 : 0;
        uint32_t clock[3] = {12,0,0};
        if (GF_STANDARD_GetCachedTime) GF_STANDARD_GetCachedTime(clock);
        bmap_live_set(0xFFFFFFFFu, NULL, 0);
        bmap_set_field_matrix(NULL);
        bmap_set_rider(0,0,0,0);
        bmap_set_weather(-1);
        if (bmap_build(&lookout.map, zone, px, pz, season, clock[0], clock[1]) != 0) return 0;
        lookout.zone = zone;
        lookout.x = x;
        lookout.z = z;
        b->valid = 1;
        b->scene = &lookout.map;
        b->scene_gen = ++g_placed_n;
        memcpy(b->sky, lookout.map.clear, 3);
        b->up[1] = 1;
        b->znear = 1;
        b->zfar = 1200;
        b->aspect = 4.0f/3;
        b->fovy_sin = sinf(0.349066f);
        b->fovy_cos = cosf(0.349066f);
        b->target[1] = bmap_ground_y(&lookout.map, px, pz) + 4;
    }
    lookout.frame = bw_input_frame_number();
    b->target[0] = px + pan/16.0f;
    b->target[2] = pz + lift/16.0f;
    b->eye[0] = b->target[0];
    b->eye[1] = b->target[1] + 190;
    b->eye[2] = b->target[2] + 142;
    return 1;
}

/* Leave the game's snapshot intact for screen captures and the DS compositor. */
const G3dSnapshot *bw_lookout_snapshot(const G3dSnapshot *field)
{
    static G3dSnapshot view;
    lookout_gpu_available = 1;
    if (!lookout.camera.valid) return field;
    if (bw_input_frame_number() - lookout.frame > 1 || battle_on()) {
        lookout_close();
        return field;
    }
    if (!field) return NULL;
    view.serial = field->serial;
    view.clear_depth = 0x7fff;
    view.backdrop = lookout.camera;
    return &view;
}
