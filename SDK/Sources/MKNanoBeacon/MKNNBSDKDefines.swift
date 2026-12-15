import Foundation
@preconcurrency import CoreBluetooth
import MKSwiftBleModule

// MARK: - Notification

public extension Notification.Name {
    /// Notification of changes in the status of the Bluetooth Center.
    /// (OC: `mk_nnb_centralManagerStateChangedNotification`)
    nonisolated static let mk_nnb_centralManagerStateChanged = Notification.Name("mk_nnb_centralManagerStateChangedNotification")
}

// MARK: - Enumerations

public enum MKNNBCentralManagerStatus: Int, Sendable {
    case unable = 0
    case enable = 1
}

// MARK: - Protocols

public protocol MKNNBCentralManagerScanDelegate: AnyObject {
    /// Scan to new device.
    func mk_nnb_receiveBeacon(_ beaconList: [MKNNBBaseBeacon])

    /// Starts scanning equipment.
    func mk_nnb_startScan()

    /// Stops scanning equipment.
    func mk_nnb_stopScan()
}

public extension MKNNBCentralManagerScanDelegate {
    func mk_nnb_startScan() {}
    func mk_nnb_stopScan() {}
}
