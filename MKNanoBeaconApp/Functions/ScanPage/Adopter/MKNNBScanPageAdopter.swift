import Foundation
import UIKit
import MKSwiftBeaconXCustomUI

public enum MKNNBScanPageAdopter {
    /// Convert the scanned beacon data into the corresponding cell model.
    ///
    /// MKNNBSensorInfoBeacon:      Sensor info frame (MKScanSensorInfoCellModel)
    /// MKNNBNanoBeaconInfoBeacon:  NanoBeacon info frame (MKNNBNanoBeaconInfoCellModel)
    /// MKNNBTLMBeacon:             TLM frame (MKSwiftBXScanTLMCellModel)
    /// MKNNBUIDBeacon:             UID frame (MKSwiftBXScanUIDCellModel)
    /// MKNNBURLBeacon:             URL frame (MKSwiftBXScanURLCellModel)
    /// Otherwise returns nil.
    public static func parseBeaconDatas(_ beacon: MKNNBBaseBeacon) -> MKSwiftBXScanBaseModel? {
        if let tempModel = beacon as? MKNNBSensorInfoBeacon {
            // Sensor
            let cellModel = MKScanSensorInfoCellModel()
            cellModel.temperature = tempModel.temperature
            return cellModel
        }
        if let tempModel = beacon as? MKNNBNanoBeaconInfoBeacon {
            // NanoBeacon Info sensor
            let cellModel = MKNNBNanoBeaconInfoCellModel()
            cellModel.temperature = tempModel.temperature
            cellModel.runningTime = tempModel.secCnt
            cellModel.lastBtnStatus = tempModel.btnAlarmStatus
            cellModel.lastCutoffStatus = tempModel.cutoffStatus
            return cellModel
        }
        if let tempModel = beacon as? MKNNBTLMBeacon {
            // TLM
            let cellModel = MKSwiftBXScanTLMCellModel()
            cellModel.version = "\(tempModel.version)"
            cellModel.mvPerbit = "\(tempModel.mvPerbit)"
            cellModel.temperature = "\(tempModel.temperature)"
            cellModel.advertiseCount = "\(tempModel.advertiseCount)"
            cellModel.deciSecondsSinceBoot = "\(tempModel.deciSecondsSinceBoot)"
            return cellModel
        }
        if let tempModel = beacon as? MKNNBUIDBeacon {
            // UID
            let cellModel = MKSwiftBXScanUIDCellModel()
            cellModel.txPower = "\(tempModel.txPower.intValue)"
            cellModel.namespaceId = tempModel.namespaceId
            cellModel.instanceId = tempModel.instanceId
            return cellModel
        }
        if let tempModel = beacon as? MKNNBURLBeacon {
            // URL
            let cellModel = MKSwiftBXScanURLCellModel()
            cellModel.txPower = "\(tempModel.txPower.intValue)"
            cellModel.shortUrl = tempModel.shortUrl
            return cellModel
        }
        return nil
    }

    public static func parseBaseBeaconToInfoModel(_ beacon: MKNNBBaseBeacon?) -> MKNNBScanInfoCellModel {
        guard let beacon else {
            return MKNNBScanInfoCellModel()
        }
        let deviceModel = MKNNBScanInfoCellModel()
        deviceModel.identifier = beacon.peripheral?.identifier.uuidString ?? ""
        deviceModel.rssi = "\(beacon.rssi.intValue)"
        deviceModel.displayTime = "N/A"
        deviceModel.lastScanDate = Date().timeIntervalSince1970 * 1000
        deviceModel.peripheral = beacon.peripheral
        if let deviceName = beacon.deviceName, !deviceName.isEmpty {
            deviceModel.deviceName = deviceName
        }
        if beacon.frameType == .sensorInfo, let tempInfoModel = beacon as? MKNNBSensorInfoBeacon {
            // Sensor info frame
            deviceModel.tagID = tempInfoModel.tagID
            deviceModel.battery = tempInfoModel.battery
        }
        if beacon.frameType == .nanoBeaconInfo, let tempInfoModel = beacon as? MKNNBNanoBeaconInfoBeacon {
            // NanoBeacon info frame
            deviceModel.macAddress = tempInfoModel.macAddress
            deviceModel.battery = tempInfoModel.voltage
        }
        // If it is URL, TLM, UID, Sensor info or NanoBeacon info frame, add it into the data array directly.
        guard let obj = parseBeaconDatas(beacon) else {
            return deviceModel
        }
        obj.advertiseData = beacon.advertiseData
        obj.index = 0
        obj.frameIndex = fetchFrameIndex(obj)
        deviceModel.advertiseList.append(obj)
        return deviceModel
    }

    /// The newly scanned data already exists in the list data source, so the scanned data needs to be
    /// combined with the data in the list data source.
    public static func updateInfoCellModel(_ exsitModel: MKNNBScanInfoCellModel,
                                           beaconData beacon: MKNNBBaseBeacon) {
        exsitModel.peripheral = beacon.peripheral
        exsitModel.rssi = "\(beacon.rssi.intValue)"
        if let deviceName = beacon.deviceName, !deviceName.isEmpty {
            exsitModel.deviceName = deviceName
        }
        if exsitModel.lastScanDate > 0 {
            let space = Date().timeIntervalSince1970 * 1000 - exsitModel.lastScanDate
            if space > 10 {
                exsitModel.displayTime = "<->\(Int(space))ms"
                exsitModel.lastScanDate = Date().timeIntervalSince1970 * 1000
            }
        }
        if beacon.frameType == .sensorInfo, let tempInfoModel = beacon as? MKNNBSensorInfoBeacon {
            // Sensor info frame
            exsitModel.tagID = tempInfoModel.tagID
            exsitModel.battery = tempInfoModel.battery
            return
        }
        if beacon.frameType == .nanoBeaconInfo, let tempModel = beacon as? MKNNBNanoBeaconInfoBeacon {
            // NanoBeacon info frame
            exsitModel.battery = tempModel.voltage
            exsitModel.macAddress = tempModel.macAddress
        }

        // If it is URL, TLM, UID, Sensor info or NanoBeacon info frame:
        // if the array already contains this kind of frame, TLM/Sensor info frames are replaced directly,
        // otherwise the advertised content is compared: same content is dropped, different content is added.
        guard let tempModel = parseBeaconDatas(beacon) else {
            return
        }
        tempModel.advertiseData = beacon.advertiseData
        tempModel.frameIndex = fetchFrameIndex(tempModel)
        for model in exsitModel.advertiseList {
            if type(of: tempModel) == type(of: model),
               let tempCellModel = model as? MKNNBNanoBeaconInfoCellModel,
               let nanoBeacon = beacon as? MKNNBNanoBeaconInfoBeacon {
                // NanoBeacon info frame
                let newModel = MKNNBNanoBeaconInfoCellModel()
                newModel.temperature = nanoBeacon.temperature
                newModel.lastBtnStatus = nanoBeacon.btnAlarmStatus
                newModel.lastCutoffStatus = nanoBeacon.cutoffStatus
                newModel.cutOffTrigger = ((nanoBeacon.cutoffStatus | tempCellModel.lastCutoffStatus) == 1)
                newModel.buttonTrigger = ((nanoBeacon.btnAlarmStatus & tempCellModel.lastBtnStatus) == 0)
                newModel.runningTime = nanoBeacon.secCnt
                newModel.index = tempCellModel.index
                if exsitModel.advertiseList.indices.contains(tempCellModel.index) {
                    exsitModel.advertiseList[tempCellModel.index] = newModel
                }
                return
            }
            if let newData = tempModel.advertiseData,
               let oldData = model.advertiseData,
               oldData == newData {
                // If the advertised content is the same, drop the data directly.
                return
            }
            if type(of: tempModel) == type(of: model),
               model is MKSwiftBXScanTLMCellModel {
                // TLM needs to be replaced.
                tempModel.index = model.index
                if exsitModel.advertiseList.indices.contains(model.index) {
                    exsitModel.advertiseList[model.index] = tempModel
                }
                return
            }
        }
        // If the array does not contain this kind of frame, add it directly.
        exsitModel.advertiseList.append(tempModel)
        tempModel.index = exsitModel.advertiseList.count - 1
        let sortedArray = exsitModel.advertiseList.sorted { $0.frameIndex < $1.frameIndex }
        exsitModel.advertiseList.removeAll()
        for (index, model) in sortedArray.enumerated() {
            model.index = index
            exsitModel.advertiseList.append(model)
        }
    }

    @MainActor
    public static func loadCellWithTableView(_ tableView: UITableView,
                                             dataModel: MKSwiftBXScanBaseModel) -> UITableViewCell {
        if let model = dataModel as? MKSwiftBXScanUIDCellModel {
            // UID
            let cell = MKSwiftBXScanUIDCell.initCell(with: tableView)
            cell.dataModel = model
            return cell
        }
        if let model = dataModel as? MKSwiftBXScanURLCellModel {
            // URL
            let cell = MKSwiftBXScanURLCell.initCell(with: tableView)
            cell.dataModel = model
            return cell
        }
        if let model = dataModel as? MKSwiftBXScanTLMCellModel {
            // TLM
            let cell = MKSwiftBXScanTLMCell.initCell(with: tableView)
            cell.dataModel = model
            return cell
        }
        if let model = dataModel as? MKScanSensorInfoCellModel {
            // Sensor
            let cell = MKScanSensorInfoCell.initCellWithTableView(tableView)
            cell.dataModel = model
            return cell
        }
        if let model = dataModel as? MKNNBNanoBeaconInfoCellModel {
            // NanoBeacon Info
            let cell = MKNNBNanoBeaconInfoCell.initCellWithTableView(tableView)
            cell.dataModel = model
            return cell
        }
        return UITableViewCell(style: .default, reuseIdentifier: "MKNNBScanPageAdopterIdenty")
    }

    @MainActor
    public static func loadCellHeightWithDataModel(_ dataModel: MKSwiftBXScanBaseModel) -> CGFloat {
        if dataModel is MKSwiftBXScanUIDCellModel {
            // UID
            return 85
        }
        if dataModel is MKSwiftBXScanURLCellModel {
            // URL
            return 70
        }
        if dataModel is MKSwiftBXScanTLMCellModel {
            // TLM
            return 110
        }
        if dataModel is MKScanSensorInfoCellModel {
            // Sensor
            return 60
        }
        if dataModel is MKNNBNanoBeaconInfoCellModel {
            // NanoBeacon Info
            return 150
        }
        return 0
    }

    /// Sort index of the model inside the advertising array of the device info frame:
    /// 0 UID, 1 URL, 2 TLM, 3 Sensor, 4 NanoBeacon Info, otherwise 5.
    public static func fetchFrameIndex(_ dataModel: MKSwiftBXScanBaseModel) -> Int {
        if dataModel is MKSwiftBXScanUIDCellModel {
            // UID
            return 0
        }
        if dataModel is MKSwiftBXScanURLCellModel {
            // URL
            return 1
        }
        if dataModel is MKSwiftBXScanTLMCellModel {
            // TLM
            return 2
        }
        if dataModel is MKScanSensorInfoCellModel {
            // Sensor
            return 3
        }
        if dataModel is MKNNBNanoBeaconInfoCellModel {
            // NanoBeacon Info
            return 4
        }
        return 5
    }
}
