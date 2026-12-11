import ASCII
public import Binary

extension IETF.RFC.`4648`.Base64.URL {

    @frozen public struct Encoder: Sendable {
        @inlinable
        public init() {}
    }
}

extension IETF.RFC.`4648`.Base64.URL.Encoder {

    @inlinable
    public func callAsFunction<Bytes: Swift::Collection>(
        _ bytes: Bytes,
        padding: IETF.RFC.`4648`.Padding = .omitted
    ) -> String where Bytes.Element == Byte {
        let codes: [ASCII.Code] = IETF.RFC.`4648`.Base64.URL.encode(bytes, padding: padding)
        return String(decoding: codes.map({ $0.underlying }), as: UTF8.self)
    }

    @inlinable
    public func callAsFunction<T: FixedWidthInteger>(
        _ value: T,
        padding: IETF.RFC.`4648`.Padding = .omitted
    ) -> String {
        callAsFunction(value.bytes(endianness: .big), padding: padding)
    }
}
