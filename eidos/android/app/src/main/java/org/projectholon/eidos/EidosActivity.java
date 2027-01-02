package org.projectholon.eidos;

import android.Manifest;
import android.content.pm.PackageInfo;
import java.security.MessageDigest;
import java.util.Arrays;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.content.pm.PackageManager;
import android.graphics.Insets;
import android.net.Uri;
import android.os.Build;
import android.os.Bundle;
import android.os.Environment;
import android.provider.Settings;
import android.view.Surface;
import android.view.SurfaceHolder;
import android.view.View;
import android.view.WindowInsets;

import org.libsdl.app.SDLActivity;
import org.libsdl.app.SDLSurface;

/*
 * eidos on Android: SDL's activity, with one change to what the game is
 * told about the screen's edges (SDL_GetWindowSafeArea).
 *
 * SDL counts the system's gesture areas (the swipe down from the top, the
 * home gesture at the bottom, the back gestures at the sides) as unsafe.
 * In a fullscreen game those are only places a swipe starts; nothing
 * covers the picture there, so the one-screen layout would leave empty
 * bands for nothing.  The game is told only about what does cover it: the
 * display's cutouts (a camera hole) and the system bars while they show.
 *
 * The surface also asks for 60 frames a second.  A 90 or 120 Hz screen
 * then switches to 60 Hz where it can, and every frame of the game is shown
 * for one refresh; at 120 Hz a frame was shown for one, two or three
 * refreshes as its work crossed a refresh, and at 90 Hz the 59.83 fps clock
 * cannot divide the refresh at all.
 *
 * The player's profiles (saves, settings, mods) live in Documents/eidos on
 * the shared storage, where a file manager or a computer can reach them
 * (host/main.c, public_user_dir).  That needs access to all files from
 * Android 11 on (the storage permission before): the app asks once, at its
 * first start, and the game starts only when the player comes back from the
 * system's page (SDL starts the game's thread once the activity is in front).
 * The folder goes to the game in EIDOS_PUBLIC_DIR, and only while the access
 * is there: without it the profiles stay in the app's own folder.
 */
public class EidosActivity extends SDLActivity {

    private NintendoInput controllers;
    private SecondDisplay displays;
    private volatile boolean updateReady;

    // Called on the update worker. Require the exact installed signing identity
    // on every supported Android release, including API 26 and 27.
    @SuppressWarnings("deprecation")
    public int kantoUpdate(String certificate, int version) {
        if (!BuildConfig.KANTO) return 0;
        try {
            PackageManager pm = getPackageManager();
            PackageInfo current = pm.getPackageInfo(getPackageName(), PackageManager.GET_SIGNATURES);
            if (current.signatures == null || current.signatures.length != 1) return 0;
            if (certificate != null) {
                byte[] hash = MessageDigest.getInstance("SHA-256").digest(current.signatures[0].toByteArray());
                StringBuilder hex = new StringBuilder();
                for (byte b : hash) hex.append(String.format("%02x", b & 255));
                return certificate.equals(hex.toString()) ? current.versionCode : 0;
            }
            PackageInfo apk = pm.getPackageArchiveInfo(KantoApk.file(this).getPath(), PackageManager.GET_SIGNATURES);
            if (apk == null || !getPackageName().equals(apk.packageName) ||
                apk.versionCode != version || version <= current.versionCode ||
                !Arrays.equals(current.signatures, apk.signatures)) return 0;
            updateReady = true;
            return 1;
        } catch (Exception e) {
            android.util.Log.w("Kanto", "Cannot verify update", e);
            return 0;
        }
    }

    // Called after the worker finishes, so an accepted installation cannot
    // interrupt a content transaction. Android owns the permission and install dialogs.
    public void offerKantoUpdate() {
        if (!updateReady) return;
        updateReady = false;
        runOnUiThread(() -> {
            if (isFinishing() || isDestroyed()) return;
            try {
                startActivity(new Intent(Intent.ACTION_VIEW).setDataAndType(KantoApk.URI, KantoApk.TYPE)
                              .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION));
            } catch (RuntimeException e) {
                android.util.Log.w("Kanto", "Cannot start Android installer", e);
            }
        });
    }

    // Called by the SDL game thread.
    public void setScreenMode(int mode) {
        runOnUiThread(() -> {
            if (isDestroyed()) return;
            if (displays == null) displays = new SecondDisplay(this);
            displays.setMode(mode);
        });
    }

    public void nintendoInput(int action) {
        runOnUiThread(() -> {
            if (action == 0) {
                if (controllers != null) controllers.close();
                controllers = null;
            } else if (!isDestroyed()) {
                if (controllers == null) controllers = new NintendoInput(this);
                if (action == 2) controllers.scan();
            }
        });
    }

    @Override
    protected void onDestroy() {
        nintendoInput(0);
        super.onDestroy();
    }

    static class EidosSurface extends SDLSurface {
        EidosSurface(Context context) {
            super(context);
        }

        @Override
        public WindowInsets onApplyWindowInsets(View v, WindowInsets insets) {
            WindowInsets out = super.onApplyWindowInsets(v, insets);

            if (Build.VERSION.SDK_INT >= 30 /* Android 11 (R) */) {
                Insets in = insets.getInsets(WindowInsets.Type.systemBars() |
                                             WindowInsets.Type.displayCutout());

                SDLActivity.onNativeInsetsChanged(in.left, in.right, in.top, in.bottom);
            }
            return out;
        }

        @Override
        public void surfaceCreated(SurfaceHolder holder) {
            super.surfaceCreated(holder);
            if (Build.VERSION.SDK_INT >= 30 /* Android 11 (R) */) {
                holder.getSurface().setFrameRate(60.0f, Surface.FRAME_RATE_COMPATIBILITY_DEFAULT);
            }
        }
    }

    private static final int REQUEST_STORAGE = 0x6569;     /* (not one of SDL's) */

    /* While the system's access page or dialog is up: the game waits for the
     * player's answer before it starts (getArguments).  SDL can start the
     * game's thread in the moment before the page covers the activity. */
    private static final Object sAskLock = new Object();
    private static boolean sAsking;
    private boolean mLeftForPage;

    private boolean haveFileAccess() {
        if (Build.VERSION.SDK_INT >= 30 /* Android 11 (R) */) {
            return Environment.isExternalStorageManager();
        }
        return checkSelfPermission(Manifest.permission.WRITE_EXTERNAL_STORAGE)
            == PackageManager.PERMISSION_GRANTED;
    }

    private static void askDone() {
        synchronized (sAskLock) {
            sAsking = false;
            sAskLock.notifyAll();
        }
    }

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        SharedPreferences prefs = getSharedPreferences("eidos", MODE_PRIVATE);
        // Kanto picks individual documents. It can install entirely in private storage.
        boolean ask = !BuildConfig.KANTO && !haveFileAccess() && !prefs.getBoolean("asked_file_access", false);

        if (ask) {
            synchronized (sAskLock) {
                sAsking = true;
            }
        }
        super.onCreate(savedInstanceState);
        if (ask) {
            prefs.edit().putBoolean("asked_file_access", true).apply();
            try {
                if (Build.VERSION.SDK_INT >= 30) {
                    startActivity(new Intent(Settings.ACTION_MANAGE_APP_ALL_FILES_ACCESS_PERMISSION,
                                             Uri.parse("package:" + getPackageName())));
                } else {
                    requestPermissions(new String[]{Manifest.permission.WRITE_EXTERNAL_STORAGE},
                                       REQUEST_STORAGE);
                }
            } catch (Exception e) {
                askDone();      /* (no such page on this system: the profiles stay in the app's folder) */
            }
        }
    }

    @Override
    protected void onPause() {
        if (displays != null) displays.stop();
        synchronized (sAskLock) {
            if (sAsking) {
                mLeftForPage = true;
            }
        }
        super.onPause();
    }

    @Override
    protected void onResume() {
        boolean back;

        synchronized (sAskLock) {
            back = sAsking && mLeftForPage && Build.VERSION.SDK_INT >= 30;
        }
        if (back) {
            askDone();          /* back from the access page, with whatever the player chose */
        }
        super.onResume();
        if (!mBrokenLibraries) {
            if (displays == null) displays = new SecondDisplay(this);
            displays.start();
        }
    }

    @Override
    public void onRequestPermissionsResult(int requestCode, String[] permissions, int[] grantResults) {
        if (requestCode == NintendoInput.PERMISSION) {
            if (controllers != null && controllers.allowed()) controllers.scan();
            return;
        }
        if (requestCode == REQUEST_STORAGE) {
            askDone();
            return;
        }
        super.onRequestPermissionsResult(requestCode, permissions, grantResults);
    }

    /* Called on the game's thread just before the game starts. */
    @Override
    protected String[] getArguments() {
        synchronized (sAskLock) {
            while (sAsking) {
                try {
                    sAskLock.wait();
                } catch (InterruptedException e) {
                    break;
                }
            }
        }
        if (haveFileAccess()) {
            java.io.File dir = new java.io.File(
                Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOCUMENTS), "eidos");

            if (dir.isDirectory() || dir.mkdirs()) {
                SDLActivity.nativeSetenv("EIDOS_PUBLIC_DIR", dir.getAbsolutePath());
            }
        }
        return super.getArguments();
    }

    @Override
    protected SDLSurface createSDLSurface(Context context) {
        return new EidosSurface(context);
    }
}
