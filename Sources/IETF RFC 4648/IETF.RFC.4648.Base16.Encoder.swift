import ASCII_Code
public import Binary

extension IETF.RFC.`4648`.Base16 {

    @frozen public struct Encoder {
        @inlinable
        public init() {}
    }
}

extension IETF.RFC.`4648`.Base16.Encoder {

    @inlinable
    public func callAsFunction<Bytes: Swift::Collection>(
        _ bytes: Bytes,
        `case`: ASCII.Case = .lower
    ) -> String where Bytes.Element == Byte {
        IETF.RFC.`4648`.Base16.string(bytes, case: `case`)
    }

    @inlinable
    public func callAsFunction<T: FixedWidthInteger>(
        _ value: T,
        prefix: String = "0x",
        `case`: ASCII.Case = .lower
    ) -> String {
        IETF.RFC.`4648`.Base16.string(IETF.RFC.`4648`.BigEndian(value), prefix: prefix, case: `case`)
    }
}

extension IETF.RFC.`4648`.Base16.Encoder: Swift.Equatable {}
extension IETF.RFC.`4648`.Base16.Encoder: Swift.Hashable {}
