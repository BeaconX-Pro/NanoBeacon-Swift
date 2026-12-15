import UIKit
import SnapKit
import MKBaseSwiftModule
import MKSwiftCustomUI
import MKSwiftBeaconXCustomUI

public final class MKScanSensorInfoCellModel: MKSwiftBXScanBaseModel {
    public var temperature = ""

    public override init() {
        super.init()
    }
}

public final class MKScanSensorInfoCell: MKSwiftBaseCell {
    public var dataModel: MKScanSensorInfoCellModel? {
        didSet { updateContent() }
    }

    private let offsetX: CGFloat = 10
    private let offsetY: CGFloat = 10
    private let leftIconWidth: CGFloat = 7
    private let leftIconHeight: CGFloat = 7
    private let msgLabelWidth: CGFloat = 120
    private var msgFont: UIFont { MKFont.font(12) }

    // MARK: - Public Method

    public class func initCellWithTableView(_ tableView: UITableView) -> MKScanSensorInfoCell {
        let identifier = "MKScanSensorInfoCellIdenty"
        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKScanSensorInfoCell {
            return cell
        }
        return MKScanSensorInfoCell(style: .default, reuseIdentifier: identifier)
    }

    // MARK: - Initialization

    public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(leftIcon)
        contentView.addSubview(typeLabel)
        contentView.addSubview(tempLabel)
        contentView.addSubview(tempValueLabel)
    }

    // MARK: - Layout

    public override func layoutSubviews() {
        super.layoutSubviews()
        leftIcon.snp.makeConstraints { make in
            make.left.equalTo(offsetX)
            make.width.equalTo(leftIconWidth)
            make.top.equalTo(offsetY)
            make.height.equalTo(leftIconHeight)
        }
        typeLabel.snp.makeConstraints { make in
            make.left.equalTo(leftIcon.snp.right).offset(5)
            make.right.equalTo(-15)
            make.centerY.equalTo(leftIcon)
            make.height.equalTo(MKFont.font(15).lineHeight)
        }
        tempLabel.snp.makeConstraints { make in
            make.left.equalTo(typeLabel)
            make.width.equalTo(msgLabelWidth)
            make.top.equalTo(typeLabel.snp.bottom).offset(15)
            make.height.equalTo(msgFont.lineHeight)
        }
        tempValueLabel.snp.makeConstraints { make in
            make.left.equalTo(tempLabel.snp.right).offset(10)
            make.right.equalTo(-offsetX)
            make.centerY.equalTo(tempLabel)
            make.height.equalTo(msgFont.lineHeight)
        }
    }

    // MARK: - Setter

    private func updateContent() {
        guard let model = dataModel else { return }
        // In OC the temperature is nil when the sensor frame reports 0xFFFF, so the label stays empty.
        tempValueLabel.text = model.temperature.isEmpty ? nil : model.temperature + "℃"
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

    /// Little blue point
    private lazy var leftIcon: UIImageView = {
        let imageView = UIImageView()
        imageView.image = nnbImage("nnb_littleBluePoint.png")
        return imageView
    }()

    private lazy var typeLabel: UILabel = {
        let label = createLabel(font: MKFont.font(15))
        label.textColor = MKColor.defaultText
        label.text = "Sensor info"
        return label
    }()

    private lazy var tempLabel: UILabel = {
        let label = createLabel(font: msgFont)
        label.text = "Temperature"
        return label
    }()

    private lazy var tempValueLabel: UILabel = createLabel(font: msgFont)
}
