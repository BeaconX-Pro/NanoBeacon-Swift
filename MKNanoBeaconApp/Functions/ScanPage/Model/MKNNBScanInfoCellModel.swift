import Foundation
@preconcurrency import CoreBluetooth
import MKSwiftBeaconXCustomUI

public final class MKNNBScanInfoCellModel: NSObject {
    /// Advertising frames of this device: TLM, UID, URL, Sensor info and NanoBeacon info frames
    /// are all added into the advertising array of the corresponding device info frame.
    public var advertiseList: [MKSwiftBXScanBaseModel] = []
    /// peripheral identifier, used to check whether the device already exists in the device list.
    public var identifier = ""
    /// The time when the device was scanned last time.
    public var lastScanDate: TimeInterval = 0

    // MARK: - MKNNBScanInfoCellProtocol

    public var peripheral: CBPeripheral?
    /// Signal strength, it changes dynamically.
    public var rssi = ""
    /// Time difference in ms between this scan and the previous scan of the device.
    public var displayTime = ""
    public var tagID = ""
    /// Battery Voltage
    public var battery = ""
    public var macAddress = ""
    public var deviceName = ""

    public override init() {
        super.init()
    }
}
