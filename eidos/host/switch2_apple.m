/* CoreBluetooth callbacks run on the SDL main thread. Each Joy-Con gets
 * its own SDL slot. Eidos already combines input from all open slots. */
#import <CoreBluetooth/CoreBluetooth.h>
#include "switch2_input.h"

@interface EidosPeripheral : NSObject
@property CBPeripheral *device;
@property Uint16 product;
@property SDL_Joystick *stick;
@property CBCharacteristic *input;
@property CBCharacteristic *output;
@property unsigned command;
@property BOOL waitingForWrite;
@end
@implementation EidosPeripheral
@end

@interface EidosScanner : NSObject <CBCentralManagerDelegate, CBPeripheralDelegate>
@property CBCentralManager *central;
@property NSMutableDictionary<NSUUID *, EidosPeripheral *> *pads;
@property NSTimer *timer;
@end

@implementation EidosScanner
- (void)remove:(CBPeripheral *)device
{
    EidosPeripheral *pad = self.pads[device.identifier];
    device.delegate = nil;
    switch2_close(pad.stick);
    [self.pads removeObjectForKey:device.identifier];
    if (device.state != CBPeripheralStateDisconnected)
        [self.central cancelPeripheralConnection:device];
}

- (void)stopScan:(NSTimer *)timer
{
    [self.central stopScan];
    [self.timer invalidate];
    self.timer = nil;
    for (EidosPeripheral *pad in self.pads.allValues)
        if (!pad.stick) [self remove:pad.device];
}

- (void)scan
{
    if (self.central.state != CBManagerStatePoweredOn) return;
    [self.timer invalidate];
    self.timer = [NSTimer scheduledTimerWithTimeInterval:45 target:self
                     selector:@selector(stopScan:) userInfo:nil repeats:NO];
    [self.central scanForPeripheralsWithServices:nil options:nil];
    SDL_Log("Switch 2: press SYNC to connect (45 seconds)");
}

- (void)centralManagerDidUpdateState:(CBCentralManager *)central
{
    if (central.state == CBManagerStatePoweredOn) {
        [self scan];
    } else {
        [self stopScan:nil];
        for (EidosPeripheral *pad in self.pads.allValues) [self remove:pad.device];
        SDL_Log("Switch 2: Bluetooth unavailable (state %ld)", (long)central.state);
    }
}

- (void)centralManager:(CBCentralManager *)central didDiscoverPeripheral:(CBPeripheral *)device
     advertisementData:(NSDictionary *)advert RSSI:(NSNumber *)rssi
{
    NSData *mfg = advert[CBAdvertisementDataManufacturerDataKey];
    Uint16 product = switch2_product(mfg.bytes, mfg.length);
    if (!product || !self.timer || self.pads[device.identifier] || self.pads.count >= 4) return;
    EidosPeripheral *pad = [EidosPeripheral new];
    pad.product = product;
    pad.device = device;
    self.pads[device.identifier] = pad;
    device.delegate = self;
    [central connectPeripheral:device options:nil];
}

- (void)centralManager:(CBCentralManager *)central didConnectPeripheral:(CBPeripheral *)device
{
    [device discoverServices:@[[CBUUID UUIDWithString:@"AB7DE9BE-89FE-49AD-828F-118F09DF7FD0"]]];
}

- (void)centralManager:(CBCentralManager *)central didFailToConnectPeripheral:(CBPeripheral *)device
                 error:(NSError *)error
{
    [self remove:device];
}

- (void)centralManager:(CBCentralManager *)central didDisconnectPeripheral:(CBPeripheral *)device
                 error:(NSError *)error
{
    [self remove:device];
}

- (void)peripheral:(CBPeripheral *)device didDiscoverServices:(NSError *)error
{
    if (error || !device.services.count) { [self remove:device]; return; }
    [device discoverCharacteristics:nil forService:device.services.firstObject];
}

- (void)peripheral:(CBPeripheral *)device didDiscoverCharacteristicsForService:(CBService *)service
             error:(NSError *)error
{
    CBCharacteristic *input = nil, *output = nil;
    for (CBCharacteristic *ch in service.characteristics) {
        if ([ch.UUID isEqual:[CBUUID UUIDWithString:@"AB7DE9BE-89FE-49AD-828F-118F09DF7FD2"]]) input = ch;
        if ([ch.UUID isEqual:[CBUUID UUIDWithString:@"649D4AC9-8EB7-4E6C-AF44-1EA54FE5F005"]]) output = ch;
    }
    if (error || !input || !output) { [self remove:device]; return; }
    EidosPeripheral *pad = self.pads[device.identifier];
    pad.input = input;
    pad.output = output;
    [self configure:pad];
}

- (void)configure:(EidosPeripheral *)pad
{
    /* Handshake, select report 05, select and enable buttons and sticks.
     * Pace the writes. CoreBluetooth can drop a burst without a response. */
    static const Uint8 commands[][12] = {
        {7,0x91,1,1}, {3,0x91,1,10,0,4,0,0,5},
        {12,0x91,1,2,0,4,0,0,3}, {12,0x91,1,4,0,4,0,0,3}
    };
    if (!pad || self.pads[pad.device.identifier] != pad) return;
    if (pad.command == SDL_arraysize(commands)) {
        [pad.device setNotifyValue:YES forCharacteristic:pad.input];
        return;
    }
    BOOL noAck = (pad.output.properties & CBCharacteristicPropertyWriteWithoutResponse) != 0;
    pad.waitingForWrite = noAck && !pad.device.canSendWriteWithoutResponse;
    if (pad.waitingForWrite) return;
    unsigned i = pad.command++;
    NSData *bytes = [NSData dataWithBytes:commands[i] length:i ? 12 : 8];
    [pad.device writeValue:bytes forCharacteristic:pad.output
                      type:noAck ? CBCharacteristicWriteWithoutResponse : CBCharacteristicWriteWithResponse];
    if (noAck) {
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 50 * NSEC_PER_MSEC),
                       dispatch_get_main_queue(), ^{ [self configure:pad]; });
    }
}

- (void)peripheralIsReadyToSendWriteWithoutResponse:(CBPeripheral *)device
{
    EidosPeripheral *pad = self.pads[device.identifier];
    if (pad.waitingForWrite) [self configure:pad];
}

- (void)peripheral:(CBPeripheral *)device didWriteValueForCharacteristic:(CBCharacteristic *)ch
             error:(NSError *)error
{
    if (error) [self remove:device];
    else [self configure:self.pads[device.identifier]];
}

- (void)peripheral:(CBPeripheral *)device didUpdateNotificationStateForCharacteristic:(CBCharacteristic *)ch
             error:(NSError *)error
{
    if (error || !ch.isNotifying) [self remove:device];
}

- (void)peripheral:(CBPeripheral *)device didUpdateValueForCharacteristic:(CBCharacteristic *)ch
             error:(NSError *)error
{
    EidosPeripheral *pad = self.pads[device.identifier];
    if (!pad || error || ch.value.length < 62) return;
    if (!pad.stick) {
        pad.stick = switch2_open(pad.product);
        if (!pad.stick) { [self remove:device]; return; }
        SDL_Log("Switch 2: connected %s", SDL_GetJoystickName(pad.stick));
    }
    switch2_report(pad.stick, pad.product, ch.value.bytes, ch.value.length);
}
@end

static EidosScanner *scanner;

void switch2_scan(void)
{
    if (!SDL_WasInit(SDL_INIT_GAMEPAD) || SDL_getenv("EIDOS_WINDOW_HIDDEN")) return;
    if (scanner) { [scanner scan]; return; }
    scanner = [EidosScanner new];
    scanner.pads = [NSMutableDictionary dictionary];
    scanner.central = [[CBCentralManager alloc] initWithDelegate:scanner queue:nil];
}

void switch2_stop(void)
{
    scanner.central.delegate = nil;
    [scanner stopScan:nil];
    for (EidosPeripheral *pad in scanner.pads.allValues) [scanner remove:pad.device];
    scanner = nil;
}
