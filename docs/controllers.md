# Nintendo controllers

Pair first-generation Switch controllers in the system Bluetooth settings.
For USB, use a data cable or a grip that carries data. Original GameCube
pads need a Wii U / Switch USB adapter in console mode. They have no
Bluetooth radio.

For **Switch 2 Bluetooth**, press **F8** (Fn+F8 on some keyboards) on
desktop or tap with **three fingers** on mobile. Allow Bluetooth access,
then hold SYNC until the LEDs cycle. The scan lasts 45 seconds. Repeat to
reconnect. Use both Joy-Con 2 upright, a Pro 2, or a wireless GameCube
controller for Switch 2. Quit other bridges before scanning.

| Host | Switch 2 Bluetooth | Switch 2 USB and GameCube adapter |
| --- | --- | --- |
| macOS | CoreBluetooth | Switch 2 uses IOKit and IOHID directly. For the original GameCube USB adapter, install `brew install libusb` before building. |
| Windows x64 | WinRT | WinUSB access to the controller interfaces is required. Eidos does not change system drivers. |
| Linux | BlueZ over D-Bus | SDL with libusb. The user needs USB device access. |
| Android | Bluetooth LE. Android 8–11 requires location permission to scan. | USB Host, with the system permission prompt. |
| iOS | CoreBluetooth | Only controllers exposed by iOS. No direct USB driver. |
| Nintendo Switch | System controllers only | libnx supports the original GameCube adapter. |
| PS4 and Vita | System controllers only | System controllers only. |

The custom drivers handle input only. On macOS, Switch 2 Pro USB input and
reconnection have been tested with a physical controller. Other models
and transports still need hardware tests. Windows and
Linux builds need Cargo and Rust 1.91+ with the target matching the host.
Linux builds also need `libdbus-1-dev` and `libusb-1.0-0-dev`. The desktop
host CMake targets `test_switch2_input` and `test_nintendo_bridge` exercise
simulated reports and adapter hot-plug without a radio or physical controller.

Protocol references are [WaveBird](https://github.com/murphyjt/wavebird)
and [SDL](https://github.com/libsdl-org/SDL/blob/release-3.4.18/src/joystick/hidapi/SDL_hidapi_switch2.c).
The desktop transports use [btleplug](https://github.com/deviceplug/btleplug)
and [nusb](https://github.com/kevinmehall/nusb).
