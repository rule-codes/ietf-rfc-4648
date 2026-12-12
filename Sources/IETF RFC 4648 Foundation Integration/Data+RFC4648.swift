public import Foundation
public import IETF_RFC_4648

extension Data {

    public func base64URLEncodedString(padding: IETF.RFC.`4648`.Padding = .omitted) -> String {
        String.base64.url(self.map(Byte.init(bitPattern:)), padding: padding)
    }

    public init?(base64URLEncoded string: String) {
        guard let codes = IETF.RFC.`4648`.codes(of: string) else { return nil }
        var data = Data()
        let decoded = IETF.RFC.`4648`.Base64.URL.decode(codes, emitting: { data.append($0.bitPattern) })
        guard decoded else { return nil }
        self = data
    }
}

extension Data {

    public func base32EncodedString(padding: IETF.RFC.`4648`.Padding = .included) -> String {
        String.base32(self.map(Byte.init(bitPattern:)), padding: padding)
    }

    public init?(base32Encoded string: String) {
        guard let codes = IETF.RFC.`4648`.codes(of: string) else { return nil }
        var data = Data()
        let decoded = IETF.RFC.`4648`.Base32.decode(codes, emitting: { data.append($0.bitPattern) })
        guard decoded else { return nil }
        self = data
    }
}

extension Data {

    public func base32HexEncodedString(padding: IETF.RFC.`4648`.Padding = .included) -> String {
        String.base32.hex(self.map(Byte.init(bitPattern:)), padding: padding)
    }

    public init?(base32HexEncoded string: String) {
        guard let codes = IETF.RFC.`4648`.codes(of: string) else { return nil }
        var data = Data()
        let decoded = IETF.RFC.`4648`.Base32.Hex.decode(codes, emitting: { data.append($0.bitPattern) })
        guard decoded else { return nil }
        self = data
    }
}

extension Data {

    public func hexEncodedString(`case`: ASCII.Case = .lower) -> String {
        String.hex(self.map(Byte.init(bitPattern:)), case: `case`)
    }

    public init?(hexEncoded string: String) {
        guard let codes = IETF.RFC.`4648`.codes(of: string) else { return nil }
        var data = Data()
        let decoded = IETF.RFC.`4648`.Base16.decode(codes, prefix: .accepted, emitting: { data.append($0.bitPattern) })
        guard decoded else { return nil }
        self = data
    }
}
