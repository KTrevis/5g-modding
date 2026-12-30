/* Worker threads only publish input. SDL devices belong to the game thread. */
#include "switch2_input.h"
#include <string.h>

static SDL_SpinLock lock;
static bool running;
typedef struct {
    Uint64 id;
    Uint16 pid;
    Uint8 data[62];
    bool dirty;
} Report;
static Report reports[8];
static SDL_Joystick *sticks[8];
static Uint64 opened[8];

static void publish(Uint64 id, Uint16 pid, const Uint8 *data)
{
    SDL_LockSpinlock(&lock);
    int slot = -1;
    for (int i = 0; running && i < 8; ++i) {
        if (reports[i].id == id) { slot = i; break; }
        if (!reports[i].id && data) slot = i;
    }
    if (slot >= 0) {
        Report *r = &reports[slot];
        r->id = data ? id : 0;
        r->pid = pid;
        if (data) memcpy(r->data, data, sizeof r->data);
        r->dirty = true;
    }
    SDL_UnlockSpinlock(&lock);
}

/* Wii U adapter report 0x21 contains four independent nine-byte slots.
 * Convert the sticks and buttons to the shared GameCube layout. */
static void adapter(Uint64 id, const Uint8 *data)
{
    for (int i = 0; i < 4; ++i) {
        const Uint8 *p = data ? data + 1 + i * 9 : NULL;
        if (!p || !(p[0] & 0x30)) {
            publish(id + i, GC2, NULL);
            continue;
        }
        Uint8 d[62] = {0};
        d[4] = ((p[1] & 1) << 3) | ((p[1] & 2) << 1) | ((p[1] & 4) >> 1) |
               ((p[1] & 8) >> 3) | ((p[2] & 2) << 6);
        d[5] = (p[2] & 1) << 1;
        d[6] = ((p[1] & 16) >> 1) | ((p[1] & 32) >> 3) | ((p[1] & 192) >> 6);
        for (int j = 0; j < 2; ++j) {
            Uint8 x = p[3+2*j], y = p[4+2*j];
            d[10+3*j] = x << 4;
            d[11+3*j] = x >> 4;
            d[12+3*j] = y;
            d[60+j] = p[2] & (8 >> j) ? 255 : p[7+j];
        }
        publish(id + i, GC2, d);
    }
}

void nintendo_report(Uint64 id, Uint16 pid, const Uint8 *data, size_t len)
{
    if (pid == 0x0337) {
        if (!len || (len >= 37 && data[0] == 0x21)) adapter(id, len ? data : NULL);
    } else if (!len || len >= 62) {
        publish(id, pid, len ? data : NULL);
    }
}

#ifdef EIDOS_PAD_TEST
static void nintendo_scan(void) {}
static void nintendo_stop(void) {}
#elif defined(SDL_PLATFORM_ANDROID)
#include <jni.h>
JNIEXPORT void JNICALL Java_org_projectholon_eidos_NintendoInput_report(
    JNIEnv *env, jclass cls, jlong id, jint pid, jbyteArray packet)
{
    Uint8 buf[62];
    int n = packet ? (*env)->GetArrayLength(env, packet) : 0;
    if (n > 62) n = 62;
    if (n) (*env)->GetByteArrayRegion(env, packet, 0, n, (jbyte *)buf);
    nintendo_report(id, pid, buf, n);
}

static void android_input(int action)
{
    JNIEnv *env = SDL_GetAndroidJNIEnv();
    jobject activity = SDL_GetAndroidActivity();
    if (!activity) return;
    jclass cls = (*env)->GetObjectClass(env, activity);
    jmethodID method = (*env)->GetMethodID(env, cls, "nintendoInput", "(I)V");
    if (method) (*env)->CallVoidMethod(env, activity, method, action);
    (*env)->DeleteLocalRef(env, cls);
    (*env)->DeleteLocalRef(env, activity);
}
#else
void nintendo_scan(void);
void nintendo_stop(void);
#ifdef SDL_PLATFORM_WINDOWS
void nintendo_usb_start(void);
#endif
#endif

void switch2_start(void)
{
    if (running) return;
#ifndef EIDOS_PAD_TEST
    if (SDL_getenv("EIDOS_WINDOW_HIDDEN")) return;
#endif
    SDL_LockSpinlock(&lock);
    running = true;
    SDL_UnlockSpinlock(&lock);
#ifdef SDL_PLATFORM_ANDROID
    android_input(1);
#elif defined(SDL_PLATFORM_WINDOWS) && !defined(EIDOS_PAD_TEST)
    nintendo_usb_start();
#endif
}

void switch2_scan(void)
{
    if (!running) return;
#ifdef SDL_PLATFORM_ANDROID
    android_input(2);
#else
    nintendo_scan();
#endif
}

void switch2_pump(void)
{
    if (!running) return;
    for (int i = 0; i < 8; ++i) {
        SDL_LockSpinlock(&lock);
        Report r = reports[i];
        reports[i].dirty = false;
        SDL_UnlockSpinlock(&lock);
        if (!r.dirty) continue;
        if (opened[i] != r.id) {
            switch2_close(sticks[i]);
            sticks[i] = r.id ? switch2_open(r.pid) : NULL;
            opened[i] = sticks[i] ? r.id : 0;
        }
        switch2_report(sticks[i], r.pid, r.data, sizeof r.data);
    }
}

void switch2_stop(void)
{
    if (!running) return;
    SDL_LockSpinlock(&lock);
    running = false;
    memset(reports, 0, sizeof reports);
    SDL_UnlockSpinlock(&lock);
#ifdef SDL_PLATFORM_ANDROID
    android_input(0);
#else
    nintendo_stop();
#endif
    for (int i = 0; i < 8; ++i) {
        switch2_close(sticks[i]);
        sticks[i] = NULL;
        opened[i] = 0;
    }
}
