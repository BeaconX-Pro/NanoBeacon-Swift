import UIKit
import SnapKit
import MKBaseSwiftModule
import MKSwiftCustomUI

public final class MKNNBScanInfoCell: MKSwiftBaseCell {
    public var dataModel: MKNNBScanInfoCellModel? {
        didSet { updateContent() }
    }

    private let offsetX: CGFloat = 15
    private let rssiIconWidth: CGFloat = 22
    private let rssiIconHeight: CGFloat = 11
    private let batteryIconWidth: CGFloat = 25
    private let batteryIconHeight: CGFloat = 25

    // MARK: - Public Method

    public class func initCellWithTableView(_ tableView: UITableView) -> MKNNBScanInfoCell {
        let identifier = "MKNNBScanInfoCellIdenty"
        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKNNBScanInfoCell {
            return cell
        }
        return MKNNBScanInfoCell(style: .default, reuseIdentifier: identifier)
    }

    // MARK: - Initialization

    public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(topBackView)
        contentView.addSubview(centerBackView)
        contentView.addSubview(bottomBackView)

        topBackView.addSubview(rssiIcon)
        topBackView.addSubview(rssiLabel)
        topBackView.addSubview(deviceNameLabel)

        centerBackView.addSubview(batteryIcon)
        centerBackView.addSubview(macLabel)

        bottomBackView.addSubview(batteryLabel)
        bottomBackView.addSubview(tagIDLabel)
        bottomBackView.addSubview(timeLabel)

        layer.masksToBounds = true
        layer.cornerRadius = 4
    }

    // MARK: - Layout

    public override func layoutSubviews() {
        super.layoutSubviews()
        topBackView.snp.remakeConstraints { make in
            make.left.right.top.equalToSuperview()
            make.height.equalTo(40)
        }
        rssiIcon.snp.remakeConstraints { make in
            make.left.equalTo(20)
            make.top.equalTo(10)
            make.width.equalTo(rssiIconWidth)
            make.height.equalTo(rssiIconHeight)
        }
        rssiLabel.snp.remakeConstraints { make in
            make.centerX.equalTo(rssiIcon)
            make.width.equalTo(40)
            make.top.equalTo(rssiIcon.snp.bottom).offset(5)
            make.height.equalTo(MKFont.font(10).lineHeight)
        }
        deviceNameLabel.snp.remakeConstraints { make in
            make.left.equalTo(rssiIcon.snp.right).offset(20)
            make.centerY.equalTo(rssiIcon)
            make.right.equalTo(-15)
            make.height.equalTo(MKFont.font(15).lineHeight)
        }

        centerBackView.snp.remakeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalTo(topBackView.snp.bottom)
            make.height.equalTo(batteryIconHeight)
        }
        batteryIcon.snp.remakeConstraints { make in
            make.left.equalTo(offsetX)
            make.width.equalTo(batteryIconWidth)
            make.centerY.equalTo(centerBackView)
            make.height.equalTo(batteryIconHeight)
        }
        macLabel.snp.remakeConstraints { make in
            make.left.equalTo(deviceNameLabel)
            make.right.equalTo(timeLabel.snp.left).offset(-5)
            make.centerY.equalTo(centerBackView)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }

        bottomBackView.snp.remakeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalTo(centerBackView.snp.bottom)
            make.bottom.equalTo(0)
        }
        batteryLabel.snp.remakeConstraints { make in
            make.centerX.equalTo(batteryIcon)
            make.width.equalTo(45)
            make.top.equalTo(3)
            make.height.equalTo(MKFont.font(15).lineHeight)
        }
        tagIDLabel.snp.remakeConstraints { make in
            make.left.equalTo(macLabel)
            make.right.equalTo(timeLabel.snp.left).offset(-10)
            make.centerY.equalTo(batteryLabel)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }
        timeLabel.snp.remakeConstraints { make in
            make.right.equalTo(-15)
            make.width.equalTo(70)
            make.centerY.equalTo(batteryLabel)
            make.height.equalTo(MKFont.font(10).lineHeight)
        }
    }

    // MARK: - Setter

    private func updateContent() {
        guard let model = dataModel else { return }
        deviceNameLabel.text = model.deviceName.isEmpty ? "N/A" : model.deviceName
        timeLabel.text = model.displayTime
        rssiLabel.text = model.rssi + "dBm"
        let mac = model.macAddress.isEmpty ? "N/A" : model.macAddress
        macLabel.text = "MAC: " + mac
        batteryLabel.text = model.battery.isEmpty ? "N/A" : model.battery + "mV"
        let tagID = model.tagID.isEmpty ? "N/A" : model.tagID
        tagIDLabel.text = "Tag ID:\(tagID)"
        setNeedsLayout()
    }

    // MARK: - Private Method

    private func createLabel(font: UIFont) -> UILabel {
        let label = UILabel()
        label.textColor = MKColor.rgb(184, 184, 184)
        label.textAlignment = .left
        label.font = font
        return label
    }

    // MARK: - UI Components

    /// Signal icon
    private lazy var rssiIcon: UIImageView = {
        let imageView = UIImageView()
        imageView.image = nnbImage("nnb_signalIcon.png")
        return imageView
    }()

    /// Signal strength
    private lazy var rssiLabel: UILabel = {
        let label = createLabel(font: MKFont.font(10))
        label.textAlignment = .center
        return label
    }()

    /// Battery icon
    private lazy var batteryIcon: UIImageView = {
        let imageView = UIImageView()
        imageView.image = nnbImage("nnb_batteryHighest.png")
        return imageView
    }()

    private lazy var batteryLabel: UILabel = {
        let label = createLabel(font: MKFont.font(10))
        label.textAlignment = .center
        return label
    }()

    private lazy var deviceNameLabel: UILabel = {
        let label = createLabel(font: MKFont.font(15))
        label.textColor = MKColor.defaultText
        return label
    }()

    /// mac address
    private lazy var macLabel: UILabel = createLabel(font: MKFont.font(13))

    private lazy var tagIDLabel: UILabel = createLabel(font: MKFont.font(13))

    private lazy var timeLabel: UILabel = {
        let label = createLabel(font: MKFont.font(10))
        label.textAlignment = .center
        return label
    }()

    private lazy var topBackView = UIView()
    private lazy var centerBackView = UIView()
    private lazy var bottomBackView = UIView()
}
