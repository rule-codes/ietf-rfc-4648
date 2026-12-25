import Binary
public import Foundation
public import IETF_RFC_4648

extension Data {

    public func base64URLEncodedString(padding: IETF.RFC.`4648`.Padding = .included) -> String {
        String.base64.url(self.map(Byte.init(bitPattern:)), padding: padding)
    }

    public init?(base64URLEncoded string: String) {
        var data = Data()
        let fault = IETF.RFC.`4648`.Base64.URL.alphabet.read(string, strictness: .strict, padding: IETF.RFC.`4648`.Padding.Requirement.optional.rule) { bytes in
            bytes.withUnsafeBytes { unsafe data.append(contentsOf: $0) }
        }
        guard fault == nil else { return nil }
        self = data
    }
}

extension Data {

    public func base32EncodedString(padding: IETF.RFC.`4648`.Padding = .included) -> String {
        String.base32(self.map(Byte.init(bitPattern:)), padding: padding)
    }

    public init?(base32Encoded string: String) {
        var data = Data()
        let fault = IETF.RFC.`4648`.Base32.alphabet.read(string, strictness: .strict, padding: IETF.RFC.`4648`.Padding.Requirement.optional.rule) { bytes in
            bytes.withUnsafeBytes { unsafe data.append(contentsOf: $0) }
        }
        guard fault == nil else { return nil }
        self = data
    }
}

extension Data {

    public func base32HexEncodedString(padding: IETF.RFC.`4648`.Padding = .included) -> String {
        String.base32.hex(self.map(Byte.init(bitPattern:)), padding: padding)
    }

    public init?(base32HexEncoded string: String) {
        var data = Data()
        let fault = IETF.RFC.`4648`.Base32.Hex.alphabet.read(string, strictness: .strict, padding: IETF.RFC.`4648`.Padding.Requirement.optional.rule) { bytes in
            bytes.withUnsafeBytes { unsafe data.append(contentsOf: $0) }
        }
        guard fault == nil else { return nil }
        self = data
    }
}

extension Data {

    public func hexEncodedString(`case`: ASCII.Case = .upper) -> String {
        String.hex(self.map(Byte.init(bitPattern:)), case: `case`)
    }

    public init?(hexEncoded string: String) {
        var data = Data()
        let fault = IETF.RFC.`4648`.Base16.alphabet.read(string, strictness: .strict, padding: .absent) { bytes in
            bytes.withUnsafeBytes { unsafe data.append(contentsOf: $0) }
        }
        guard fault == nil else { return nil }
        self = data
    }
}
