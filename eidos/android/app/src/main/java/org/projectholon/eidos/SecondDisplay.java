package org.projectholon.eidos;

import android.app.Activity;
import android.app.Presentation;
import android.hardware.display.DisplayManager;
import android.os.Bundle;
import android.util.Log;
import android.view.Display;
import android.view.MotionEvent;
import android.view.Surface;
import android.view.SurfaceHolder;
import android.view.SurfaceView;
import android.view.View;
import android.view.WindowManager;

// SDL keeps the gamepad and lifecycle on the main activity. Only the stylus
// belongs to the presentation. All callbacks here run on Android's UI thread.
final class SecondDisplay implements DisplayManager.DisplayListener {
    private final Activity activity;
    private final DisplayManager manager;
    private Panel panel;
    private boolean running;

    SecondDisplay(Activity activity) {
        this.activity = activity;
        manager = activity.getSystemService(DisplayManager.class);
    }

    void start() {
        running = true;
        manager.registerDisplayListener(this, null);
        refresh();
    }

    void stop() {
        running = false;
        manager.unregisterDisplayListener(this);
        close();
    }

    private void close() {
        Panel old = panel;
        panel = null;
        if (old != null) {
            surface(null);
            old.dismiss();
        }
    }

    @Override public void onDisplayAdded(int id) { refresh(); }
    @Override public void onDisplayChanged(int id) { refresh(); }
    @Override public void onDisplayRemoved(int id) { refresh(); }

    private void refresh() {
        if (!running) return;
        int main = activity.getWindowManager().getDefaultDisplay().getDisplayId();
        for (Display display : manager.getDisplays(DisplayManager.DISPLAY_CATEGORY_PRESENTATION)) {
            if (display.getDisplayId() == main || display.getState() == Display.STATE_OFF) continue;
            if (panel != null && panel.getDisplay().getDisplayId() == display.getDisplayId()) return;
            close();
            panel = new Panel(display);
            try {
                panel.show();
                return;
            } catch (WindowManager.InvalidDisplayException | WindowManager.BadTokenException e) {
                Log.w("EidosDisplay", "Presentation unavailable", e);
                close();
            }
        }
        close();
    }

    private static native void surface(Surface surface);
    private static native void stylus(float x, float y, boolean down);

    private final class Panel extends Presentation implements SurfaceHolder.Callback {
        Panel(Display display) {
            super(activity, display);
            getWindow().addFlags(WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE |
                                 WindowManager.LayoutParams.FLAG_FULLSCREEN);
        }

        @Override protected void onCreate(Bundle state) {
            super.onCreate(state);
            SurfaceView view = new SurfaceView(getContext());
            view.setSystemUiVisibility(View.SYSTEM_UI_FLAG_HIDE_NAVIGATION |
                                       View.SYSTEM_UI_FLAG_IMMERSIVE_STICKY);
            view.getHolder().addCallback(this);
            view.setOnTouchListener((v, event) -> {
                if (panel != this) return false;
                int action = event.getActionMasked();
                if (action == MotionEvent.ACTION_POINTER_DOWN || action == MotionEvent.ACTION_POINTER_UP)
                    return true;
                stylus(event.getX(), event.getY(),
                       action == MotionEvent.ACTION_DOWN || action == MotionEvent.ACTION_MOVE);
                return true;
            });
            setContentView(view);
        }

        @Override public void surfaceCreated(SurfaceHolder holder) {}
        @Override public void surfaceChanged(SurfaceHolder holder, int format, int w, int h) {
            if (panel == this) surface(holder.getSurface());
        }
        @Override public void surfaceDestroyed(SurfaceHolder holder) {
            if (panel == this) surface(null);
        }
    }
}
