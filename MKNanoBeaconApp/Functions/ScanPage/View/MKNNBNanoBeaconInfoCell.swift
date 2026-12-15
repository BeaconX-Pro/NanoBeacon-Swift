import UIKit
import SnapKit
import MKBaseSwiftModule
import MKSwiftCustomUI
import MKSwiftBeaconXCustomUI

public final class MKNNBNanoBeaconInfoCellModel: MKSwiftBXScanBaseModel {
    public var temperature = ""
    public var lastCutoffStatus: Int = 0
    public var lastBtnStatus: Int = 1
    public var cutOffTrigger = false
    public var buttonTrigger = false
    public var runningTime = ""

    public override init() {
        super.init()
        lastCutoffStatus = 0
        lastBtnStatus = 1
    }
}

public final class MKNNBNanoBeaconInfoCell: MKSwiftBaseCell {
    public var dataModel: MKNNBNanoBeaconInfoCellModel? {
        didSet { updateContent() }
    }

    private let offsetX: CGFloat = 10
    private let offsetY: CGFloat = 10
    private let leftIconWidth: CGFloat = 7
    private let leftIconHeight: CGFloat = 7
    private let msgLabelWidth: CGFloat = 120
    private var msgFont: UIFont { MKFont.font(12) }

    // MARK: - Public Method

    public class func initCellWithTableView(_ tableView: UITableView) -> MKNNBNanoBeaconInfoCell {
        let identifier = "MKNNBNanoBeaconInfoCellIdenty"
        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKNNBNanoBeaconInfoCell {
            return cell
        }
        return MKNNBNanoBeaconInfoCell(style: .default, reuseIdentifier: identifier)
    }

    // MARK: - Initialization

    public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(leftIcon)
        contentView.addSubview(typeLabel)
        contentView.addSubview(tempLabel)
        contentView.addSubview(tempValueLabel)
        contentView.addSubview(cutOffLabel)
        contentView.addSubview(cutOffValueLabel)
        contentView.addSubview(buttonLabel)
        contentView.addSubview(buttonValueLabel)
        contentView.addSubview(runLabel)
        contentView.addSubview(runValueLabel)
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
        cutOffLabel.snp.makeConstraints { make in
            make.left.equalTo(typeLabel)
            make.width.equalTo(msgLabelWidth)
            make.top.equalTo(tempLabel.snp.bottom).offset(15)
            make.height.equalTo(msgFont.lineHeight)
        }
        cutOffValueLabel.snp.makeConstraints { make in
            make.left.equalTo(tempLabel.snp.right).offset(10)
            make.right.equalTo(-offsetX)
            make.centerY.equalTo(cutOffLabel)
            make.height.equalTo(msgFont.lineHeight)
        }
        buttonLabel.snp.makeConstraints { make in
            make.left.equalTo(typeLabel)
            make.width.equalTo(msgLabelWidth)
            make.top.equalTo(cutOffLabel.snp.bottom).offset(15)
            make.height.equalTo(msgFont.lineHeight)
        }
        buttonValueLabel.snp.makeConstraints { make in
            make.left.equalTo(tempLabel.snp.right).offset(10)
            make.right.equalTo(-offsetX)
            make.centerY.equalTo(buttonLabel)
            make.height.equalTo(msgFont.lineHeight)
        }
        runLabel.snp.makeConstraints { make in
            make.left.equalTo(typeLabel)
            make.width.equalTo(msgLabelWidth)
            make.top.equalTo(buttonLabel.snp.bottom).offset(15)
            make.height.equalTo(msgFont.lineHeight)
        }
        runValueLabel.snp.makeConstraints { make in
            make.left.equalTo(tempLabel.snp.right).offset(10)
            make.right.equalTo(-offsetX)
            make.centerY.equalTo(runLabel)
            make.height.equalTo(msgFont.lineHeight)
        }
    }

    // MARK: - Setter

    private func updateContent() {
        guard let model = dataModel else { return }
        tempValueLabel.text = model.temperature + "℃"
        cutOffValueLabel.text = model.cutOffTrigger ? "Triggered" : "Normal"
        cutOffValueLabel.textColor = model.cutOffTrigger ? .red : MKColor.rgb(184, 184, 184)
        buttonValueLabel.text = model.buttonTrigger ? "Triggered" : "Normal"
        buttonValueLabel.textColor = model.buttonTrigger ? .red : MKColor.rgb(184, 184, 184)
        runValueLabel.text = getTimeWithSec(Float(model.runningTime) ?? 0)
    }

    // MARK: - Private Method

    private func getTimeWithSec(_ second: Float) -> String {
        var minutes = floor(second / 60)
        let sec = second - minutes * 60
        var hours1 = floor(second / (60 * 60))
        minutes = minutes - hours1 * 60
        let day = floor(hours1 / 24)
        hours1 = hours1 - 24 * day
        let time = "\(Int(day))d\(Int(hours1))h\(Int(minutes))m\(String(format: "%.1f", sec))s"
        return time
    }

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
        label.text = "NanoBeacon info"
        return label
    }()

    private lazy var tempLabel: UILabel = {
        let label = createLabel(font: msgFont)
        label.text = "Temperature"
        return label
    }()

    private lazy var tempValueLabel: UILabel = createLabel(font: msgFont)

    private lazy var cutOffLabel: UILabel = {
        let label = createLabel(font: msgFont)
        label.text = "Cut-off status"
        return label
    }()

    private lazy var cutOffValueLabel: UILabel = createLabel(font: msgFont)

    private lazy var buttonLabel: UILabel = {
        let label = createLabel(font: msgFont)
        label.text = "Button alarm"
        return label
    }()

    private lazy var buttonValueLabel: UILabel = createLabel(font: msgFont)

    private lazy var runLabel: UILabel = {
        let label = createLabel(font: msgFont)
        label.text = "Running time"
        return label
    }()

    private lazy var runValueLabel: UILabel = createLabel(font: msgFont)
}
