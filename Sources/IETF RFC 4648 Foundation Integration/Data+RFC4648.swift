public import Foundation
public import IETF_RFC_4648

extension Data {

    public func base64URLEncodedString(padding: IETF.RFC.`4648`.Padding = .omitted) -> String {
        String.base64.url(self.map(Byte.init(bitPattern:)), padding: padding)
    }

    @available(*, deprecated, message: "rewrite: base64URLEncodedString(padding: $0 ? .included : .omitted)")
    public func base64URLEncodedString(padding: Bool) -> String {
        base64URLEncodedString(padding: padding ? .included : .omitted)
    }

    public init?(base64URLEncoded string: String) {
        guard let bytes = [Byte](base64URLEncoded: string) else { return nil }
        self.init(bytes.map(\.bitPattern))
    }
}

extension Data {

    public func base32EncodedString(padding: IETF.RFC.`4648`.Padding = .included) -> String {
        String.base32(self.map(Byte.init(bitPattern:)), padding: padding)
    }

    @available(*, deprecated, message: "rewrite: base32EncodedString(padding: $0 ? .included : .omitted)")
    public func base32EncodedString(padding: Bool) -> String {
        base32EncodedString(padding: padding ? .included : .omitted)
    }

    public init?(base32Encoded string: String) {
        guard let bytes = [Byte](base32Encoded: string) else { return nil }
        self.init(bytes.map(\.bitPattern))
    }
}

extension Data {

    public func base32HexEncodedString(padding: IETF.RFC.`4648`.Padding = .included) -> String {
        String.base32.hex(self.map(Byte.init(bitPattern:)), padding: padding)
    }

    @available(*, deprecated, message: "rewrite: base32HexEncodedString(padding: $0 ? .included : .omitted)")
    public func base32HexEncodedString(padding: Bool) -> String {
        base32HexEncodedString(padding: padding ? .included : .omitted)
    }

    public init?(base32HexEncoded string: String) {
        guard let bytes = [Byte](base32HexEncoded: string) else { return nil }
        self.init(bytes.map(\.bitPattern))
    }
}

extension Data {

    public func hexEncodedString(`case`: ASCII.Case = .lower) -> String {
        String.hex(self.map(Byte.init(bitPattern:)), case: `case`)
    }

    @available(*, deprecated, message: "rewrite: hexEncodedString(case: $0 ? .upper : .lower)")
    public func hexEncodedString(uppercase: Bool) -> String {
        hexEncodedString(case: uppercase ? .upper : .lower)
    }

    public init?(hexEncoded string: String) {
        guard let bytes = [Byte](hexEncoded: string) else { return nil }
        self.init(bytes.map(\.bitPattern))
    }
}
