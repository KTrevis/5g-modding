//! BlueZ / WinRT transport. Only the SDL thread opens or updates joysticks.
use btleplug::{
    api::{
        Central, CentralEvent, CharPropFlags, Manager as _, Peripheral as _, ScanFilter, WriteType,
    },
    platform::{Manager, Peripheral},
};
use futures::StreamExt;
use std::{sync::Mutex, time::Duration};
use tokio::{
    sync::mpsc,
    task::JoinSet,
    time::{sleep, timeout},
};
use uuid::{uuid, Uuid};

#[cfg(windows)]
mod usb;

const INPUT: Uuid = uuid!("ab7de9be-89fe-49ad-828f-118f09df7fd2");
const COMMAND: Uuid = uuid!("649d4ac9-8eb7-4e6c-af44-1ea54fe5f005");
const SETUP: &[&[u8]] = &[
    &[7, 0x91, 1, 1, 0, 0, 0, 0],
    &[3, 0x91, 1, 10, 0, 4, 0, 0, 5, 0, 0, 0],
    &[12, 0x91, 1, 2, 0, 4, 0, 0, 3, 0, 0, 0],
    &[12, 0x91, 1, 4, 0, 4, 0, 0, 3, 0, 0, 0],
];

fn supported(pid: u16) -> bool {
    matches!(pid, 0x2066 | 0x2067 | 0x2069 | 0x2073)
}

// BlueZ and WinRT strip the two-byte manufacturer code.
fn product(data: &[u8]) -> Option<u16> {
    if data.get(3..5)? != [0x7e, 5] {
        return None;
    }
    let pid = u16::from_le_bytes([*data.get(5)?, *data.get(6)?]);
    supported(pid).then_some(pid)
}

extern "C" {
    fn nintendo_report(id: u64, pid: u16, bytes: *const u8, len: usize);
}

struct Pad(u64, u16);
impl Pad {
    fn send(&self, bytes: &[u8]) {
        // The receiver copies the report before returning.
        unsafe { nintendo_report(self.0, self.1, bytes.as_ptr(), bytes.len()) }
    }
}
impl Drop for Pad {
    fn drop(&mut self) {
        self.send(&[]);
    }
}

async fn read_ble(device: &Peripheral, pad: Pad) -> btleplug::Result<()> {
    device.connect().await?;
    device.discover_services().await?;
    let chars = device.characteristics();
    let find = |uuid| chars.iter().find(|c| c.uuid == uuid);
    let (Some(input), Some(command)) = (find(INPUT), find(COMMAND)) else {
        return Ok(());
    };
    let mode = if command
        .properties
        .contains(CharPropFlags::WRITE_WITHOUT_RESPONSE)
    {
        WriteType::WithoutResponse
    } else {
        WriteType::WithResponse
    };
    let mut reports = device.notifications().await?;
    for bytes in SETUP {
        device.write(command, bytes, mode).await?;
        sleep(Duration::from_millis(50)).await;
    }
    device.subscribe(input).await?;
    while let Ok(Some(report)) = timeout(Duration::from_secs(5), reports.next()).await {
        if report.uuid == INPUT && report.value.len() >= 62 {
            pad.send(&report.value);
        }
    }
    Ok(())
}

async fn discover(mut requests: mpsc::Receiver<()>) -> btleplug::Result<()> {
    let manager = Manager::new().await?;
    let Some(adapter) = manager.adapters().await?.into_iter().next() else {
        return Ok(());
    };
    let mut events = adapter.events().await?;
    let mut readers = JoinSet::new();
    let mut active = std::collections::HashSet::new();
    let mut serial = 0;
    let mut scanning = false;
    let mut end = tokio::time::Instant::now();
    loop {
        tokio::select! {
            request = requests.recv() => {
                if request.is_none() { break; }
                if !scanning { adapter.start_scan(ScanFilter::default()).await?; }
                scanning = true;
                end = tokio::time::Instant::now() + Duration::from_secs(45);
            }
            _ = tokio::time::sleep_until(end), if scanning => {
                adapter.stop_scan().await?;
                scanning = false;
            }
            Some(result) = readers.join_next(), if !readers.is_empty() => {
                if let Ok(id) = result { active.remove(&id); }
            }
            event = events.next() => {
                let Some(event) = event else { break };
                if !scanning || active.len() >= 4 { continue; }
                let id = match event {
                    CentralEvent::DeviceDiscovered(id) | CentralEvent::DeviceUpdated(id)
                    | CentralEvent::ManufacturerDataAdvertisement {id, ..} => id,
                    _ => continue,
                };
                if active.contains(&id) { continue; }
                let Ok(device) = adapter.peripheral(&id).await else { continue };
                let Ok(Some(props)) = device.properties().await else { continue };
                let Some(pid) = props.manufacturer_data.get(&0x0553).and_then(|d| product(d)) else {continue};
                if device.is_connected().await.unwrap_or(true) { continue; }
                active.insert(id.clone());
                serial += 1;
                readers.spawn(async move {
                    if let Err(e) = read_ble(&device, Pad(serial, pid)).await {
                        eprintln!("Switch 2 Bluetooth: {e}");
                    }
                    let _ = device.disconnect().await;
                    id
                });
            }
        }
    }
    if scanning {
        let _ = adapter.stop_scan().await;
    }
    Ok(())
}

type Worker = (mpsc::Sender<()>, std::thread::JoinHandle<()>);
static WORKER: Mutex<Option<Worker>> = Mutex::new(None);

#[no_mangle]
pub extern "C" fn nintendo_scan() {
    let mut worker = WORKER.lock().unwrap();
    if worker.as_ref().is_some_and(|(tx, _)| tx.is_closed()) {
        *worker = None;
    }
    let (tx, _) = worker.get_or_insert_with(|| {
        let (tx, rx) = mpsc::channel(1);
        let thread = std::thread::spawn(move || {
            let Ok(rt) = tokio::runtime::Builder::new_current_thread()
                .enable_all()
                .build()
            else {
                return;
            };
            if let Err(e) = rt.block_on(discover(rx)) {
                eprintln!("Switch 2 Bluetooth: {e}");
            }
        });
        (tx, thread)
    });
    let _ = tx.try_send(());
}

#[no_mangle]
pub extern "C" fn nintendo_stop() {
    if let Some((tx, thread)) = WORKER.lock().unwrap().take() {
        drop(tx);
        let _ = thread.join();
    }
    #[cfg(windows)]
    usb::stop();
}

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn manufacturer_data() {
        assert_eq!(product(&[0, 0, 0, 126, 5, 0x69, 0x20]), Some(0x2069));
        assert_eq!(product(&[0, 0, 0, 126, 5, 0x69]), None);
        assert_eq!(product(&[0, 0, 0, 126, 5, 0, 0]), None);
        assert_eq!(product(&[0, 0, 0, 0, 5, 0x69, 0x20]), None);
    }
}
