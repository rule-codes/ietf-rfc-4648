public import Binary

extension IETF.RFC.`4648`.Base64.URL {

    @frozen public struct Bytes: Hashable {

        public var bytes: [Byte]

        @inlinable
        public init(bytes: [Byte]) {
            self.bytes = bytes
        }
    }
}

extension IETF.RFC.`4648`.Base64.URL.Bytes {

    @inlinable
    public init(_ text: some StringProtocol) throws(Error) {
        self.init(bytes: try IETF.RFC.`4648`.Base64.URL.alphabet.bytes(of: text, strictness: .strict, padding: .optional(IETF.RFC.`4648`.padding.byte)))
    }

    @inlinable
    public var text: String {
        IETF.RFC.`4648`.Base64.URL.string(bytes, padding: .included)
    }
}

extension IETF.RFC.`4648`.Base64.URL.Bytes: CustomStringConvertible {

    @inlinable
    public var description: String { text }
}
