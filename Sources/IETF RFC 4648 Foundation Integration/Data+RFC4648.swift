import Binary
public import Foundation
public import IETF_RFC_4648

extension Data {

    public func base64URLEncodedString(padding: IETF.RFC.`4648`.Padding = .included) -> String {
        String.base64.url(self.map(Byte.init(bitPattern:)), padding: padding)
    }

    public init?(base64URLEncoded string: String) {
        self.init(reading: string, in: IETF.RFC.`4648`.Base64.URL.alphabet, padding: .optional)
    }
}

extension Data {

    public func base32EncodedString(padding: IETF.RFC.`4648`.Padding = .included) -> String {
        String.base32(self.map(Byte.init(bitPattern:)), padding: padding)
    }

    public init?(base32Encoded string: String) {
        self.init(reading: string, in: IETF.RFC.`4648`.Base32.alphabet, padding: .optional)
    }
}

extension Data {

    public func base32HexEncodedString(padding: IETF.RFC.`4648`.Padding = .included) -> String {
        String.base32.hex(self.map(Byte.init(bitPattern:)), padding: padding)
    }

    public init?(base32HexEncoded string: String) {
        self.init(reading: string, in: IETF.RFC.`4648`.Base32.Hex.alphabet, padding: .optional)
    }
}

extension Data {

    public func hexEncodedString(`case`: ASCII.Case = .upper) -> String {
        String.hex(self.map(Byte.init(bitPattern:)), case: `case`)
    }

    public init?(hexEncoded string: String) {
        self.init(reading: string, in: IETF.RFC.`4648`.Base16.alphabet, padding: .absent)
    }
}

extension Data {

    private init?<let bits: Int>(
        reading string: String,
        in alphabet: Binary.Base.Alphabet<bits>,
        padding: Binary.Base.Padding
    ) {
        self.init()
        let fault = alphabet.read(string, strictness: .strict, padding: padding) { bytes in
            bytes.withUnsafeBytes { unsafe self.append(contentsOf: $0) }
        }
        guard fault == nil else { return nil }
    }
}
