import Foundation
@preconcurrency import CoreBluetooth
import MKSwiftBleModule

public final class MKNNBCentralManager: NSObject, @unchecked Sendable {
    private nonisolated(unsafe) static var _shared: MKNNBCentralManager?
    private static let sharedLock = NSLock()

    public static var shared: MKNNBCentralManager {
        sharedLock.lock()
        defer { sharedLock.unlock() }
        if let manager = _shared { return manager }
        let manager = MKNNBCentralManager()
        _shared = manager
        return manager
    }

    /// Destroy the MKNNBCentralManager singleton and the MKSwiftBleBaseCentralManager singleton.
    /// After the dfu upgrade, you need to destroy these two and then reinitialize.
    public static func sharedDealloc() {
        MKSwiftBleBaseCentralManager.singleDealloc()
        sharedLock.lock()
        defer { sharedLock.unlock() }
        _shared = nil
    }

    /// Destroy the MKNNBCentralManager singleton and remove the manager list of MKSwiftBleBaseCentralManager.
    public static func removeFromCentralList() {
        MKSwiftBleBaseCentralManager.shared.removeCentralManager()
        sharedLock.lock()
        defer { sharedLock.unlock() }
        _shared = nil
    }

    public weak var delegate: MKNNBCentralManagerScanDelegate?

    private override init() {
        super.init()
        MKSwiftBleBaseCentralManager.shared.configCentralManager(self)
    }

    // MARK: - Public method

    public func centralManager() -> CBCentralManager {
        MKSwiftBleBaseCentralManager.shared.centralManager
    }

    public func peripheral() -> CBPeripheral? {
        MKSwiftBleBaseCentralManager.shared.peripheral()
    }

    /// Current Bluetooth center status
    public func centralStatus() -> MKNNBCentralManagerStatus {
        MKSwiftBleBaseCentralManager.shared.centralStatus == .enable ? .enable : .unable
    }

    /// Bluetooth Center starts scanning
    public func startScan() {
        MKSwiftBleBaseCentralManager.shared.scanForPeripherals(
            withServices: [],
            options: [CBCentralManagerScanOptionAllowDuplicatesKey: NSNumber(value: true)]
        )
    }

    /// Bluetooth center stops scanning
    public func stopScan() {
        MKSwiftBleBaseCentralManager.shared.stopScan()
    }

    private func convertAdvInfoToDict(_ info: MKBleAdvInfo) -> [String: Any] {
        var dict: [String: Any] = [:]
        if let localName = info.localName {
            dict[CBAdvertisementDataLocalNameKey] = localName
        }
        if let serviceUUIDs = info.serviceUUIDs {
            dict[CBAdvertisementDataServiceUUIDsKey] = serviceUUIDs
        }
        if let serviceData = info.serviceData {
            dict[CBAdvertisementDataServiceDataKey] = serviceData
        }
        if let manufacturerData = info.manufacturerData {
            dict[CBAdvertisementDataManufacturerDataKey] = manufacturerData
        }
        if let txPowerLevel = info.txPowerLevel {
            dict[CBAdvertisementDataTxPowerLevelKey] = NSNumber(value: txPowerLevel)
        }
        if let isConnectable = info.isConnectable {
            dict[CBAdvertisementDataIsConnectable] = isConnectable
        }
        return dict
    }
}

extension MKNNBCentralManager: MKSwiftBleCentralManagerProtocol {
    public func centralManagerDiscoverPeripheral(_ peripheral: CBPeripheral,
                                                 advertisementData: MKBleAdvInfo) {
        DispatchQueue.global().async { [weak self] in
            guard let self else { return }
            let advDict = self.convertAdvInfoToDict(advertisementData)
            let beaconList = MKNNBBaseBeacon.parseAdvData(advDict)
            guard MKValidator.isValidArray(beaconList) else { return }
            for beacon in beaconList {
                beacon.identifier = peripheral.identifier.uuidString
                beacon.rssi = advertisementData.rssi
                beacon.peripheral = peripheral
                beacon.deviceName = advertisementData.localName
            }
            if self.delegate != nil {
                DispatchQueue.main.async {
                    self.delegate?.mk_nnb_receiveBeacon(beaconList)
                }
            }
        }
    }

    public func centralManagerStartScan() {
        delegate?.mk_nnb_startScan()
    }

    public func centralManagerStopScan() {
        delegate?.mk_nnb_stopScan()
    }

    public func centralManagerStateChanged(_ state: MKSwiftCentralManagerState) {
        NotificationCenter.default.post(name: .mk_nnb_centralManagerStateChanged, object: nil)
    }

    public func peripheralConnectStateChanged(_ state: MKSwiftPeripheralConnectState) {
        // Nothing to do, the nano beacon is a broadcast-only device.
    }

    public func peripheral(_ peripheral: CBPeripheral,
                           didUpdateValueFor characteristic: CBCharacteristic,
                           error: Error?) {
        if error != nil {
            print("+++++++++++++++++接收数据出错")
            return
        }
    }

    public func peripheral(_ peripheral: CBPeripheral,
                           didWriteValueFor characteristic: CBCharacteristic,
                           error: Error?) {
        if error != nil {
            print("+++++++++++++++++发送数据出错")
            return
        }
    }
}
