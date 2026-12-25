public import Binary

extension IETF.RFC.`4648`.Base64 {

    @frozen public struct Bytes: Hashable {

        public var bytes: [Byte]

        @inlinable
        public init(bytes: [Byte]) {
            self.bytes = bytes
        }
    }
}

extension IETF.RFC.`4648`.Base64.Bytes {

    @inlinable
    public init(_ text: some StringProtocol) throws(Error) {
        self.init(bytes: try IETF.RFC.`4648`.Base64.alphabet.bytes(of: text, strictness: .strict, padding: .required(IETF.RFC.`4648`.padding.byte)))
    }

    @inlinable
    public var text: String {
        IETF.RFC.`4648`.Base64.string(bytes, padding: .included)
    }
}

extension IETF.RFC.`4648`.Base64.Bytes: CustomStringConvertible {

    @inlinable
    public var description: String { text }
}
