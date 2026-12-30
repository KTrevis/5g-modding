package org.projectholon.eidos;

import android.Manifest;
import android.app.Activity;
import android.bluetooth.*;
import android.bluetooth.le.*;
import android.content.pm.PackageManager;
import android.os.Build;
import android.os.Handler;
import android.os.Looper;
import android.util.Log;
import java.util.HashMap;
import java.util.UUID;
import java.util.concurrent.atomic.AtomicLong;

/** Android BLE GATT client. All device state is confined to the UI thread. */
final class NintendoInput extends ScanCallback {
    static final int PERMISSION = 0x4e53;
    private static final String[] PERMISSIONS = Build.VERSION.SDK_INT >= 31
        ? new String[]{Manifest.permission.BLUETOOTH_SCAN, Manifest.permission.BLUETOOTH_CONNECT}
        : new String[]{Manifest.permission.ACCESS_FINE_LOCATION};
    private static final UUID SERVICE = UUID.fromString("ab7de9be-89fe-49ad-828f-118f09df7fd0");
    private static final UUID INPUT = UUID.fromString("ab7de9be-89fe-49ad-828f-118f09df7fd2");
    private static final UUID OUTPUT = UUID.fromString("649d4ac9-8eb7-4e6c-af44-1ea54fe5f005");
    private static final UUID CCCD = UUID.fromString("00002902-0000-1000-8000-00805f9b34fb");
    private static final byte[][] COMMANDS = {
        {7,-111,1,1,0,0,0,0}, {3,-111,1,10,0,4,0,0,5,0,0,0},
        {12,-111,1,2,0,4,0,0,3,0,0,0}, {12,-111,1,4,0,4,0,0,3,0,0,0}
    };
    static final AtomicLong ids = new AtomicLong(4);
    static native void report(long id, int product, byte[] input);
    static boolean supported(int pid) {
        return pid == 0x2066 || pid == 0x2067 || pid == 0x2069 || pid == 0x2073;
    }

    private final Activity activity;
    private final NintendoUsb usb;
    private final Handler ui = new Handler(Looper.getMainLooper());
    private final HashMap<BluetoothDevice, Pad> pads = new HashMap<>();
    private BluetoothLeScanner scanner;
    private final Runnable finish = this::stopScan;

    NintendoInput(Activity activity) {
        this.activity = activity;
        usb = new NintendoUsb(activity);
    }

    boolean allowed() {
        for (String p : PERMISSIONS)
            if (activity.checkSelfPermission(p) != PackageManager.PERMISSION_GRANTED) return false;
        return true;
    }

    void scan() {
        if (!allowed()) {
            activity.requestPermissions(PERMISSIONS, PERMISSION);
            return;
        }
        stopScan();
        BluetoothManager manager = activity.getSystemService(BluetoothManager.class);
        BluetoothAdapter adapter = manager == null ? null : manager.getAdapter();
        if (adapter == null) return;
        try {
            scanner = adapter.getBluetoothLeScanner();
            if (scanner == null) return;
            scanner.startScan(this);
            ui.postDelayed(finish, 45000);
        } catch (SecurityException e) { Log.w("Eidos", "Bluetooth scan denied", e); }
    }

    private void stopScan() {
        ui.removeCallbacks(finish);
        try {
            if (scanner != null) scanner.stopScan(this);
        } catch (SecurityException | IllegalStateException ignored) {}
        scanner = null;
    }

    void close() {
        stopScan();
        for (Pad pad : pads.values().toArray(new Pad[0])) pad.close();
        usb.close();
    }

    @Override public void onScanResult(int type, ScanResult result) {
        BluetoothDevice device = result.getDevice();
        ScanRecord record = result.getScanRecord();
        if (scanner == null || record == null || pads.containsKey(device) || pads.size() >= 4) return;
        byte[] d = record.getManufacturerSpecificData(0x0553);
        if (d == null || d.length < 7 || d[3] != 126 || d[4] != 5) return;
        int pid = (d[5] & 255) | ((d[6] & 255) << 8);
        if (!supported(pid)) return;
        Pad pad = new Pad(pid);
        try {
            pad.gatt = device.connectGatt(activity, false, pad, BluetoothDevice.TRANSPORT_LE,
                                          BluetoothDevice.PHY_LE_1M_MASK, ui);
            if (pad.gatt == null) return;
            pads.put(device, pad);
            ui.postDelayed(() -> { if (!pad.received) pad.close(); }, 15000);
        } catch (SecurityException e) { Log.w("Eidos", "Bluetooth connection denied", e); }
    }

    private final class Pad extends BluetoothGattCallback {
        final long id = ids.getAndAdd(4);
        final int pid;
        BluetoothGatt gatt;
        BluetoothGattCharacteristic input, output;
        int next;
        boolean received;

        Pad(int pid) { this.pid = pid; }
        void close() {
            if (gatt == null) return;
            pads.remove(gatt.getDevice());
            try { gatt.close(); } catch (SecurityException ignored) {}
            gatt = null;
            report(id, pid, null);
        }

        @Override public void onConnectionStateChange(BluetoothGatt g, int status, int state) {
            if (g != gatt) return;
            if (status != 0 || state == BluetoothProfile.STATE_DISCONNECTED) close();
            else if (state == BluetoothProfile.STATE_CONNECTED && !g.requestMtu(256)) close();
        }
        @Override public void onMtuChanged(BluetoothGatt g, int mtu, int status) {
            if (g == gatt && (status != 0 || mtu < 65 || !g.discoverServices())) close();
        }
        @Override public void onServicesDiscovered(BluetoothGatt g, int status) {
            if (g != gatt) return;
            BluetoothGattService svc = g.getService(SERVICE);
            if (status != 0 || svc == null) { close(); return; }
            input = svc.getCharacteristic(INPUT);
            output = svc.getCharacteristic(OUTPUT);
            if (input == null || output == null) { close(); return; }
            if ((output.getProperties() & BluetoothGattCharacteristic.PROPERTY_WRITE_NO_RESPONSE) != 0)
                output.setWriteType(BluetoothGattCharacteristic.WRITE_TYPE_NO_RESPONSE);
            configure();
        }
        void configure() {
            if (gatt == null) return;
            if (next < COMMANDS.length) {
                output.setValue(COMMANDS[next++]);
                if (!gatt.writeCharacteristic(output)) close();
                return;
            }
            BluetoothGattDescriptor d = input.getDescriptor(CCCD);
            if (d == null || !gatt.setCharacteristicNotification(input, true)) { close(); return; }
            d.setValue(BluetoothGattDescriptor.ENABLE_NOTIFICATION_VALUE);
            if (!gatt.writeDescriptor(d)) close();
        }
        @Override public void onCharacteristicWrite(BluetoothGatt g, BluetoothGattCharacteristic c, int status) {
            if (g != gatt) return;
            if (status != 0) close();
            else ui.postDelayed(this::configure, 50);
        }
        @Override public void onCharacteristicChanged(BluetoothGatt g, BluetoothGattCharacteristic c) {
            if (g == gatt && INPUT.equals(c.getUuid())) {
                byte[] bytes = c.getValue();
                if (bytes != null && bytes.length >= 62) {
                    received = true;
                    report(id, pid, bytes);
                }
            }
        }
    }
}
