import UIKit
import SnapKit
import MKBaseSwiftModule
import MKSwiftCustomUI

public protocol MKNNBScanSearchButtonDelegate: AnyObject {
    /// Search button click event
    func nnb_scanSearchButtonMethod()

    /// Clear button click event on the right of the search button
    func nnb_scanSearchButtonClearMethod()
}

public final class MKNNBScanSearchButtonModel {
    /// Displayed title
    public var placeholder: String?
    /// Displayed search condition
    public var searchCondition: String?
    /// Filtered RSSI value
    public var searchRssi: Int = 0
    /// The minimum filtered RSSI value, when searchRssi == minSearchRssi the searchRssi condition is not displayed
    public var minSearchRssi: Int = 0

    public init() {}
}

public final class MKNNBScanSearchButton: UIControl {
    public weak var delegate: MKNNBScanSearchButtonDelegate?

    public var dataModel: MKNNBScanSearchButtonModel? {
        didSet { updateContent() }
    }

    // MARK: - Life Cycle

    public override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .white
        layer.masksToBounds = true
        layer.cornerRadius = 4
        addSubview(searchIcon)
        addSubview(titleLabel)
        addSubview(searchLabel)
        addSubview(clearButton)
        addTarget(self, action: #selector(searchButtonPressed), for: .touchUpInside)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public override func layoutSubviews() {
        super.layoutSubviews()
        searchIcon.snp.makeConstraints { make in
            make.left.equalTo(10)
            make.width.equalTo(22)
            make.centerY.equalToSuperview()
            make.height.equalTo(22)
        }
        titleLabel.snp.makeConstraints { make in
            make.left.equalTo(searchIcon.snp.right).offset(10)
            make.right.equalTo(-10)
            make.centerY.equalToSuperview()
            make.height.equalTo(MKFont.font(15).lineHeight)
        }
        searchLabel.snp.makeConstraints { make in
            make.left.equalTo(10)
            make.right.equalTo(clearButton.snp.left).offset(-10)
            make.centerY.equalToSuperview()
            make.height.equalTo(MKFont.font(15).lineHeight)
        }
        clearButton.snp.makeConstraints { make in
            make.right.equalTo(0)
            make.width.equalTo(45)
            make.centerY.equalToSuperview()
            make.height.equalToSuperview()
        }
    }

    // MARK: - Private Method

    @objc private func clearButtonPressed() {
        titleLabel.isHidden = false
        searchIcon.isHidden = false
        searchLabel.isHidden = true
        clearButton.isHidden = true
        delegate?.nnb_scanSearchButtonClearMethod()
    }

    @objc private func searchButtonPressed() {
        delegate?.nnb_scanSearchButtonMethod()
    }

    // MARK: - Setting

    private func updateContent() {
        guard let model = dataModel else { return }
        titleLabel.text = (model.placeholder?.isEmpty == false) ? model.placeholder : "Edit Filter"
        var conditions: [String] = []
        if let searchCondition = model.searchCondition, !searchCondition.isEmpty {
            conditions.append(searchCondition)
        }
        if model.searchRssi > model.minSearchRssi {
            let rssiValue = "\(model.searchRssi)dBm"
            conditions.append(rssiValue)
        }
        if conditions.isEmpty {
            titleLabel.isHidden = false
            searchIcon.isHidden = false
            searchLabel.isHidden = true
            clearButton.isHidden = true
            return
        }
        titleLabel.isHidden = true
        searchIcon.isHidden = true
        searchLabel.isHidden = false
        clearButton.isHidden = false
        var title = ""
        for string in conditions {
            title += ";\(string)"
        }
        searchLabel.text = String(title.dropFirst())
    }

    // MARK: - UI Components

    /// Search icon
    private lazy var searchIcon: UIImageView = {
        let imageView = UIImageView()
        imageView.image = nnbImage("nnb_searchGrayIcon.png")
        return imageView
    }()

    /// Button title
    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.textColor = MKColor.rgb(220, 220, 220)
        label.textAlignment = .left
        label.font = MKFont.font(15)
        label.text = "Edit Filter"
        return label
    }()

    /// Search condition
    private lazy var searchLabel: UILabel = {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.textAlignment = .left
        label.font = MKFont.font(15)
        label.isHidden = true
        return label
    }()

    /// Clear search condition
    private lazy var clearButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setImage(nnbImage("nnb_clearButtonIcon.png"), for: .normal)
        button.addTarget(self, action: #selector(clearButtonPressed), for: .touchUpInside)
        button.isHidden = true
        return button
    }()
}
