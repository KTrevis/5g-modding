/* The UI thread publishes a retained window. Only the game thread touches
 * EGL. Switching drawables keeps all DS textures in SDL's GLES context. */
#include "host.h"

#ifdef __ANDROID__
#include "display_viewport.h"
#include <EGL/egl.h>
#include <SDL3/SDL.h>
#include <android/native_window_jni.h>
#include <android/log.h>
#include <pthread.h>

static pthread_mutex_t lock = PTHREAD_MUTEX_INITIALIZER;
static ANativeWindow *window;
static unsigned generation;
static int down, pending;
static float px, py;

JNIEXPORT void JNICALL Java_org_projectholon_eidos_SecondDisplay_surface(
    JNIEnv *env, jclass cls, jobject surface)
{
    ANativeWindow *next = surface ? ANativeWindow_fromSurface(env, surface) : NULL;
    pthread_mutex_lock(&lock);
    if (window) ANativeWindow_release(window);
    window = next;
    generation++;
    pending = down = 0;
    pthread_mutex_unlock(&lock);
}

JNIEXPORT void JNICALL Java_org_projectholon_eidos_SecondDisplay_stylus(
    JNIEnv *env, jclass cls, jfloat x, jfloat y, jboolean pressed)
{
    pthread_mutex_lock(&lock);
    if (pressed) {
        px = x;
        py = y;
        pending = 1;    /* keep a short tap until the next input pump */
    }
    down = pressed;
    pthread_mutex_unlock(&lock);
}

static EGLDisplay display;
static EGLSurface primary, secondary;
static EGLContext context;
static unsigned seen;
static EGLint width, height;
static int requested_mode = -1;

/* The game owns settings.ini. Send only committed changes to the UI thread. */
static void request_mode(int mode)
{
    JNIEnv *env = SDL_GetAndroidJNIEnv();
    jobject activity = SDL_GetAndroidActivity();
    if (!activity) return;
    jclass cls = (*env)->GetObjectClass(env, activity);
    jmethodID method = (*env)->GetMethodID(env, cls, "setScreenMode", "(I)V");
    if (method) {
        (*env)->CallVoidMethod(env, activity, method, mode);
        requested_mode = mode;
    }
    (*env)->DeleteLocalRef(env, cls);
    (*env)->DeleteLocalRef(env, activity);
}

void second_display_release(void)
{
    if (secondary) eglDestroySurface(display, secondary);
    secondary = EGL_NO_SURFACE;
    seen = 0;
}

static void failed(const char *operation)
{
    __android_log_print(ANDROID_LOG_WARN, "EidosDisplay", "%s failed (EGL %x)", operation, eglGetError());
    if (secondary) eglDestroySurface(display, secondary);
    secondary = EGL_NO_SURFACE;
}

static void attach(ANativeWindow *next)
{
    EGLConfig config;
    EGLint id, count;
    display = eglGetCurrentDisplay();
    context = eglGetCurrentContext();
    if (!eglQueryContext(display, context, EGL_CONFIG_ID, &id) ||
        !eglChooseConfig(display, (EGLint[]){EGL_CONFIG_ID, id, EGL_NONE}, &config, 1, &count) || !count) {
        failed("config");
        return;
    }
    secondary = eglCreateWindowSurface(display, config, next, NULL);
    if (!secondary || !eglQuerySurface(display, secondary, EGL_WIDTH, &width) ||
        !eglQuerySurface(display, secondary, EGL_HEIGHT, &height) || width < 4 || height < 4) {
        failed("surface");
        return;
    }
    __android_log_print(ANDROID_LOG_INFO, "EidosDisplay", "Attached %dx%d", width, height);
}
#endif

u32 w2c_env_EidosDisplayPoll(struct w2c_env *e, u32 x, u32 y, u32 mode)
{
#ifdef __ANDROID__
    if ((int)mode != requested_mode) request_mode((int)mode);
    pthread_mutex_lock(&lock);
    if (generation != seen) {
        ANativeWindow *next = window;
        if (next) ANativeWindow_acquire(next);
        unsigned current = generation;
        pthread_mutex_unlock(&lock);
        second_display_release();
        seen = current;
        if (next) {
            attach(next);
            ANativeWindow_release(next);
        } else {
            __android_log_print(ANDROID_LOG_INFO, "EidosDisplay", "Detached");
        }
        return secondary != EGL_NO_SURFACE;
    }
    int touch = pending || down;
    float tx = px, ty = py;
    pending = 0;
    pthread_mutex_unlock(&lock);
    if (!secondary) return 0;
    if (touch) {
        EidosDisplayViewport v = eidos_ds_screen_viewport(width, height);
        if (eidos_display_touch(v, tx, ty, host_ptr(x, 4), host_ptr(y, 4))) {
            return 2;
        }
    }
    return 1;
#else
    return 0;
#endif
}

u32 w2c_env_EidosDisplayBegin(struct w2c_env *e, u32 w, u32 h)
{
#ifdef __ANDROID__
    if (!secondary) return 0;
    primary = eglGetCurrentSurface(EGL_DRAW);
    if (!eglMakeCurrent(display, secondary, secondary, context)) {
        failed("bind");
        return 0;
    }
    *(int *)host_ptr(w, 4) = width;
    *(int *)host_ptr(h, 4) = height;
    return 1;
#else
    return 0;
#endif
}

u32 w2c_env_EidosDisplayEnd(struct w2c_env *e)
{
#ifdef __ANDROID__
    if (!eglSwapBuffers(display, secondary)) failed("swap");
    if (!eglMakeCurrent(display, primary, primary, context)) failed("restore");
    return secondary != EGL_NO_SURFACE;
#else
    return 0;
#endif
}
