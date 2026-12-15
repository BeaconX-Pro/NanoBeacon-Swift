# MK NanoBeacon iOS SDK (Swift)

Swift SDK and example application for **MOKO NanoBeacon** broadcast beacons.

This repository contains two parts:

| Path | Description |
| --- | --- |
| `MKNanoBeaconApp.xcodeproj` / `MKNanoBeaconApp/` | A ready-to-run, debuggable Xcode example app: scanning, advertising frame filter, frame detail list and about page |
| `SDK/` | A standalone Swift Package that only contains the scanning and advertising-frame parsing code, with no business UI. This is the part delivered to customers |

The SDK is a one-to-one Swift port of the original Objective-C module: advertising frame parsing,
field offsets, validation rules, UI strings, layouts and image assets are preserved.
NanoBeacon devices are broadcast-only, therefore the SDK provides scanning only and no connection API.

- Repository: <https://github.com/BeaconX-Pro/NanoBeacon-Swift>
- SDK source: `SDK/Sources/MKNanoBeacon`
- Minimum iOS version: iOS 18.0, Xcode 16 or later

## Requirements

| Item | Version |
| --- | --- |
| iOS | 18.0+ |
| Xcode | 16.0+ |
| Swift | 6.0 |

## 1. Run the example app

1. Open `MKNanoBeaconApp.xcodeproj` in Xcode.
2. Select the `MKNanoBeaconApp` scheme and any iOS 18+ device.
3. Bluetooth scanning requires a real device. The app launches on the Simulator, but no beacon can be discovered there.

The example app uses Swift Package Manager. All dependencies are resolved automatically on first open:

| Package | Product | Requirement | Resolved | Used by |
| --- | --- | --- | --- | --- |
| [MKBaseSwiftModule](https://github.com/MOKO-iOS-Base-Library/MKBaseSwiftModule.git) | `MKBaseSwiftModule` | 1.1.2+ | 1.1.2 | Example app |
| [MKSwiftBleModule](https://github.com/MOKO-iOS-Base-Library/MKSwiftBleModule.git) | `MKSwiftBleModule` | 1.1.3+ | 1.1.3 | SDK + example app |
| [MKSwiftCustomUI](https://github.com/MOKO-iOS-Base-Library/MKSwiftCustomUI.git) | `MKSwiftCustomUI` | 1.0.10+ | 1.0.10 | Example app |
| [MKSwiftBeaconXCustomUI](https://github.com/MOKO-iOS-Base-Library/MKSwiftBeaconXCustomUI.git) | `MKSwiftBeaconXCustomUI` | 1.0.0+ | 1.1.2 | Example app |
| [SnapKit](https://github.com/SnapKit/SnapKit.git) | `SnapKit` | 5.6.0+ | 5.7.1 | Example app |
| [IQKeyboardManager](https://github.com/hackiftekhar/IQKeyboardManager.git) | `IQKeyboardManagerSwift` | 7.0.0+ | 7.2.0 | Example app |

Transitive dependencies resolved automatically: `Toast-Swift` 5.1.1, `ZIPFoundation` 0.9.21,
`IQKeyboardCore` 1.0.9, `IQKeyboardNotification` 1.0.7, `IQTextInputViewNotification` 1.0.9.

> The SDK depends on `MKSwiftBleModule` only. All other packages above are used by the example app
> and are not required by your own app.

## 2. Add the SDK to your app

The repository exposes the SDK at its root, so the whole repository can be used as a Swift Package dependency directly.

### Option A: Xcode

1. Select **File > Add Package Dependencies…**.
2. Enter the repository URL:

   ```
   https://github.com/BeaconX-Pro/NanoBeacon-Swift.git
   ```

3. Add the **MKNanoBeacon** product to your app target.

### Option B: Package.swift

```swift
dependencies: [
    .package(url: "https://github.com/BeaconX-Pro/NanoBeacon-Swift.git", branch: "main")
],
targets: [
    .target(
        name: "YourApp",
        dependencies: [
            .product(name: "MKNanoBeacon", package: "NanoBeacon-Swift")
        ]
    )
]
```

Pin to a release tag once available:

```swift
.package(url: "https://github.com/BeaconX-Pro/NanoBeacon-Swift.git", from: "1.0.0")
```

The SDK has a single external dependency, which Swift Package Manager resolves for you:

```swift
.package(url: "https://github.com/MOKO-iOS-Base-Library/MKSwiftBleModule.git", from: "1.1.3")
```

### Option C: Source files

Copy `SDK/Sources/MKNanoBeacon` into your project and add `MKSwiftBleModule` through Swift Package Manager as shown above.

### Bluetooth permissions

Add the following keys to your `Info.plist`:

```xml
<key>NSBluetoothAlwaysUsageDescription</key>
<string>Your app needs Bluetooth to communicate with the device.</string>
<key>NSBluetoothPeripheralUsageDescription</key>
<string>Your app needs Bluetooth to communicate with the device.</string>
```

## 3. Use the SDK

### 3.1 Scan for devices

```swift
import MKNanoBeacon

MKNNBCentralManager.shared.delegate = self
MKNNBCentralManager.shared.startScan()

func mk_nnb_receiveBeacon(_ beaconList: [MKNNBBaseBeacon]) {
    // Parsed advertising frames of one device
}
```

The scan delegate `MKNNBCentralManagerScanDelegate` also reports `mk_nnb_startScan()` and
`mk_nnb_stopScan()`; both are optional.

Check the current Bluetooth status before starting a scan:

```swift
if MKNNBCentralManager.shared.centralStatus() != .enable {
    // Bluetooth is not available
}
```

Bluetooth state changes are broadcast through `Notification.Name.mk_nnb_centralManagerStateChanged`.

### 3.2 Advertising frame models

`MKNNBBaseBeacon.parseAdvData(_:)` decodes one advertising packet into one of the following models,
all of them inherit `MKNNBBaseBeacon` (`deviceName`, `rssi`, `identifier`, `peripheral`, `advertiseData`, `frameType`):

| Model | `frameType` | Description |
| --- | --- | --- |
| `MKNNBUIDBeacon` | `.uid` | Eddystone UID frame (namespace ID, instance ID) |
| `MKNNBURLBeacon` | `.url` | Eddystone URL frame |
| `MKNNBTLMBeacon` | `.tlm` | Eddystone TLM frame (battery voltage, temperature, advertising count, uptime) |
| `MKNNBSensorInfoBeacon` | `.sensorInfo` | Sensor info frame (temperature, humidity, PIR / door / light sensor status) |
| `MKNNBNanoBeaconInfoBeacon` | `.nanoBeaconInfo` | NanoBeacon info frame (manufacturer `0x0505`, 17 bytes: MAC address, battery, Adv interval, Tx power, sensor status, device name) |

### 3.3 Stop scanning

```swift
MKNNBCentralManager.shared.stopScan()
```

`MKNNBCentralManager.sharedDealloc()` and `MKNNBCentralManager.shared.removeFromCentralList()`
release the singletons; the second one also removes the manager from the base central manager list.

## 4. SDK files

| File | Responsibility |
| --- | --- |
| `MKNNBCentralManager.swift` | Global manager: Bluetooth state, scanning, scan delegate |
| `MKNNBBaseBeacon.swift` | Advertising models and advertising packet parsing |
| `MKNNBAdopter.swift` | Byte/hex conversion helpers used by the frame parsers |
| `MKNNBSDKDefines.swift` | Status enums, notification names and delegate protocols |

## 5. Example app structure

| Path | Description |
| --- | --- |
| `Functions/ScanPage` | Scanning, pull-down refresh with rotating icon, platform filter and advertising frame list |
| `Functions/AboutPage` | About page |
| `Expand/`, `Resources/` | Image helper, keyboard helper and PNG assets |

`Functions`, `Expand` and `Resources` belong to the example app and are not delivered as part of the SDK.

## 6. Notes

- Scanning must be validated on a real device; the Simulator never reports a Bluetooth peripheral.
- All parse results and Bluetooth state callbacks are delivered on the main thread.
- No data is cached by the SDK: every advertising packet is parsed when it is received.
