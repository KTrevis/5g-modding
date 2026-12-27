package org.projectholon.eidos;

import android.app.Activity;
import android.app.PendingIntent;
import android.content.Intent;
import android.hardware.usb.*;
import android.os.Handler;
import android.os.Looper;
import java.nio.ByteBuffer;
import java.util.concurrent.TimeoutException;
import java.util.HashMap;
import java.util.HashSet;
import java.util.Map;

/** Android USB Host. Ask once per attachment, only for the supported Nintendo IDs.
 * USB command format from SDL_hidapi_switch2.c (SDL 3.4.18). */
final class NintendoUsb implements Runnable {
    private static final byte[][] COMMANDS = {
        {7,-111,0,1,0,0,0,0}, {12,-111,0,2,0,4,0,0,3,0,0,0},
        {17,-111,0,1,0,0,0,0}, {12,-111,0,4,0,4,0,0,3,0,0,0},
        {1,-111,0,12,0,0,0,0}, {8,-111,0,2,0,4,0,0,1,0,0,0},
        {3,-111,0,10,0,4,0,0,5,0,0,0},
        {3,-111,0,13,0,8,0,0,1,0,-1,-1,-1,-1,-1,-1}
    };
    private final Handler ui = new Handler(Looper.getMainLooper());
    private final UsbManager manager;
    private final PendingIntent permission;
    private final HashSet<String> requested = new HashSet<>();
    private final Map<String, Reader> readers = new HashMap<>();

    NintendoUsb(Activity activity) {
        manager = activity.getSystemService(UsbManager.class);
        permission = PendingIntent.getBroadcast(activity, 0,
            new Intent("org.projectholon.eidos.USB").setPackage(activity.getPackageName()),
            PendingIntent.FLAG_IMMUTABLE);
        if (manager != null) ui.post(this);
    }

    @Override public void run() {
        Map<String, UsbDevice> devices = manager.getDeviceList();
        requested.retainAll(devices.keySet());
        readers.entrySet().removeIf(entry -> {
            if (devices.containsKey(entry.getKey()) && entry.getValue().isAlive()) return false;
            entry.getValue().interrupt();
            return true;
        });
        for (UsbDevice device : devices.values()) {
            int pid = device.getProductId();
            if (device.getVendorId() != 0x057e || (pid != 0x0337 && !NintendoInput.supported(pid))) continue;
            String name = device.getDeviceName();
            if (readers.containsKey(name)) continue;
            if (!manager.hasPermission(device)) {
                if (requested.add(name)) manager.requestPermission(device, permission);
                continue;
            }
            Reader reader = new Reader(device);
            readers.put(name, reader);
            reader.start();
        }
        ui.postDelayed(this, 2000);
    }

    void close() {
        ui.removeCallbacks(this);
        for (Reader reader : readers.values()) reader.interrupt();
        readers.clear();
    }

    private final class Reader extends Thread {
        final long id = NintendoInput.ids.getAndAdd(4);
        final UsbDevice device;
        final int pid;
        UsbEndpoint input, output, command, reply;
        UsbInterface controls, buttons;

        Reader(UsbDevice device) {
            super("Nintendo USB");
            this.device = device;
            pid = device.getProductId();
        }

        @Override public void run() {
            for (int i = 0; i < device.getInterfaceCount(); i++) {
                UsbInterface iface = device.getInterface(i);
                for (int j = 0; j < iface.getEndpointCount(); j++) {
                    UsbEndpoint ep = iface.getEndpoint(j);
                    boolean in = ep.getDirection() == UsbConstants.USB_DIR_IN;
                    if (ep.getType() == UsbConstants.USB_ENDPOINT_XFER_INT) {
                        if (in && input == null) { input = ep; buttons = iface; }
                        if (!in) output = ep;
                    } else if (ep.getType() == UsbConstants.USB_ENDPOINT_XFER_BULK) {
                        if (in) reply = ep;
                        else { command = ep; controls = iface; }
                    }
                }
            }
            if (input == null || (pid == 0x0337 ? output == null : command == null || reply == null)) return;
            UsbDeviceConnection c = null;
            try {
                c = manager.openDevice(device);
                if (c == null || !c.claimInterface(buttons, true)) return;
                byte[] packet = new byte[Math.max(64, input.getMaxPacketSize())];
                if (pid == 0x0337) {
                    UsbRequest start = new UsbRequest();
                    try {
                        if (!start.initialize(c, output) || !start.queue(ByteBuffer.wrap(new byte[]{0x13}))) return;
                        if (c.requestWait(500) != start) return;
                    } finally {
                        start.close();
                    }
                } else {
                    if (controls != buttons && !c.claimInterface(controls, true)) return;
                    for (byte[] bytes : COMMANDS) {
                        if (isInterrupted() || c.bulkTransfer(command, bytes, bytes.length, 500) != bytes.length) return;
                        c.bulkTransfer(reply, packet, packet.length, 150);
                    }
                }
                UsbRequest request = new UsbRequest();
                try {
                    if (!request.initialize(c, input)) return;
                    ByteBuffer buffer = ByteBuffer.allocateDirect(packet.length);
                    while (!isInterrupted()) {
                        buffer.clear();
                        if (!request.queue(buffer) || c.requestWait(1000) != request) break;
                        int n = buffer.position();
                        buffer.flip();
                        if (pid == 0x0337 && n >= 37) {
                            buffer.get(packet, 0, 37);
                            NintendoInput.report(id, pid, packet);
                        } else if (n >= 63 && buffer.get() == 5) {
                            buffer.get(packet, 0, 62);
                            NintendoInput.report(id, pid, packet);
                        }
                    }
                } finally {
                    request.cancel();
                    request.close();
                }
            } catch (TimeoutException ignored) {
                // A stalled connection is eligible for the next enumeration.
            } catch (SecurityException ignored) {
                // The device was unplugged while opening it.
            } finally {
                if (c != null) c.close();
                NintendoInput.report(id, pid, null);
            }
        }
    }
}
