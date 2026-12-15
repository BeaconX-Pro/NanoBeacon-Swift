import UIKit
import MKBaseSwiftModule
import MKSwiftCustomUI

public final class MKNNBScanFilterView: UIView {
    private let offsetX: CGFloat = 10
    private let backViewHeight: CGFloat = 400
    private let signalIconWidth: CGFloat = 17
    private let signalIconHeight: CGFloat = 15

    private let noteMsg1 = "* RSSI filtering is the highest priority filtering condition. BLE Name and MAC Address filtering must first meet the RSSI filtering condition."

    private var searchBlock: ((String?, Int) -> Void)?

    private var backViewWidth: CGFloat {
        MKScreen.width - 2 * offsetX
    }

    private var textFieldWidth: CGFloat {
        backViewWidth - 2 * offsetX
    }

    private var signalIconPostionY: CGFloat {
        10 + 2 * (30 + 10) + 25 + 30
    }

    // MARK: - Life Cycle

    public override init(frame: CGRect) {
        super.init(frame: frame)
        self.frame = MKApp.window?.bounds ?? MKScreen.bounds
        backgroundColor = UIColor(red: 0, green: 0, blue: 0, alpha: 0.1)
        addSubview(backView)

        backView.addSubview(textField)
        backView.addSubview(minRssiLabel)
        backView.addSubview(rssiValueLabel)
        backView.addSubview(signalIcon)
        backView.addSubview(graySignalIcon)
        backView.addSubview(slider)
        backView.addSubview(minLabel)
        backView.addSubview(maxLabel)
        backView.addSubview(noteLabel1)
        backView.addSubview(doneButton)

        addTapAction()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        NSLog("MKNNBScanFilterView销毁")
    }

    // MARK: - Public Method

    @MainActor
    public static func showSearchCondition(_ condition: String?,
                                           rssi: Int,
                                           searchBlock: @escaping (String?, Int) -> Void) {
        let view = MKNNBScanFilterView()
        view.showSearchCondition(condition, rssi: rssi, searchBlock: searchBlock)
    }

    // MARK: - Private Method

    private func showSearchCondition(_ condition: String?,
                                     rssi: Int,
                                     searchBlock: @escaping (String?, Int) -> Void) {
        guard let window = MKApp.window else { return }
        frame = window.bounds
        window.addSubview(self)
        self.searchBlock = searchBlock
        textField.text = condition ?? ""
        slider.value = Float(-100 - rssi)
        rssiValueLabel.text = "\(rssi)dBm"
        UIView.animate(withDuration: 0.25) {
            self.backView.transform = CGAffineTransform(translationX: 0,
                                                        y: self.backViewHeight + MKLayout.topBarHeight)
        } completion: { _ in
            self.textField.becomeFirstResponder()
        }
    }

    @objc private func rssiValueChanged() {
        rssiValueLabel.text = String(format: "%.fdBm", -100 - slider.value)
    }

    @objc private func dismiss() {
        textField.resignFirstResponder()
        UIView.animate(withDuration: 0.25) {
            self.backView.transform = CGAffineTransform(translationX: 0, y: -self.backViewHeight)
        } completion: { _ in
            if self.superview != nil {
                self.removeFromSuperview()
            }
        }
    }

    @objc private func doneButtonPressed() {
        textField.resignFirstResponder()
        UIView.animate(withDuration: 0.25) {
            self.backView.transform = CGAffineTransform(translationX: 0, y: -self.backViewHeight)
        } completion: { _ in
            let value = String(format: "%.f", self.slider.value)
            self.searchBlock?(self.textField.text ?? "", -100 - (Int(value) ?? 0))
            if self.superview != nil {
                self.removeFromSuperview()
            }
        }
    }

    private func addTapAction() {
        let singleTap = UITapGestureRecognizer(target: self, action: #selector(dismiss))
        singleTap.numberOfTouchesRequired = 1
        singleTap.numberOfTapsRequired = 1
        singleTap.delegate = self
        addGestureRecognizer(singleTap)
    }

    // MARK: - UI Components

    private lazy var backView: UIView = {
        let view = UIView(frame: CGRect(x: offsetX,
                                        y: -backViewHeight,
                                        width: backViewWidth,
                                        height: backViewHeight))
        view.backgroundColor = .white
        return view
    }()

    private lazy var textField: MKSwiftTextField = {
        let textField = MKSwiftTextField(textFieldType: .normal)
        textField.frame = CGRect(x: offsetX,
                                 y: 10,
                                 width: textFieldWidth,
                                 height: 30)
        textField.maxLength = 20
        textField.textColor = MKColor.defaultText
        textField.borderStyle = .none
        textField.font = MKFont.font(13)
        textField.placeholder = "Mac address or Tag ID"
        textField.clearButtonMode = .whileEditing
        textField.layer.masksToBounds = true
        textField.layer.borderColor = MKColor.navBar.cgColor
        textField.layer.borderWidth = 0.5
        textField.layer.cornerRadius = 4
        return textField
    }()

    private lazy var minRssiLabel: UILabel = {
        let label = UILabel(frame: CGRect(x: offsetX, y: 10 + 2 * (30 + 10), width: 100, height: 25))
        label.textColor = MKColor.defaultText
        label.textAlignment = .left
        label.font = MKFont.font(14)
        label.text = "Min. RSSI"
        return label
    }()

    private lazy var rssiValueLabel: UILabel = {
        let label = UILabel(frame: CGRect(x: offsetX + 100 + 10,
                                          y: 10 + 2 * (30 + 10),
                                          width: textFieldWidth,
                                          height: 25))
        label.textColor = MKColor.defaultText
        label.textAlignment = .left
        label.font = MKFont.font(14)
        label.text = "-100dBm"
        let lineView = UIView(frame: CGRect(x: 0, y: 24.5, width: textFieldWidth, height: 0.5))
        lineView.backgroundColor = MKColor.defaultText
        label.addSubview(lineView)
        return label
    }()

    private lazy var signalIcon: UIImageView = {
        let imageView = UIImageView(frame: CGRect(x: offsetX,
                                                  y: signalIconPostionY,
                                                  width: signalIconWidth,
                                                  height: signalIconHeight))
        imageView.image = nnbImage("nnb_wifiSignalIcon.png")
        return imageView
    }()

    private lazy var slider: MKSwiftSlider = {
        let postionX = offsetX + signalIconWidth + 10
        let slider = MKSwiftSlider()
        slider.frame = CGRect(x: postionX,
                              y: signalIconPostionY,
                              width: backViewWidth - 2 * postionX,
                              height: signalIconHeight)
        slider.maximumValue = 0
        slider.minimumValue = -100
        slider.value = -100
        slider.addTarget(self, action: #selector(rssiValueChanged), for: .valueChanged)
        return slider
    }()

    private lazy var graySignalIcon: UIImageView = {
        let imageView = UIImageView(frame: CGRect(x: backViewWidth - offsetX - signalIconWidth,
                                                  y: signalIconPostionY,
                                                  width: signalIconWidth,
                                                  height: signalIconHeight))
        imageView.image = nnbImage("nnb_wifiGraySignalIcon.png")
        return imageView
    }()

    private lazy var maxLabel: UILabel = {
        let label = UILabel(frame: CGRect(x: offsetX,
                                          y: signalIconPostionY + signalIconHeight + 2,
                                          width: 50,
                                          height: MKFont.font(11).lineHeight))
        label.textColor = MKColor.rgb(15, 131, 255)
        label.textAlignment = .left
        label.font = MKFont.font(11)
        label.text = "0dBm"
        return label
    }()

    private lazy var minLabel: UILabel = {
        let label = UILabel(frame: CGRect(x: backViewWidth - offsetX - 50,
                                          y: signalIconPostionY + signalIconHeight + 2,
                                          width: 50,
                                          height: MKFont.font(11).lineHeight))
        label.textColor = .gray
        label.textAlignment = .left
        label.font = MKFont.font(11)
        label.text = "-100dBm"
        return label
    }()

    private lazy var noteLabel1: UILabel = {
        let label = UILabel()
        label.textColor = .orange
        label.font = MKFont.font(11)
        label.numberOfLines = 0
        label.textAlignment = .left
        label.text = noteMsg1
        let size = noteMsg1.size(withFont: MKFont.font(11),
                                 maxSize: CGSize(width: backViewWidth - 2 * offsetX,
                                                 height: .greatestFiniteMagnitude))
        label.frame = CGRect(x: offsetX,
                             y: signalIconPostionY + signalIconHeight + offsetX + 20,
                             width: backViewWidth - 2 * offsetX,
                             height: size.height)
        return label
    }()

    private lazy var doneButton: UIButton = {
        let button = MKSwiftUIAdaptor.createRoundedButton(title: "Apply",
                                                          target: self,
                                                          action: #selector(doneButtonPressed))
        button.frame = CGRect(x: offsetX,
                              y: backViewHeight - 40 - 45,
                              width: backViewWidth - 2 * offsetX,
                              height: 45)
        return button
    }()
}

extension MKNNBScanFilterView: UIGestureRecognizerDelegate {
    public func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer,
                                  shouldReceive touch: UITouch) -> Bool {
        touch.view == self
    }
}
