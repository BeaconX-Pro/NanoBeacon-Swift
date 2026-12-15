import Foundation
@preconcurrency import CoreBluetooth
import MKSwiftBleModule

/// Advertising data frame type
///
/// - uid: UID
/// - url: URL
/// - tlm: TLM
/// - sensorInfo: Sensor Info
/// - nanoBeaconInfo: NanoBeacon info
/// - unknown: Unknown
public enum MKNNBDataFrameType: Int, Sendable {
    case uid = 0
    case url = 1
    case tlm = 2
    case sensorInfo = 3
    case nanoBeaconInfo = 4
    case unknown = 5
}

open class MKNNBBaseBeacon: NSObject, @unchecked Sendable {
    /// Frame type
    public var frameType: MKNNBDataFrameType = .unknown
    public var deviceName: String?
    /// rssi
    public var rssi: NSNumber = 0
    /// Scanned device identifier
    public var identifier = ""
    /// Scanned devices
    public var peripheral: CBPeripheral?
    /// Advertisement data of device
    public var advertiseData: Data?

    public override init() {
        super.init()
    }

    public static func parseAdvData(_ advData: [String: Any]) -> [MKNNBBaseBeacon] {
        guard MKValidator.isValidDictionary(advData) else {
            return []
        }
        let advDic = advData[CBAdvertisementDataServiceDataKey] as? [CBUUID: Data]
        let manufacturerData = advData[CBAdvertisementDataManufacturerDataKey] as? Data

        if let manufacturerData,
           manufacturerData.count >= 2,
           manufacturerData.prefix(2) == MKSwiftBleSDKAdopter.stringToData("0505").prefix(2),
           manufacturerData.count == 17 {
            let beacon = MKNNBNanoBeaconInfoBeacon(advData: manufacturerData)
            beacon.advertiseData = manufacturerData
            beacon.frameType = .nanoBeaconInfo
            return [beacon]
        }

        var beaconList: [MKNNBBaseBeacon] = []
        guard let advDic else {
            return beaconList
        }
        for (key, value) in advDic {
            if key == CBUUID(string: "FEAA") {
                guard !value.isEmpty else { continue }
                let frameType = fetchFEAAFrameType(value)
                if let beacon = fetchBaseBeacon(frameType: frameType, advData: value) {
                    beaconList.append(beacon)
                }
            } else if key == CBUUID(string: "EA01") {
                guard !value.isEmpty else { continue }
                let frameType = fetchEA01FrameType(value)
                if let beacon = fetchBaseBeacon(frameType: frameType, advData: value) {
                    beaconList.append(beacon)
                }
            }
        }
        return beaconList
    }

    public static func parseDataTypeWithSlotData(_ slotData: Data) -> MKNNBDataFrameType {
        guard !slotData.isEmpty else { return .unknown }
        switch slotData[slotData.startIndex] {
        case 0x00:
            return .uid
        case 0x10:
            return .url
        case 0x20:
            return .tlm
        case 0x82:
            return .sensorInfo
        default:
            return .unknown
        }
    }

    private static func fetchBaseBeacon(frameType: MKNNBDataFrameType,
                                        advData: Data) -> MKNNBBaseBeacon? {
        let beacon: MKNNBBaseBeacon?
        switch frameType {
        case .uid:
            beacon = MKNNBUIDBeacon(advData: advData)
        case .url:
            beacon = MKNNBURLBeacon(advData: advData)
        case .tlm:
            beacon = MKNNBTLMBeacon(advData: advData)
        case .sensorInfo:
            beacon = MKNNBSensorInfoBeacon(advData: advData)
        default:
            return nil
        }
        beacon?.advertiseData = advData
        beacon?.frameType = frameType
        return beacon
    }

    private static func fetchFEAAFrameType(_ stoneData: Data) -> MKNNBDataFrameType {
        guard !stoneData.isEmpty else { return .unknown }
        switch stoneData[stoneData.startIndex] {
        case 0x00:
            return .uid
        case 0x10:
            return .url
        case 0x20:
            return .tlm
        default:
            return .unknown
        }
    }

    private static func fetchEA01FrameType(_ customData: Data) -> MKNNBDataFrameType {
        guard !customData.isEmpty else { return .unknown }
        switch customData[customData.startIndex] {
        case 0x82:
            return .sensorInfo
        default:
            return .unknown
        }
    }

    static func fetchFrameTypeWithAdvData(_ advDic: [CBUUID: Data]) -> MKNNBDataFrameType {
        if let stoneData = advDic[CBUUID(string: "FEAA")], !stoneData.isEmpty {
            switch stoneData[stoneData.startIndex] {
            case 0x00:
                return .uid
            case 0x10:
                return .url
            case 0x20:
                return .tlm
            default:
                return .unknown
            }
        }
        guard let customData = advDic[CBUUID(string: "EA01")], !customData.isEmpty else {
            return .unknown
        }
        switch customData[customData.startIndex] {
        case 0x82:
            return .sensorInfo
        default:
            return .unknown
        }
    }
}

public final class MKNNBUIDBeacon: MKNNBBaseBeacon, @unchecked Sendable {
    /// RSSI@0m
    public var txPower: NSNumber = 0
    public var namespaceId = ""
    public var instanceId = ""

    public init?(advData: Data) {
        super.init()
        // On the spec, its 20 bytes. But some beacons doesn't advertise the last 2 RFU bytes.
        guard advData.count >= 18 else { return nil }
        let bytes = [UInt8](advData)
        let txPowerChar = bytes[1]
        if txPowerChar & 0x80 != 0 {
            txPower = NSNumber(value: -0x100 + Int(txPowerChar))
        } else {
            txPower = NSNumber(value: Int(txPowerChar))
        }
        namespaceId = bytes[2...11].map { String(format: "%02x", $0) }.joined()
        instanceId = bytes[12...17].map { String(format: "%02x", $0) }.joined()
    }
}

public final class MKNNBURLBeacon: MKNNBBaseBeacon, @unchecked Sendable {
    /// RSSI@0m
    public var txPower: NSNumber = 0
    /// URL Content
    public var shortUrl = ""

    public init?(advData: Data) {
        super.init()
        guard advData.count >= 3 else { return nil }
        let bytes = [UInt8](advData)
        let txPowerChar = bytes[1]
        if txPowerChar & 0x80 != 0 {
            txPower = NSNumber(value: -0x100 + Int(txPowerChar))
        } else {
            txPower = NSNumber(value: Int(txPowerChar))
        }
        let urlScheme = MKNNBAdopter.getUrlscheme(CChar(bitPattern: bytes[2]))
        var url = urlScheme
        for index in 0..<(advData.count - 3) {
            url += MKNNBAdopter.getEncodedString(CChar(bitPattern: bytes[index + 3]))
        }
        shortUrl = url
    }
}

public final class MKNNBTLMBeacon: MKNNBBaseBeacon, @unchecked Sendable {
    public var version: NSNumber = 0
    public var mvPerbit: NSNumber = 0
    public var temperature: NSNumber = 0
    public var advertiseCount: NSNumber = 0
    public var deciSecondsSinceBoot: NSNumber = 0

    public init?(advData: Data) {
        super.init()
        guard advData.count >= 14 else { return nil }
        let bytes = [UInt8](advData)
        version = NSNumber(value: Int(bytes[1]))
        mvPerbit = NSNumber(value: (Int(bytes[2]) << 8) + Int(bytes[3]))

        let temperatureInt = bytes[4]
        if temperatureInt & 0x80 != 0 {
            temperature = NSNumber(value: Float(-0x100 + Int(temperatureInt)) + Float(bytes[5]) / 256.0)
        } else {
            temperature = NSNumber(value: Float(temperatureInt) + Float(bytes[5]) / 256.0)
        }

        let advertiseCountValue = Float(bytes[6]) * 16777216.0
            + Float(bytes[7]) * 65536.0
            + Float(bytes[8]) * 256.0
            + Float(bytes[9])
        advertiseCount = NSNumber(value: Int(advertiseCountValue))

        let deciSecondsSinceBootValue = (Float(Int(bytes[10]) * 16777216)
            + Float(Int(bytes[11]) * 65536)
            + Float(Int(bytes[12]) * 256)
            + Float(bytes[13])) / 10.0
        deciSecondsSinceBoot = NSNumber(value: deciSecondsSinceBootValue)
    }
}

public final class MKNNBSensorInfoBeacon: MKNNBBaseBeacon, @unchecked Sendable {
    /// Temperature
    public var temperature = ""
    /// Battery Voltage.
    public var battery = ""
    /// Tag ID.
    public var tagID = ""

    public init(advData: Data) {
        super.init()
        let content = MKSwiftBleSDKAdopter.hexStringFromData(advData)
        let temperatureContent = content.bleSubstring(from: 24, length: 4)
        if !(temperatureContent.uppercased() == "FFFF") {
            let intTemp = MKSwiftBleSDKAdopter.signedHexTurnToInt(temperatureContent)
            let roundedResult = Float(round((Double(intTemp >> 4) * 0.0625) * 10) / 10.0)
            temperature = String(format: "%.1f", roundedResult)
        }

        battery = MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 32, length: 4))
        tagID = content.bleSubstring(from: 36, length: content.count - 36)
    }
}

public final class MKNNBNanoBeaconInfoBeacon: MKNNBBaseBeacon, @unchecked Sendable {
    public var trigger = false
    /// Battery Voltage.Unit:V
    public var voltage = ""
    /// Beacon Temperature
    public var temperature = ""
    /// SEC CNT.
    public var secCnt = ""
    public var btnAlarmStatus: Int = 0
    public var cutoffStatus: Int = 0
    public var macAddress = ""

    public init(advData: Data) {
        super.init()
        let content = MKSwiftBleSDKAdopter.hexStringFromData(advData)
        var index = 4
        trigger = content.bleSubstring(from: index, length: 2) == "01"
        index += 2
        let tempVol = MKSwiftBleSDKAdopter.getDecimalWithHex(content, range: NSRange(location: index, length: 2))
        voltage = "\(Int(Double(tempVol) * 31.25))"
        index += 2
        let tempTemp1 = content.bleSubstring(from: index, length: 2)
        index += 2
        let tempTemp2 = content.bleSubstring(from: index, length: 2)
        index += 2
        let tempTemp = tempTemp2 + tempTemp1
        let intTemp = MKSwiftBleSDKAdopter.signedHexTurnToInt(tempTemp)
        temperature = String(format: "%.1f", Double(intTemp) * 0.01)

        let tempSecCnt1 = content.bleSubstring(from: index, length: 2)
        index += 2
        let tempSecCnt2 = content.bleSubstring(from: index, length: 2)
        index += 2
        let tempSecCnt3 = content.bleSubstring(from: index, length: 2)
        index += 2
        let tempSecCnt4 = content.bleSubstring(from: index, length: 2)
        index += 2
        let tempSecCnt = tempSecCnt4 + tempSecCnt3 + tempSecCnt2 + tempSecCnt1
        secCnt = MKSwiftBleSDKAdopter.getDecimalStringWithHex(tempSecCnt, range: NSRange(location: 0, length: tempSecCnt.count))

        let tempStatus = content.bleSubstring(from: index, length: 2)
        let binary = MKSwiftBleSDKAdopter.binaryByhex(tempStatus)
        cutoffStatus = Int(binary.bleSubstring(from: 2, length: 1)) ?? 0
        btnAlarmStatus = Int(binary.bleSubstring(from: 3, length: 1)) ?? 0
        index += 2

        let tempMac = content.bleSubstring(from: index, length: 12).uppercased()
        macAddress = [
            tempMac.bleSubstring(from: 10, length: 2),
            tempMac.bleSubstring(from: 8, length: 2),
            tempMac.bleSubstring(from: 6, length: 2),
            tempMac.bleSubstring(from: 4, length: 2),
            tempMac.bleSubstring(from: 2, length: 2),
            tempMac.bleSubstring(from: 0, length: 2)
        ].joined(separator: ":")
    }
}
