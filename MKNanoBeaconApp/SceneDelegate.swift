import UIKit

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?
    private var launchView: UIView?

    func scene(_ scene: UIScene,
               willConnectTo session: UISceneSession,
               options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = scene as? UIWindowScene else {
            return
        }

        let window = UIWindow(windowScene: windowScene)
        window.backgroundColor = .white

        let vc = MKNNBScanViewController()
        let nav = UINavigationController(rootViewController: vc)
        window.rootViewController = nav
        self.window = window
        window.makeKeyAndVisible()

        addLaunchScreen()
    }

    func sceneDidDisconnect(_ scene: UIScene) {}

    func sceneDidBecomeActive(_ scene: UIScene) {}

    func sceneWillResignActive(_ scene: UIScene) {}

    func sceneWillEnterForeground(_ scene: UIScene) {}

    func sceneDidEnterBackground(_ scene: UIScene) {}

    private func addLaunchScreen() {
        let viewController = UIStoryboard(name: "LaunchScreen", bundle: nil)
            .instantiateViewController(withIdentifier: "LaunchImageBoard")
        launchView = viewController.view
        guard let launchView else {
            return
        }
        window?.addSubview(launchView)
        window?.bringSubviewToFront(launchView)

        perform(#selector(launchViewRemoved), with: nil, afterDelay: 1)
    }

    @objc private func launchViewRemoved() {
        guard let launchView, launchView.superview != nil else {
            return
        }
        UIView.animate(withDuration: 0.5) {
            launchView.alpha = 0
            launchView.transform = CGAffineTransform(scaleX: 1.2, y: 1.2)
        } completion: { _ in
            launchView.removeFromSuperview()
            self.launchView = nil
        }
    }
}
