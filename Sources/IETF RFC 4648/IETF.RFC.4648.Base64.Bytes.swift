public import Binary

extension IETF.RFC.`4648`.Base64 {

    @frozen public struct Bytes: Hashable, Sendable {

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
        guard let bytes = IETF.RFC.`4648`.Base64.decode(text, strictness: .strict, padding: .included) else {
            throw .invalid
        }
        self.init(bytes: bytes)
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
