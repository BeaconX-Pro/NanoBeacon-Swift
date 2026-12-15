import UIKit
import SnapKit
import MKBaseSwiftModule
import MKSwiftCustomUI

public final class MKNNBAboutController: MKSwiftBaseViewController {
    private lazy var aboutIcon: UIImageView = {
        let imageView = UIImageView()
        imageView.image = nnbImage("nnb_aboutIcon.png")
        return imageView
    }()

    private lazy var appNameLabel: UILabel = {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.textAlignment = .center
        label.font = MKFont.font(20)
        label.text = "MOKO NanoBeacon"
        return label
    }()

    private lazy var versionLabel: UILabel = {
        let label = UILabel()
        label.textColor = MKColor.rgb(189, 189, 189)
        label.textAlignment = .center
        label.font = MKFont.font(16)
        label.text = "Version: V1.0.0"
        return label
    }()

    private lazy var companyNameLabel: UILabel = {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.textAlignment = .center
        label.font = MKFont.font(16)
        label.text = "MOKO TECHNOLOGY LTD."
        return label
    }()

    private lazy var companyNetLabel: UILabel = {
        let label = UILabel()
        label.textAlignment = .center
        label.textColor = MKColor.navBar
        label.font = MKFont.font(16)
        label.text = "www.mokoblue.com"
        label.isUserInteractionEnabled = true
        label.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(openWebBrowser)))
        let lineView = UIView()
        lineView.backgroundColor = MKColor.rgb(3, 191, 234)
        label.addSubview(lineView)
        lineView.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.width.equalTo(155)
            make.bottom.equalToSuperview()
            make.height.equalTo(0.5)
        }
        return label
    }()

    private lazy var bottomIcon: UIImageView = {
        let imageView = UIImageView()
        imageView.isUserInteractionEnabled = true
        return imageView
    }()

    deinit {
        NSLog("MKNNBAboutController销毁")
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
    }

    // MARK: - Event method

    @objc private func openWebBrowser() {
        guard let url = URL(string: "https://www.mokoblue.com") else { return }
        UIApplication.shared.open(url, options: [:], completionHandler: nil)
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "ABOUT"
        rightButton.isHidden = true
        view.addSubview(aboutIcon)
        view.addSubview(appNameLabel)
        view.addSubview(versionLabel)
        view.addSubview(bottomIcon)
        view.addSubview(companyNameLabel)
        view.addSubview(companyNetLabel)
        aboutIcon.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.width.equalTo(110)
            make.top.equalTo(view).offset(MKLayout.topBarHeight + 40)
            make.height.equalTo(110)
        }
        appNameLabel.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalTo(aboutIcon.snp.bottom).offset(17)
            make.height.equalTo(MKFont.font(20).lineHeight)
        }
        versionLabel.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalTo(appNameLabel.snp.bottom).offset(17)
            make.height.equalTo(MKFont.font(16).lineHeight)
        }
        companyNetLabel.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.bottom.equalTo(-60)
            make.height.equalTo(MKFont.font(16).lineHeight)
        }
        companyNameLabel.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.bottom.equalTo(companyNetLabel.snp.top).offset(-17)
            make.height.equalTo(MKFont.font(17).lineHeight)
        }
    }
}
