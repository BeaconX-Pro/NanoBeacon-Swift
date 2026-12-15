import UIKit
import ObjectiveC

nonisolated(unsafe) private var nnbInputDodgerStateKey: UInt8 = 0

@MainActor
private final class MKNNBInputDodgerState: NSObject {
    let originalY: CGFloat
    let shiftHeight: CGFloat
    weak var view: UIView?

    init(view: UIView, originalY: CGFloat, shiftHeight: CGFloat) {
        self.view = view
        self.originalY = originalY
        self.shiftHeight = shiftHeight
        super.init()
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillShow(_:)), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHide(_:)), name: UIResponder.keyboardWillHideNotification, object: nil)
    }

    @objc func keyboardWillShow(_ note: Notification) {
        guard let view,
              view.window != nil,
              let responder = view.nnb_currentFirstResponder(),
              let endFrame = note.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { return }
        let responderFrame = responder.convert(responder.bounds, to: nil)
        let overlap = responderFrame.maxY - endFrame.minY + 10
        guard overlap > 0 else { return }
        let translation = min(shiftHeight, overlap)
        let duration = note.userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey] as? Double ?? 0.25
        UIView.animate(withDuration: duration) {
            view.frame.origin.y = self.originalY - translation
        }
    }

    @objc func keyboardWillHide(_ note: Notification) {
        guard let view else { return }
        let duration = note.userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey] as? Double ?? 0.25
        UIView.animate(withDuration: duration) {
            view.frame.origin.y = self.originalY
        }
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }
}

private extension UIView {
    var nnb_inputDodgerState: MKNNBInputDodgerState? {
        get { objc_getAssociatedObject(self, &nnbInputDodgerStateKey) as? MKNNBInputDodgerState }
        set { objc_setAssociatedObject(self, &nnbInputDodgerStateKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC) }
    }
}

extension UIView {
    func nnb_registerInputDodger(originalY: CGFloat, shiftHeight: CGFloat = 50) {
        guard nnb_inputDodgerState == nil else { return }
        nnb_inputDodgerState = MKNNBInputDodgerState(view: self, originalY: originalY, shiftHeight: shiftHeight)
    }

    fileprivate func nnb_currentFirstResponder() -> UIView? {
        if isFirstResponder { return self }
        for subview in subviews {
            if let responder = subview.nnb_currentFirstResponder() { return responder }
        }
        return nil
    }
}
