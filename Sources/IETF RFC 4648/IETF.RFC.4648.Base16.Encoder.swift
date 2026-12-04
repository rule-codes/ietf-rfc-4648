import ASCII
public import Binary

extension IETF.RFC.`4648`.Base16 {

    public struct Encoder: Sendable {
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
        let encoded: [ASCII.Code] = IETF.RFC.`4648`.Base16.encode(bytes, case: `case`)
        return String(decoding: encoded.map({ $0.underlying }), as: UTF8.self)
    }

    @available(*, deprecated, message: "rewrite: callAsFunction($0, case: $1 ? .upper : .lower)")
    @inlinable
    public func callAsFunction<Bytes: Swift::Collection>(
        _ bytes: Bytes,
        uppercase: Bool
    ) -> String where Bytes.Element == Byte {
        callAsFunction(bytes, case: uppercase ? .upper : .lower)
    }

    @inlinable
    public func callAsFunction<T: FixedWidthInteger>(
        _ value: T,
        prefix: String = "0x",
        `case`: ASCII.Case = .lower
    ) -> String {
        prefix + callAsFunction(value.bytes(endianness: .big), case: `case`)
    }

    @available(*, deprecated, message: "rewrite: callAsFunction($0, prefix: $1, case: $2 ? .upper : .lower)")
    @inlinable
    public func callAsFunction<T: FixedWidthInteger>(
        _ value: T,
        prefix: String = "0x",
        uppercase: Bool
    ) -> String {
        callAsFunction(value, prefix: prefix, case: uppercase ? .upper : .lower)
    }
}
