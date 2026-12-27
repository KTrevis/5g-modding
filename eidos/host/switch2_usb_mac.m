/* macOS owns the HID interface. Open the vendor interface only for the
 * setup commands, then receive report 05 through IOHID without seizing it. */
#import <Foundation/Foundation.h>
#include <IOKit/IOCFPlugIn.h>
#include <IOKit/hid/IOHIDManager.h>
#include <IOKit/usb/IOUSBLib.h>
#include "switch2_input.h"

typedef IOUSBInterfaceInterface300 **USBInterface;
typedef struct {
    IOHIDDeviceRef device;
    Uint16 product;
    SDL_Joystick *stick;
} WiredPad;

static IOHIDManagerRef manager;
static WiredPad pads[8];

static bool configure(USBInterface usb, unsigned player)
{
    UInt8 count = 0, in = 0, out = 0;
    (*usb)->GetNumEndpoints(usb, &count);
    for (int i = 1; i <= count; ++i) {
        UInt8 dir, number, type, interval;
        UInt16 size;
        if ((*usb)->GetPipeProperties(usb, i, &dir, &number, &type, &size, &interval) ||
            type != kUSBBulk) continue;
        if (dir == kUSBIn) in = i;
        else out = i;
    }
    if (!in || !out) return false;

    /* Nintendo's USB setup sequence (SDL_hidapi_switch2.c). Enable only
     * buttons and analog controls, choose report 05 and start streaming. */
    Uint8 commands[][16] = {
        {7,0x91,0,1}, {12,0x91,0,2,0,4,0,0,3}, {17,0x91,0,1},
        {12,0x91,0,4,0,4,0,0,3}, {1,0x91,0,12},
        {8,0x91,0,2,0,4,0,0,1}, {3,0x91,0,10,0,4,0,0,5},
        {3,0x91,0,13,0,8,0,0,1,0,255,255,255,255,255,255},
        {9,0x91,0,7,0,8,0,0,(Uint8)((1u << (1 + player % 4)) - 1)}
    };
    for (unsigned i = 0; i < SDL_arraysize(commands); ++i) {
        Uint8 *cmd = commands[i], reply[64];
        UInt32 size = sizeof reply;
        if ((*usb)->WritePipeTO(usb, out, cmd, 8 + cmd[5], 100, 150)) return false;
        /* The LED acknowledgement can take longer or be absent. */
        (*usb)->ReadPipeTO(usb, in, reply, &size, 50, 100);
    }
    return true;
}

static bool initialize_usb(IOHIDDeviceRef device, unsigned player)
{
    NSNumber *location = (__bridge NSNumber *)IOHIDDeviceGetProperty(device, CFSTR(kIOHIDLocationIDKey));
    if (!location) return false;
    NSMutableDictionary *match = CFBridgingRelease(IOServiceMatching(kIOUSBInterfaceClassName));
    match[@kIOPropertyMatchKey] = @{@"locationID":location, @"idVendor":@0x057e,
                                    @"bInterfaceClass":@255};
    io_service_t service = IOServiceGetMatchingService(kIOMainPortDefault,
                                                      (__bridge_retained CFDictionaryRef)match);
    if (!service) return false;
    IOCFPlugInInterface **plugin = NULL;
    SInt32 score;
    IOReturn result = IOCreatePlugInInterfaceForService(service, kIOUSBInterfaceUserClientTypeID,
                                                        kIOCFPlugInInterfaceID, &plugin, &score);
    IOObjectRelease(service);
    if (result || !plugin) return false;
    USBInterface usb = NULL;
    (*plugin)->QueryInterface(plugin, CFUUIDGetUUIDBytes(kIOUSBInterfaceInterfaceID300), (void **)&usb);
    (*plugin)->Release(plugin);
    if (!usb) return false;
    bool ok = false;
    if ((*usb)->USBInterfaceOpen(usb) == kIOReturnSuccess) {
        ok = configure(usb, player);
        (*usb)->USBInterfaceClose(usb);
    }
    (*usb)->Release(usb);
    return ok;
}

static void connected(void *ctx, IOReturn result, void *sender, IOHIDDeviceRef device)
{
    NSNumber *pid = (__bridge NSNumber *)IOHIDDeviceGetProperty(device, CFSTR(kIOHIDProductIDKey));
    for (unsigned i = 0; i < SDL_arraysize(pads); ++i) {
        if (pads[i].device) continue;
        pads[i].device = device;
        pads[i].product = pid.unsignedShortValue;
        if (!initialize_usb(device, i))
            SDL_Log("Switch 2 USB: unable to initialize %04x", pads[i].product);
        return;
    }
}

static void disconnected(void *ctx, IOReturn result, void *sender, IOHIDDeviceRef device)
{
    for (unsigned i = 0; i < SDL_arraysize(pads); ++i) {
        if (pads[i].device != device) continue;
        switch2_close(pads[i].stick);
        pads[i] = (WiredPad){0};
    }
}

static void report(void *ctx, IOReturn result, void *sender, IOHIDReportType type,
                   uint32_t id, uint8_t *bytes, CFIndex len)
{
    if (result || id != 5 || len < 63 || bytes[0] != 5) return;
    for (unsigned i = 0; i < SDL_arraysize(pads); ++i) {
        WiredPad *pad = &pads[i];
        if (pad->device != sender) continue;
        if (!pad->stick) {
            pad->stick = switch2_open(pad->product);
            if (!pad->stick) return;
            SDL_Log("Switch 2 USB: receiving input from %s", SDL_GetJoystickName(pad->stick));
        }
        switch2_report(pad->stick, pad->product, bytes + 1, len - 1);
        return;
    }
}

void switch2_usb_stop(void)
{
    if (!manager) return;
    IOHIDManagerUnscheduleFromRunLoop(manager, CFRunLoopGetMain(), kCFRunLoopDefaultMode);
    IOHIDManagerClose(manager, kIOHIDOptionsTypeNone);
    CFRelease(manager);
    manager = NULL;
    for (unsigned i = 0; i < SDL_arraysize(pads); ++i) {
        switch2_close(pads[i].stick);
        pads[i] = (WiredPad){0};
    }
}

void switch2_usb_start(void)
{
    if (manager) return;
    manager = IOHIDManagerCreate(NULL, kIOHIDOptionsTypeNone);
    if (!manager) return;
    NSMutableArray *matches = [NSMutableArray array];
    for (NSNumber *pid in @[@(PRO2), @(GC2), @(JC_LEFT), @(JC_RIGHT)]) {
        [matches addObject:@{@kIOHIDVendorIDKey:@0x057e, @kIOHIDProductIDKey:pid,
                             @kIOHIDTransportKey:@"USB"}];
    }
    IOHIDManagerSetDeviceMatchingMultiple(manager, (__bridge CFArrayRef)matches);
    IOHIDManagerRegisterDeviceMatchingCallback(manager, connected, NULL);
    IOHIDManagerRegisterDeviceRemovalCallback(manager, disconnected, NULL);
    IOHIDManagerRegisterInputReportCallback(manager, report, NULL);
    IOHIDManagerScheduleWithRunLoop(manager, CFRunLoopGetMain(), kCFRunLoopDefaultMode);
    if (IOHIDManagerOpen(manager, kIOHIDOptionsTypeNone) != kIOReturnSuccess)
        SDL_Log("Switch 2 USB: macOS could not open the controller");
}
