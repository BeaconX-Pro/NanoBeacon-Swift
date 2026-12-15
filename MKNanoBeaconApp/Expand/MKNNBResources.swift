import UIKit

@MainActor
func nnbImage(_ name: String) -> UIImage? {
    #if SWIFT_PACKAGE
    UIImage(named: name, in: .module, compatibleWith: nil)
    #else
    UIImage(named: name, in: .main, compatibleWith: nil)
    #endif
}
