import ASCII_Code
public import Binary

extension IETF.RFC.`4648`.Base64.URL {

    @frozen public struct Encoder {
        @inlinable
        public init() {}
    }
}

extension IETF.RFC.`4648`.Base64.URL.Encoder {

    @inlinable
    public func callAsFunction<Bytes: Swift::Collection>(
        _ bytes: Bytes,
        padding: IETF.RFC.`4648`.Padding = .included
    ) -> String where Bytes.Element == Byte {
        IETF.RFC.`4648`.Base64.URL.string(bytes, padding: padding)
    }

    @inlinable
    public func callAsFunction<T: FixedWidthInteger>(
        _ value: T,
        padding: IETF.RFC.`4648`.Padding = .included
    ) -> String {
        callAsFunction(IETF.RFC.`4648`.BigEndian(value), padding: padding)
    }
}

extension IETF.RFC.`4648`.Base64.URL.Encoder: Swift.Equatable {}
extension IETF.RFC.`4648`.Base64.URL.Encoder: Swift.Hashable {}
