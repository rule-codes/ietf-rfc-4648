import ASCII_Code
public import Binary

extension IETF.RFC.`4648`.Base32 {

    @frozen public struct Encoder {
        @inlinable
        public init() {}
    }
}

extension IETF.RFC.`4648`.Base32.Encoder {

    @inlinable
    public func callAsFunction<Bytes: Swift::Collection>(
        _ bytes: Bytes,
        padding: IETF.RFC.`4648`.Padding = .included
    ) -> String where Bytes.Element == Byte {
        IETF.RFC.`4648`.Base32.string(bytes, padding: padding)
    }

    @inlinable
    public func callAsFunction<T: FixedWidthInteger>(
        _ value: T,
        padding: IETF.RFC.`4648`.Padding = .included
    ) -> String {
        callAsFunction(IETF.RFC.`4648`.BigEndian(value), padding: padding)
    }

    @inlinable
    public var hex: IETF.RFC.`4648`.Base32.Hex.Encoder {
        IETF.RFC.`4648`.Base32.Hex.Encoder()
    }
}

extension IETF.RFC.`4648`.Base32.Encoder: Swift.Equatable {}
extension IETF.RFC.`4648`.Base32.Encoder: Swift.Hashable {}
