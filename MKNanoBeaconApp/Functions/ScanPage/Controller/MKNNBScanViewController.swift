import UIKit
@preconcurrency import CoreBluetooth
import SnapKit
import MKBaseSwiftModule
import MKSwiftCustomUI
import MKSwiftBleModule

public final class MKNNBScanViewController: MKSwiftBaseViewController {
    private let searchButtonHeight: CGFloat = 40
    private let headerViewHeight: CGFloat = 90
    private let refreshInterval: TimeInterval = 0.5

    private var dataList: [MKNNBScanInfoCellModel] = []

    private lazy var buttonModel: MKNNBScanSearchButtonModel = {
        let model = MKNNBScanSearchButtonModel()
        model.placeholder = "Edit Filter"
        model.minSearchRssi = -100
        model.searchRssi = -100
        return model
    }()

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.backgroundColor = .white
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private lazy var searchButton: MKNNBScanSearchButton = {
        let button = MKNNBScanSearchButton()
        button.delegate = self
        return button
    }()

    private lazy var refreshIcon: UIImageView = {
        let imageView = UIImageView()
        imageView.image = nnbImage("nnb_scan_refreshIcon.png")
        return imageView
    }()

    private lazy var refreshButton: UIButton = {
        let button = UIButton(type: .custom)
        button.addTarget(self, action: #selector(refreshButtonPressed), for: .touchUpInside)
        return button
    }()

    nonisolated(unsafe) private var observerRef: CFRunLoopObserver?
    /// The list cannot be refreshed immediately when a new device is scanned, reduce the refresh frequency.
    private var isNeedRefresh = false

    deinit {
        NSLog("MKNNBScanViewController销毁")
        NotificationCenter.default.removeObserver(self)
        // Removes the runloop observer
        if let observerRef = observerRef {
            CFRunLoopRemoveObserver(CFRunLoopGetCurrent(), observerRef, .commonModes)
        }
        MKNNBCentralManager.shared.stopScan()
        MKNNBCentralManager.removeFromCentralList()
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        startRefresh()
    }

    // MARK: - Super method

    public override func rightButtonMethod() {
        navigationController?.pushViewController(MKNNBAboutController(), animated: true)
    }

    // MARK: - Event method

    @objc private func refreshButtonPressed() {
        if MKNNBCentralManager.shared.centralStatus() != .enable {
            view.showCentralToast("The current system of bluetooth is not available!")
            return
        }
        refreshButton.isSelected.toggle()
        refreshIcon.layer.removeAnimation(forKey: "mk_refreshAnimationKey")
        if !refreshButton.isSelected {
            // Stop scanning
            MKNNBCentralManager.shared.stopScan()
            return
        }
        dataList.removeAll()
        tableView.reloadData()
        // Refresh the device count in the top bar
        defaultTitle = "DEVICE(\(dataList.count))"
        let animation = CABasicAnimation(keyPath: "transform.rotation.z")
        animation.duration = 2
        animation.fromValue = 0
        animation.toValue = 2 * Double.pi
        animation.autoreverses = false
        animation.repeatCount = .greatestFiniteMagnitude
        animation.isRemovedOnCompletion = false
        refreshIcon.layer.add(animation, forKey: "mk_refreshAnimationKey")
        MKNNBCentralManager.shared.startScan()
    }

    // MARK: - Notice method

    @objc private func showCentralStatus() {
        if MKNNBCentralManager.shared.centralStatus() != .enable {
            let msg = "The current system of bluetooth is not available!"
            let cancelAction = MKSwiftAlertViewAction(title: "OK", handler: {
            })
            let alertView = MKSwiftAlertView()
            alertView.addAction(cancelAction)
            alertView.showAlert(title: "Dismiss", message: msg, notificationName: nil)
            return
        }
        refreshButtonPressed()
    }

    // MARK: - Refresh

    @objc private func startScanDevice() {
        refreshButton.isSelected = false
        refreshButtonPressed()
    }

    private func needRefreshList() {
        // Mark the list as needing refresh
        isNeedRefresh = true
        // Wake up the runloop
        CFRunLoopWakeUp(CFRunLoopGetMain())
    }

    private func runloopObserver() {
        var timeInterval = Date().timeIntervalSince1970
        observerRef = CFRunLoopObserverCreateWithHandler(
            kCFAllocatorDefault,
            CFRunLoopActivity.allActivities.rawValue,
            true,
            0
        ) { [weak self] _, activity in
            guard let self = self, activity == .beforeWaiting else { return }
            // Refresh the list when the runloop is idle, but the refresh frequency must be limited
            let currentInterval = Date().timeIntervalSince1970
            if currentInterval - timeInterval < self.refreshInterval {
                return
            }
            timeInterval = currentInterval
            if self.isNeedRefresh {
                self.tableView.reloadData()
                self.defaultTitle = "DEVICE(\(self.dataList.count))"
                self.isNeedRefresh = false
            }
        }
        if let observerRef = observerRef {
            CFRunLoopAddObserver(CFRunLoopGetCurrent(), observerRef, .commonModes)
        }
    }

    private func updateDataWithBeacon(_ beacon: MKNNBBaseBeacon) {
        if beacon.frameType == .unknown {
            return
        }
        if let searchCondition = buttonModel.searchCondition, !searchCondition.isEmpty {
            // If filtering is enabled, first check whether the device Tag ID/MAC needs to be filtered
            if beacon.rssi.intValue >= buttonModel.searchRssi {
                filterBeaconWithSearchName(beacon)
            }
            return
        }
        if buttonModel.searchRssi > buttonModel.minSearchRssi {
            // RSSI filtering is enabled
            if beacon.rssi.intValue >= buttonModel.searchRssi {
                processBeacon(beacon)
            }
            return
        }
        processBeacon(beacon)
    }

    /// Filter devices by Tag ID/MAC, at this time RSSI filtering is always enabled.
    private func filterBeaconWithSearchName(_ beacon: MKNNBBaseBeacon) {
        let searchCondition = buttonModel.searchCondition ?? ""
        if beacon.frameType == .sensorInfo, let tempBeacon = beacon as? MKNNBSensorInfoBeacon {
            // Sensor info frame
            if tempBeacon.tagID.uppercased().contains(searchCondition.uppercased()) {
                processBeacon(beacon)
            }
            return
        }
        if beacon.frameType == .nanoBeaconInfo, let tempBeacon = beacon as? MKNNBNanoBeaconInfoBeacon {
            // NanoBeacon info frame
            if tempBeacon.macAddress.uppercased().contains(searchCondition.uppercased()) {
                processBeacon(beacon)
            }
            return
        }
        // If it is not a device info frame, check whether the corresponding device info frame exists
        // in the current data source: if not, drop it directly, otherwise add it.
        let identy = beacon.peripheral?.identifier.uuidString ?? ""
        let array = dataList.filter { $0.identifier == identy }
        guard !array.isEmpty else { return }
        MKNNBScanPageAdopter.updateInfoCellModel(array[0], beaconData: beacon)
        needRefreshList()
    }

    private func processBeacon(_ beacon: MKNNBBaseBeacon) {
        // Check whether the device already exists in the data source
        let identy = beacon.peripheral?.identifier.uuidString ?? ""
        if let existModel = dataList.first(where: { $0.identifier == identy }) {
            // If it already exists: device info frame and TLM frame are replaced directly, other frames
            // are compared by content and added into the advertising array of the device info model.
            MKNNBScanPageAdopter.updateInfoCellModel(existModel, beaconData: beacon)
            needRefreshList()
            return
        }
        // It does not exist, add it into the dataList
        let deviceModel = MKNNBScanPageAdopter.parseBaseBeaconToInfoModel(beacon)
        dataList.append(deviceModel)
        needRefreshList()
    }

    // MARK: -

    private func startRefresh() {
        searchButton.dataModel = buttonModel
        runloopObserver()
        MKNNBCentralManager.shared.delegate = self
        perform(#selector(showCentralStatus), with: nil, afterDelay: 0.5)
    }

    // MARK: - UI

    private func loadSubViews() {
        view.backgroundColor = MKColor.rgb(237, 243, 250)
        leftButton.isHidden = true
        rightButton.setImage(nnbImage("nnb_scanRightAboutIcon.png"), for: .normal)
        defaultTitle = "DEVICE(0)"

        let topView = UIView()
        topView.backgroundColor = MKColor.rgb(237, 243, 250)
        view.addSubview(topView)
        topView.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.height.equalTo(searchButtonHeight + 2 * 15)
        }

        refreshButton.addSubview(refreshIcon)
        topView.addSubview(refreshButton)
        refreshIcon.snp.makeConstraints { make in
            make.centerX.equalTo(refreshButton)
            make.centerY.equalTo(refreshButton)
            make.width.height.equalTo(22)
        }
        refreshButton.snp.makeConstraints { make in
            make.right.equalTo(-15)
            make.width.equalTo(40)
            make.top.equalTo(15)
            make.height.equalTo(40)
        }

        topView.addSubview(searchButton)
        searchButton.snp.makeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(refreshButton.snp.left).offset(-10)
            make.top.equalTo(15)
            make.height.equalTo(searchButtonHeight)
        }

        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.equalTo(10)
            make.right.equalTo(-10)
            make.top.equalTo(topView.snp.bottom)
            make.bottom.equalTo(view).offset(-(MKLayout.safeAreaBottom + 5))
        }
    }
}

extension MKNNBScanViewController: UITableViewDataSource {
    public func numberOfSections(in tableView: UITableView) -> Int {
        dataList.count
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        let model = dataList[section]
        return model.advertiseList.count + 1
    }

    public func tableView(_ tableView: UITableView,
                          cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.row == 0 {
            // The first row is always the device info frame
            let cell = MKNNBScanInfoCell.initCellWithTableView(tableView)
            cell.dataModel = dataList[indexPath.section]
            return cell
        }
        let model = dataList[indexPath.section]
        return MKNNBScanPageAdopter.loadCellWithTableView(tableView,
                                                         dataModel: model.advertiseList[indexPath.row - 1])
    }
}

extension MKNNBScanViewController: UITableViewDelegate {
    public func tableView(_ tableView: UITableView,
                          heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.row == 0 {
            return headerViewHeight
        }
        let model = dataList[indexPath.section]
        return MKNNBScanPageAdopter.loadCellHeightWithDataModel(model.advertiseList[indexPath.row - 1])
    }

    public func tableView(_ tableView: UITableView,
                          heightForHeaderInSection section: Int) -> CGFloat {
        if section == 0 {
            return 0
        }
        return 5
    }

    public func tableView(_ tableView: UITableView,
                          viewForHeaderInSection section: Int) -> UIView? {
        let headerView = MKSwiftTableSectionLineHeader.dequeueHeader(with: tableView)
        let sectionData = MKSwiftTableSectionLineHeaderModel()
        sectionData.contentColor = MKColor.rgb(237, 243, 250)
        headerView.headerModel = sectionData
        return headerView
    }
}

extension MKNNBScanViewController: @MainActor MKNNBScanSearchButtonDelegate {
    public func nnb_scanSearchButtonMethod() {
        MKNNBScanFilterView.showSearchCondition(
            buttonModel.searchCondition,
            rssi: buttonModel.searchRssi,
            searchBlock: { [weak self] searchCondition, searchRssi in
                guard let self = self else { return }
                self.buttonModel.searchRssi = searchRssi
                self.buttonModel.searchCondition = searchCondition
                self.searchButton.dataModel = self.buttonModel

                self.refreshButton.isSelected = false
                self.refreshButtonPressed()
            }
        )
    }

    public func nnb_scanSearchButtonClearMethod() {
        buttonModel.searchRssi = -100
        buttonModel.searchCondition = ""
        refreshButton.isSelected = false
        refreshButtonPressed()
    }
}

extension MKNNBScanViewController: @MainActor MKNNBCentralManagerScanDelegate {
    public func mk_nnb_receiveBeacon(_ beaconList: [MKNNBBaseBeacon]) {
        for beacon in beaconList {
            updateDataWithBeacon(beacon)
        }
    }

    public func mk_nnb_stopScan() {
        // If the top left corner is animating, stop the animation
        if refreshButton.isSelected {
            refreshIcon.layer.removeAnimation(forKey: "mk_refreshAnimationKey")
            refreshButton.isSelected = false
        }
    }
}
