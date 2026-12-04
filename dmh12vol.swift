import Foundation
import IOKit.hid
import AppKit

let debug = CommandLine.arguments.contains("--debug")

func volumne(up: Bool) {
    let key = up ? 0 : 1

    for state in [0xA00, 0xB00] {
        NSEvent.otherEvent(
            with: .systemDefined,
            location: .zero,
            modifierFlags: .init(rawValue: UInt(state)),
            timestamp: 0,
            windowNumber: 0,
            context: nil,
            subtype: 8,
            data1: (key << 16) | state,
            data2: -1
        )?.cgEvent?.post(tap: .cghidEventTap)
    }
}

let manager = IOHIDManagerCreate(kCFAllocatorDefault, IOOptionBits(0))
let matching: [String: Any] = ["VendorID": 0x5131, "ProductID": 0x2007] // hidutil list | grep DM-H1
IOHIDManagerSetDeviceMatching(manager, matching as CFDictionary)

IOHIDManagerRegisterInputValueCallback(
    manager, { _, _, _, value in
        let element = IOHIDValueGetElement(value)
        let page = IOHIDElementGetUsagePage(element)
        let usage = IOHIDElementGetUsage(element)
        let number = IOHIDValueGetIntegerValue(value)
        let relative = IOHIDElementIsRelative(element)

        if debug {
            print(String(
                format: "Page: 0x%04X Usage: 0x%04X Value: %ld Relative: %@",
                page, usage, number,
                relative ? "yes" : "no"
            ))
        }

        if page == 0x01 && usage == 0x37 && relative && number != 0 {
            volumne(up: number > 0)
        }
    }, nil)

if debug {
    IOHIDManagerRegisterInputReportCallback(manager, { _, _, _, _, reportID, report, length in
        let bytes = UnsafeBufferPointer(start: report, count: length)
            .map { String(format: "%02X", $0) }
            .joined(separator: " ")
        print("Report \(reportID): \(bytes)")
    }, nil)
}

IOHIDManagerScheduleWithRunLoop(manager, CFRunLoopGetCurrent(), CFRunLoopMode.defaultMode.rawValue)

let result = IOHIDManagerOpen(manager, IOOptionBits(0))

guard result == kIOReturnSuccess else {
    print("Could not open HID manager: \(result)")
    exit(1)
}

print("Listening for DM-H1 events...")

CFRunLoopRun()
