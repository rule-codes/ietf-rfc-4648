import ASCII_Code
public import Binary

extension IETF.RFC.`4648` {
    @frozen public enum Base64 {
    }
}

extension IETF.RFC.`4648`.Base64 {
}

extension IETF.RFC.`4648`.Base64 {
    public static let encodingTable = IETF.RFC.`4648`.EncodingTable(
        encode: [
            .A, .B, .C, .D, .E, .F, .G, .H,
            .I, .J, .K, .L, .M, .N, .O, .P,
            .Q, .R, .S, .T, .U, .V, .W, .X,
            .Y, .Z, .a, .b, .c, .d, .e, .f,
            .g, .h, .i, .j, .k, .l, .m, .n,
            .o, .p, .q, .r, .s, .t, .u, .v,
            .w, .x, .y, .z, .`0`, .`1`, .`2`, .`3`,
            .`4`, .`5`, .`6`, .`7`, .`8`, .`9`, .plus, .slash,
        ] as [ASCII.Code]
    )
}

extension IETF.RFC.`4648`.Base64 {
    @inlinable
    public static func encode<Bytes: Swift::Collection, Buffer: RangeReplaceableCollection>(
        _ bytes: Bytes,
        into buffer: inout Buffer,
        padding: IETF.RFC.`4648`.Padding = .included
    ) where Bytes.Element == Byte, Buffer.Element == ASCII.Code {
        encode(bytes, padding: padding) { buffer.append($0) }
    }

    @inlinable
    public static func encode<Bytes: Swift::Collection, Buffer: RangeReplaceableCollection>(
        _ bytes: Bytes,
        into buffer: inout Buffer,
        padding: IETF.RFC.`4648`.Padding = .included
    ) where Bytes.Element == Byte, Buffer.Element == Byte {
        encode(bytes, padding: padding) { buffer.append(Byte(bitPattern: $0.underlying)) }
    }

    @inlinable
    public static func encode<Bytes: Swift::Collection, Buffer: RangeReplaceableCollection>(
        _ bytes: Bytes,
        into buffer: inout Buffer,
        padding: IETF.RFC.`4648`.Padding = .included
    ) where Bytes.Element == Byte, Buffer.Element == Unicode.Scalar {
        encode(bytes, padding: padding) { buffer.append(Unicode.Scalar($0.underlying)) }
    }

    @inlinable
    public static func encode<Bytes: Swift::Collection>(
        _ bytes: Bytes,
        padding: IETF.RFC.`4648`.Padding = .included
    ) -> [ASCII.Code] where Bytes.Element == Byte {
        var result: [ASCII.Code] = []
        result.reserveCapacity(((bytes.count + 2) / 3) * 4)
        encode(bytes, into: &result, padding: padding)
        return result
    }
}

extension IETF.RFC.`4648`.Base64 {
    @inlinable
    public static func decode(sextet: ASCII.Code) -> UInt8? {
        encodingTable.decode[Int(sextet.underlying)]
    }

    @inlinable
    @discardableResult
    public static func decode<Bytes: Swift::Collection, Buffer: RangeReplaceableCollection>(
        _ bytes: Bytes,
        into buffer: inout Buffer,
        strictness: IETF.RFC.`4648`.Strictness = .strict,
        padding: IETF.RFC.`4648`.Padding.Requirement = .included
    ) -> Bool where Bytes.Element == ASCII.Code, Buffer.Element == Byte {
        decode(bytes, strictness: strictness, padding: padding) { buffer.append($0) }
    }

    @inlinable
    public static func decode<Bytes: Swift::Collection>(
        _ bytes: Bytes,
        strictness: IETF.RFC.`4648`.Strictness = .strict,
        padding: IETF.RFC.`4648`.Padding.Requirement = .included
    ) -> [Byte]? where Bytes.Element == ASCII.Code {
        var result: [Byte] = []
        result.reserveCapacity((bytes.count * 3) / 4)
        guard decode(bytes, into: &result, strictness: strictness, padding: padding) else { return nil }
        return result
    }

    @inlinable
    public static func decode(
        _ string: some StringProtocol,
        strictness: IETF.RFC.`4648`.Strictness = .strict,
        padding: IETF.RFC.`4648`.Padding.Requirement = .included
    ) -> [Byte]? {
        guard let codes = IETF.RFC.`4648`.codes(of: string) else { return nil }
        return decode(codes, strictness: strictness, padding: padding)
    }

    @inlinable
    public static func decode<Bytes: Swift::Collection, T: FixedWidthInteger>(
        _ bytes: Bytes,
        as type: T.Type = T.self
    ) -> T? where Bytes.Element == ASCII.Code {
        IETF.RFC.`4648`.integer(T.self) { emit in decode(bytes, emitting: emit) }
    }
}

extension IETF.RFC.`4648`.Base64.Wrapper {
    @inlinable
    public var url: IETF.RFC.`4648`.Base64.URL.Wrapper<Wrapped> {
        IETF.RFC.`4648`.Base64.URL.Wrapper(wrapped)
    }
}

extension IETF.RFC.`4648`.Base64.Wrapper where Wrapped: Swift::Collection, Wrapped.Element == Byte {
    @inlinable
    public func encode<Buffer: RangeReplaceableCollection>(
        into buffer: inout Buffer,
        padding: IETF.RFC.`4648`.Padding = .included
    ) where Buffer.Element == ASCII.Code {
        IETF.RFC.`4648`.Base64.encode(wrapped, into: &buffer, padding: padding)
    }

    @inlinable
    public func encoded(padding: IETF.RFC.`4648`.Padding = .included) -> String {
        IETF.RFC.`4648`.Base64.string(wrapped, padding: padding)
    }

    @inlinable
    public func callAsFunction(padding: IETF.RFC.`4648`.Padding = .included) -> String {
        encoded(padding: padding)
    }
}

extension IETF.RFC.`4648`.Base64.Wrapper where Wrapped: Swift::Collection, Wrapped.Element == ASCII.Code {
    @inlinable
    @discardableResult
    public func decode<Buffer: RangeReplaceableCollection>(
        into buffer: inout Buffer,
        strictness: IETF.RFC.`4648`.Strictness = .strict,
        padding: IETF.RFC.`4648`.Padding.Requirement = .included
    ) -> Bool where Buffer.Element == Byte {
        IETF.RFC.`4648`.Base64.decode(wrapped, into: &buffer, strictness: strictness, padding: padding)
    }

    @inlinable
    public func decoded(
        strictness: IETF.RFC.`4648`.Strictness = .strict,
        padding: IETF.RFC.`4648`.Padding.Requirement = .included
    ) -> [Byte]? {
        IETF.RFC.`4648`.Base64.decode(wrapped, strictness: strictness, padding: padding)
    }

    @inlinable
    public func decoded<T: FixedWidthInteger>(as type: T.Type = T.self) -> T? {
        IETF.RFC.`4648`.Base64.decode(wrapped, as: type)
    }
}

extension IETF.RFC.`4648`.Base64.Wrapper where Wrapped: StringProtocol {
    @inlinable
    @discardableResult
    public func decode<Buffer: RangeReplaceableCollection>(
        into buffer: inout Buffer,
        strictness: IETF.RFC.`4648`.Strictness = .strict,
        padding: IETF.RFC.`4648`.Padding.Requirement = .included
    ) -> Bool where Buffer.Element == Byte {
        guard let codes = IETF.RFC.`4648`.codes(of: wrapped) else { return false }
        return IETF.RFC.`4648`.Base64.decode(codes, into: &buffer, strictness: strictness, padding: padding)
    }

    @inlinable
    public func decoded(
        strictness: IETF.RFC.`4648`.Strictness = .strict,
        padding: IETF.RFC.`4648`.Padding.Requirement = .included
    ) -> [Byte]? {
        IETF.RFC.`4648`.Base64.decode(wrapped, strictness: strictness, padding: padding)
    }

    @inlinable
    public func decoded<T: FixedWidthInteger>(as type: T.Type = T.self) -> T? {
        guard let codes = IETF.RFC.`4648`.codes(of: wrapped) else { return nil }
        return IETF.RFC.`4648`.Base64.decode(codes, as: type)
    }
}

extension IETF.RFC.`4648`.Base64 {
    @inlinable
    package static func encode<Bytes: Swift::Collection>(
        _ bytes: Bytes,
        padding: IETF.RFC.`4648`.Padding,
        emitting emit: (ASCII.Code) -> Void
    ) where Bytes.Element == Byte {
        IETF.RFC.`4648`.encodeBase64(bytes, table: encodingTable.encode, padding: padding, emit)
    }

    @inlinable
    package static func decode<Bytes: Swift::Collection>(
        _ bytes: Bytes,
        strictness: IETF.RFC.`4648`.Strictness = .strict,
        padding: IETF.RFC.`4648`.Padding.Requirement = .included,
        emitting emit: (Byte) -> Void
    ) -> Bool where Bytes.Element == ASCII.Code {
        IETF.RFC.`4648`.decodeBase64(
            bytes,
            decodeTable: encodingTable.decode,
            padding: padding,
            strictness: strictness,
            emit
        )
    }

    @inlinable
    package static func string<Bytes: Swift::Collection>(
        _ bytes: Bytes,
        padding: IETF.RFC.`4648`.Padding
    ) -> String where Bytes.Element == Byte {
        IETF.RFC.`4648`.string(capacity: ((bytes.count + 2) / 3) * 4) { emit in
            encode(bytes, padding: padding) { emit($0.underlying) }
        }
    }
}
