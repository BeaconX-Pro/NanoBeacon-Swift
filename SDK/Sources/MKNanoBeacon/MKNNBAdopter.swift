import Foundation
@preconcurrency import CoreBluetooth
import MKSwiftBleModule

public enum MKNNBAdopter {
    // MARK: - Validation

    public static func isPassword(_ password: String?) -> Bool {
        guard let password, MKValidator.isValidString(password), password.count <= 16 else {
            return false
        }
        return true
    }

    static func checkUrl(_ url: String) -> Bool {
        let regex = "[a-zA-z]+://[^\\s]*"
        let urlTest = NSPredicate(format: "SELF MATCHES %@", regex)
        return urlTest.evaluate(with: url)
    }

    public static func isNameSpace(_ nameSpace: String?) -> Bool {
        let regex = "^[a-fA-F0-9]{20}$$"
        let nameSpacePre = NSPredicate(format: "SELF MATCHES %@", regex)
        return nameSpacePre.evaluate(with: nameSpace ?? "")
    }

    public static func isInstanceID(_ instanceID: String?) -> Bool {
        let regex = "^[a-fA-F0-9]{12}$$"
        let instanceIDPre = NSPredicate(format: "SELF MATCHES %@", regex)
        return instanceIDPre.evaluate(with: instanceID ?? "")
    }

    public static func checkUrlContent(_ urlContent: String?) -> Bool {
        guard let urlContent, MKValidator.isValidString(urlContent) else {
            return false
        }
        let contentList = [
            ".com/", ".org/", ".edu/", ".net/", ".info/", ".biz/", ".gov/",
            ".com", ".org", ".edu", ".net", ".info", ".biz", ".gov"
        ]
        return !contentList.contains(urlContent)
    }

    // MARK: - URL

    public static func getUrlscheme(_ hexChar: CChar) -> String {
        switch hexChar {
        case 0x00:
            return "http://www."
        case 0x01:
            return "https://www."
        case 0x02:
            return "http://"
        case 0x03:
            return "https://"
        default:
            return ""
        }
    }

    public static func getEncodedString(_ hexChar: CChar) -> String {
        switch hexChar {
        case 0x00:
            return ".com/"
        case 0x01:
            return ".org/"
        case 0x02:
            return ".edu/"
        case 0x03:
            return ".net/"
        case 0x04:
            return ".info/"
        case 0x05:
            return ".biz/"
        case 0x06:
            return ".gov/"
        case 0x07:
            return ".com"
        case 0x08:
            return ".org"
        case 0x09:
            return ".edu"
        case 0x0a:
            return ".net"
        case 0x0b:
            return ".info"
        case 0x0c:
            return ".biz"
        case 0x0d:
            return ".gov"
        default:
            return String(format: "%c", hexChar)
        }
    }
}
