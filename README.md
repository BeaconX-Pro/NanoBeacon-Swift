# NanoBeacon iOS Software Development Kit Guide (Swift)

* This SDK supports MOKO NanoBeacon broadcast-only devices. Because NanoBeacons do not expose a writable GATT service, the SDK provides **scanning and advertising-frame parsing only** — no connection or configuration API.

## Design instructions

* We divide the SDK into two core classes. For ease of understanding, let's take a look at the related classes and the relationships between them.

`MKNNBCentralManager`: global manager, check the system's Bluetooth status, listen for status changes, and scan for NanoBeacon devices.

`MKNNBBaseBeacon`: base advertising model. `MKNNBBaseBeacon.parseAdvData(_:)` decodes one raw advertising packet into one of several concrete models (UID / URL / TLM / SensorInfo / NanoBeaconInfo).

## Scanning Stage

In this stage, `MKNNBCentralManager` scans and analyses the advertising data of NanoBeacon devices. Each discovered packet is parsed into a beacon list and delivered to the delegate.

```swift
MKNNBCentralManager.shared.delegate = self

func mk_nnb_receiveBeacon(_ beaconList: [MKNNBBaseBeacon]) {
    // beaconList contains the parsed advertising frames of the scanned device.
    // You can identify the frame type via beacon.frameType and cast accordingly.
}
```

# Get Started

### Development environment

* Xcode 16+, Swift 6 strict concurrency enabled;
* iOS 18, we limit the minimum iOS system version to 18.0;

### Import to Project

This repository is a Swift Package that only delivers the SDK: the package manifest at the repository root exposes a single library product, so adding the dependency loads the SDK and nothing else.

Add the repository as a Swift Package dependency:

```swift
.package(url: "https://github.com/BeaconX-Pro/NanoBeacon-Swift.git", branch: "main")
```

Then add the SDK product to your target:

```swift
.target(
    name: "YourApp",
    dependencies: [
        .product(name: "MKNanoBeacon", package: "NanoBeacon-Swift")
    ]
)
```

Or add it via Xcode: **File → Add Packages…**, enter the URL, then select the **MKNanoBeacon** product.

The example app (`MKNanoBeaconApp`) is only a demo of the SDK, it is not part of the package and will never be compiled into your dependencies.

The SDK has a single external dependency, resolved automatically by Swift Package Manager:

```swift
.package(url: "https://github.com/MOKO-iOS-Base-Library/MKSwiftBleModule.git", from: "1.1.3")
```

Then import:

```swift
import MKNanoBeacon
```

### Bluetooth permissions

Add the following keys to your `Info.plist`:

```xml
<key>NSBluetoothAlwaysUsageDescription</key>
<string>Your app needs Bluetooth to discover nearby NanoBeacon devices.</string>
<key>NSBluetoothPeripheralUsageDescription</key>
<string>Your app needs Bluetooth to discover nearby NanoBeacon devices.</string>
```

## Start Developing

### Get sharedInstance of Manager

First of all, the developer should get the sharedInstance of Manager:

```swift
let manager = MKNNBCentralManager.shared
```

#### 1. Start scanning to find nearby devices

* 1. Set the scan delegate and implement the related delegate methods:

```swift
manager.delegate = self
```

* 2. Start scanning:

```swift
manager.startScan()
```

* 3. At the same time, you can stop scanning:

```swift
manager.stopScan()
```

The scan delegate `MKNNBCentralManagerScanDelegate` has three methods, all but `mk_nnb_receiveBeacon` are optional:

```swift
func mk_nnb_receiveBeacon(_ beaconList: [MKNNBBaseBeacon]) {
    // Called for every discovered advertising packet.
}
func mk_nnb_startScan()    // optional
func mk_nnb_stopScan()     // optional
```

#### 2. Beacon data models

`MKNNBBaseBeacon.parseAdvData(_:)` decodes one raw advertising packet. All concrete models inherit `MKNNBBaseBeacon`, which exposes:

| Field | Type | Description |
| --- | --- | --- |
| `deviceName` | `String?` | Local name |
| `rssi` | `NSNumber?` | Signal strength in dBm |
| `identifier` | `String?` | UUID of the peripheral |
| `peripheral` | `CBPeripheral?` | Raw peripheral reference |
| `advertiseData` | `Data?` | Raw manufacturer data payload |
| `frameType` | `MKNNBDataFrameType` | Type enum of the frame |

Concrete models:

| Model | `frameType` | Description |
| --- | --- | --- |
| `MKNNBUIDBeacon` | `.uid` | Eddystone UID frame (namespace ID, instance ID) |
| `MKNNBURLBeacon` | `.url` | Eddystone URL frame |
| `MKNNBTLMBeacon` | `.tlm` | Eddystone TLM frame (battery voltage, temperature, advertising count, uptime) |
| `MKNNBSensorInfoBeacon` | `.sensorInfo` | Sensor info frame (temperature, humidity, PIR / door / light sensor status) |
| `MKNNBNanoBeaconInfoBeacon` | `.nanoBeaconInfo` | NanoBeacon info frame (MAC address, battery, Adv interval, Tx power, sensor status, device name) |

Example:

```swift
func mk_nnb_receiveBeacon(_ beaconList: [MKNNBBaseBeacon]) {
    for beacon in beaconList {
        if let uid = beacon as? MKNNBUIDBeacon {
            print("UID: \(uid.namespaceID) / \(uid.instanceID)")
        } else if let url = beacon as? MKNNBURLBeacon {
            print("URL: \(url.urlString ?? "")")
        } else if let tlm = beacon as? MKNNBTLMBeacon {
            print("Voltage: \(tlm.voltage)")
        } else if let sensor = beacon as? MKNNBSensorInfoBeacon {
            print("PIR: \(sensor.pirStatus), Hall: \(sensor.hallStatus)")
        } else if let info = beacon as? MKNNBNanoBeaconInfoBeacon {
            print("MAC: \(info.macAddress), Battery: \(info.voltage)")
        }
    }
}
```

#### 3. Get Bluetooth State

Through the manager, you can get the current Bluetooth state of the mobile phone. If you want to monitor the change of this state, register the following notification:

* When the Bluetooth state of the mobile phone changes, <font color=#FF0000 face="黑体">`mk_nnb_centralManagerStateChanged`</font> will be posted. You can get the status in this way:

```swift
NotificationCenter.default.addObserver(self,
                                       selector: #selector(centralManagerStateChanged),
                                       name: .mk_nnb_centralManagerStateChanged,
                                       object: nil)

@objc private func centralManagerStateChanged() {
    let status = MKNNBCentralManager.shared.centralStatus()
    // MKNNBCentralManagerStatus.enable / .unable
}
```

You can also check the status directly before starting the scan:

```swift
if MKNNBCentralManager.shared.centralStatus() != .enable {
    // Bluetooth is not available
}
```

#### 4. Release the Manager

```swift
MKNNBCentralManager.sharedDealloc()
MKNNBCentralManager.shared.removeFromCentralList()
```

# Change log

* 20261215 first version;
