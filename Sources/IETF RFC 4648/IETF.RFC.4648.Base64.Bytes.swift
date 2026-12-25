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
        self.init(bytes: try IETF.RFC.`4648`.Base64.encodingTable.bytes(of: text.utf8, strictness: .strict, padding: .included))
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
