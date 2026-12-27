//! Windows WinUSB transport for the Nintendo adapter and Switch 2.
//! Command format from SDL_hidapi_switch2.c (SDL 3.4.18, zlib).
use super::{supported, Pad};
use nusb::{
    descriptors::TransferType,
    transfer::{Bulk, In, Interrupt, Out},
    DeviceInfo, MaybeFuture,
};
use std::{
    sync::{
        atomic::{AtomicBool, Ordering},
        Mutex,
    },
    thread,
    time::Duration,
};

static RUN: AtomicBool = AtomicBool::new(false);
static MONITOR: Mutex<Option<thread::JoinHandle<()>>> = Mutex::new(None);
const WAIT: Duration = Duration::from_millis(250);
const COMMANDS: &[&[u8]] = &[
    &[7, 145, 0, 1, 0, 0, 0, 0],
    &[12, 145, 0, 2, 0, 4, 0, 0, 3, 0, 0, 0],
    &[17, 145, 0, 1, 0, 0, 0, 0],
    &[12, 145, 0, 4, 0, 4, 0, 0, 3, 0, 0, 0],
    &[1, 145, 0, 12, 0, 0, 0, 0],
    &[8, 145, 0, 2, 0, 4, 0, 0, 1, 0, 0, 0],
    &[3, 145, 0, 10, 0, 4, 0, 0, 5, 0, 0, 0],
    &[
        3, 145, 0, 13, 0, 8, 0, 0, 1, 0, 255, 255, 255, 255, 255, 255,
    ],
];

fn read(info: DeviceInfo, pad: Pad) -> Option<()> {
    let dev = info.open().wait().ok()?;
    let config = dev.active_configuration().ok()?;
    let endpoint = |kind, input| {
        config.interface_alt_settings().find_map(|iface| {
            iface
                .endpoints()
                .find(|e| e.transfer_type() == kind && (e.address() & 128 != 0) == input)
                .map(|e| (iface.interface_number(), e.address()))
        })
    };
    let (number, addr) = endpoint(TransferType::Interrupt, true)?;
    let hid = dev.claim_interface(number).wait().ok()?;
    let mut input = hid.endpoint::<Interrupt, In>(addr).ok()?;
    if pad.1 == 0x0337 {
        let mut out = hid
            .endpoint::<Interrupt, Out>(endpoint(TransferType::Interrupt, false)?.1)
            .ok()?;
        out.submit(vec![0x13].into());
        out.wait_next_complete(WAIT)?.status.ok()?;
    } else {
        let (index, addr) = endpoint(TransferType::Bulk, false)?;
        let ctrl = if number == index {
            hid.clone()
        } else {
            dev.claim_interface(index).wait().ok()?
        };
        let mut out = ctrl.endpoint::<Bulk, Out>(addr).ok()?;
        let mut replies = ctrl
            .endpoint::<Bulk, In>(endpoint(TransferType::Bulk, true)?.1)
            .ok()?;
        for command in COMMANDS {
            if !RUN.load(Ordering::Acquire) {
                return None;
            }
            out.submit(command.to_vec().into());
            out.wait_next_complete(WAIT)?.status.ok()?;
            if replies.pending() == 0 {
                replies.submit(replies.allocate(replies.max_packet_size()));
            }
            if let Some(reply) = replies.wait_next_complete(WAIT) {
                reply.status.ok()?;
            }
        }
    }
    while RUN.load(Ordering::Acquire) {
        if input.pending() == 0 {
            input.submit(input.allocate(input.max_packet_size()));
        }
        if let Some(packet) = input.wait_next_complete(WAIT) {
            packet.status.ok()?;
            let bytes = &packet.buffer[..];
            if pad.1 == 0x0337 {
                pad.send(bytes);
            } else if bytes.first() == Some(&5) && bytes.len() >= 63 {
                pad.send(&bytes[1..]);
            }
        }
    }
    Some(())
}

#[no_mangle]
pub extern "C" fn nintendo_usb_start() {
    if RUN.swap(true, Ordering::AcqRel) {
        return;
    }
    *MONITOR.lock().unwrap() = Some(thread::spawn(|| {
        let mut readers = std::collections::HashMap::<_, thread::JoinHandle<_>>::new();
        let mut serial = 1u64 << 32;
        while RUN.load(Ordering::Acquire) {
            readers.retain(|_, reader| !reader.is_finished());
            if let Ok(devices) = nusb::list_devices().wait() {
                for dev in devices.filter(|d| {
                    d.vendor_id() == 0x057e
                        && (supported(d.product_id()) || d.product_id() == 0x0337)
                }) {
                    readers.entry(dev.id()).or_insert_with(|| {
                        serial += 4;
                        let pad = Pad(serial, dev.product_id());
                        thread::spawn(move || read(dev, pad))
                    });
                }
            }
            thread::park_timeout(Duration::from_secs(2));
        }
        for reader in readers.into_values() {
            let _ = reader.join();
        }
    }));
}

pub fn stop() {
    RUN.store(false, Ordering::Release);
    if let Some(t) = MONITOR.lock().unwrap().take() {
        t.thread().unpark();
        let _ = t.join();
    }
}
