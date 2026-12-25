import ASCII_Code
public import Binary
public import Cardinal

extension IETF.RFC.`4648`.Base64 {
    @frozen public enum URL {
    }
}

extension IETF.RFC.`4648`.Base64.URL {
}

extension IETF.RFC.`4648`.Base64.URL {
    public static let encodingTable = IETF.RFC.`4648`.EncodingTable(
        encode: [
            .A, .B, .C, .D, .E, .F, .G, .H,
            .I, .J, .K, .L, .M, .N, .O, .P,
            .Q, .R, .S, .T, .U, .V, .W, .X,
            .Y, .Z, .a, .b, .c, .d, .e, .f,
            .g, .h, .i, .j, .k, .l, .m, .n,
            .o, .p, .q, .r, .s, .t, .u, .v,
            .w, .x, .y, .z, .`0`, .`1`, .`2`, .`3`,
            .`4`, .`5`, .`6`, .`7`, .`8`, .`9`, .hyphen, .underscore,
        ] as [ASCII.Code]
    )
}

extension IETF.RFC.`4648`.Base64.URL {
    @inlinable
    public static func encode<Bytes: Swift::Collection, Buffer: RangeReplaceableCollection>(
        _ bytes: Bytes,
        into buffer: inout Buffer,
        padding: IETF.RFC.`4648`.Padding = .included
    ) where Bytes.Element == Byte, Buffer.Element == ASCII.Code {
        unsafe encodingTable.write(bytes, padding: padding) { unsafe buffer.append(contentsOf: $0.bindMemory(to: ASCII.Code.self)) }
    }

    @inlinable
    public static func encode<Bytes: Swift::Collection>(
        _ bytes: Bytes,
        padding: IETF.RFC.`4648`.Padding = .included
    ) -> [ASCII.Code] where Bytes.Element == Byte {
        encodingTable.codes(of: bytes, padding: padding)
    }
}

extension IETF.RFC.`4648`.Base64.URL {
    @inlinable
    public static func decode(sextet: ASCII.Code) -> UInt8? {
        encodingTable.value(of: sextet)
    }

    @inlinable
    @discardableResult
    public static func decode<Bytes: Swift::Collection, Buffer: RangeReplaceableCollection>(
        _ bytes: Bytes,
        into buffer: inout Buffer,
        strictness: IETF.RFC.`4648`.Strictness = .strict,
        padding: IETF.RFC.`4648`.Padding.Requirement = .optional
    ) -> Bool where Bytes.Element == ASCII.Code, Buffer.Element == Byte {
        unsafe encodingTable.read(bytes, strictness: strictness, padding: padding) { bytes in
            unsafe buffer.append(contentsOf: bytes.bindMemory(to: Byte.self))
        } == nil
    }

    @inlinable
    public static func decode<Bytes: Swift::Collection>(
        _ bytes: Bytes,
        strictness: IETF.RFC.`4648`.Strictness = .strict,
        padding: IETF.RFC.`4648`.Padding.Requirement = .optional
    ) -> [Byte]? where Bytes.Element == ASCII.Code {
        Self.bytes(of: bytes, strictness: strictness, padding: padding)
    }

    @inlinable
    public static func decode(
        _ string: some StringProtocol,
        strictness: IETF.RFC.`4648`.Strictness = .strict,
        padding: IETF.RFC.`4648`.Padding.Requirement = .optional
    ) -> [Byte]? {
        Self.bytes(of: string.utf8, strictness: strictness, padding: padding)
    }

    @inlinable
    public static func decode<Bytes: Swift::Collection, T: FixedWidthInteger>(
        _ bytes: Bytes,
        as type: T.Type = T.self
    ) -> T? where Bytes.Element == ASCII.Code {
        encodingTable.integer(of: bytes, strictness: .strict, padding: .optional)
    }
}

extension IETF.RFC.`4648`.Base64.URL.Wrapper where Wrapped: Swift::Collection, Wrapped.Element == Byte {
    @inlinable
    public func encode<Buffer: RangeReplaceableCollection>(
        into buffer: inout Buffer,
        padding: IETF.RFC.`4648`.Padding = .included
    ) where Buffer.Element == ASCII.Code {
        IETF.RFC.`4648`.Base64.URL.encode(wrapped, into: &buffer, padding: padding)
    }

    @inlinable
    public func encoded(padding: IETF.RFC.`4648`.Padding = .included) -> String {
        IETF.RFC.`4648`.Base64.URL.string(wrapped, padding: padding)
    }

    @inlinable
    public func callAsFunction(padding: IETF.RFC.`4648`.Padding = .included) -> String {
        encoded(padding: padding)
    }
}

extension IETF.RFC.`4648`.Base64.URL.Wrapper where Wrapped: Swift::Collection, Wrapped.Element == ASCII.Code {
    @inlinable
    @discardableResult
    public func decode<Buffer: RangeReplaceableCollection>(
        into buffer: inout Buffer,
        strictness: IETF.RFC.`4648`.Strictness = .strict,
        padding: IETF.RFC.`4648`.Padding.Requirement = .optional
    ) -> Bool where Buffer.Element == Byte {
        IETF.RFC.`4648`.Base64.URL.decode(wrapped, into: &buffer, strictness: strictness, padding: padding)
    }

    @inlinable
    public func decoded(
        strictness: IETF.RFC.`4648`.Strictness = .strict,
        padding: IETF.RFC.`4648`.Padding.Requirement = .optional
    ) -> [Byte]? {
        IETF.RFC.`4648`.Base64.URL.decode(wrapped, strictness: strictness, padding: padding)
    }

    @inlinable
    public func decoded<T: FixedWidthInteger>(as type: T.Type = T.self) -> T? {
        IETF.RFC.`4648`.Base64.URL.decode(wrapped, as: type)
    }
}

extension IETF.RFC.`4648`.Base64.URL.Wrapper where Wrapped: StringProtocol {
    @inlinable
    @discardableResult
    public func decode<Buffer: RangeReplaceableCollection>(
        into buffer: inout Buffer,
        strictness: IETF.RFC.`4648`.Strictness = .strict,
        padding: IETF.RFC.`4648`.Padding.Requirement = .optional
    ) -> Bool where Buffer.Element == Byte {
        guard IETF.RFC.`4648`.codes(of: wrapped) != nil else { return false }
        let table = IETF.RFC.`4648`.Base64.URL.encodingTable
        return unsafe table.read(wrapped.utf8, strictness: strictness, padding: padding) { bytes in
            unsafe buffer.append(contentsOf: bytes.bindMemory(to: Byte.self))
        } == nil
    }

    @inlinable
    public func decoded(
        strictness: IETF.RFC.`4648`.Strictness = .strict,
        padding: IETF.RFC.`4648`.Padding.Requirement = .optional
    ) -> [Byte]? {
        IETF.RFC.`4648`.Base64.URL.decode(wrapped, strictness: strictness, padding: padding)
    }

    @inlinable
    public func decoded<T: FixedWidthInteger>(as type: T.Type = T.self) -> T? {
        guard let codes = IETF.RFC.`4648`.codes(of: wrapped) else { return nil }
        return IETF.RFC.`4648`.Base64.URL.decode(codes, as: type)
    }
}

extension IETF.RFC.`4648`.Base64.URL {
    @inlinable
    public static func length(encoding count: Cardinal, padding: IETF.RFC.`4648`.Padding = .included) -> Cardinal {
        encodingTable.length(encoding: count, padding: padding)
    }

    @inlinable
    public static func capacity(decoding count: Cardinal) -> Cardinal {
        encodingTable.capacity(decoding: count)
    }

    @inlinable
    @_lifetime(output: copy output)
    public static func encode(
        _ bytes: Swift::Span<Byte>,
        into output: inout Swift::OutputSpan<ASCII.Code>,
        padding: IETF.RFC.`4648`.Padding = .included
    ) {
        encodingTable.write(bytes, into: &output, padding: padding)
    }

    @inlinable
    @_lifetime(output: copy output)
    public static func decode(
        _ codes: Swift::Span<ASCII.Code>,
        into output: inout Swift::OutputSpan<Byte>,
        strictness: IETF.RFC.`4648`.Strictness = .strict,
        padding: IETF.RFC.`4648`.Padding.Requirement = .optional
    ) throws(IETF.RFC.`4648`.Error) {
        try encodingTable.read(codes, into: &output, strictness: strictness, padding: padding)
    }

    @inlinable
    public static func fault(
        in text: some StringProtocol,
        strictness: IETF.RFC.`4648`.Strictness = .strict,
        padding: IETF.RFC.`4648`.Padding.Requirement = .optional
    ) -> IETF.RFC.`4648`.Error? {
        unsafe encodingTable.read(text.utf8, strictness: strictness, padding: padding) { _ in }
    }
}

extension IETF.RFC.`4648`.Base64.URL {
    @inlinable
    static func bytes(
        of codes: some Swift::Collection,
        strictness: IETF.RFC.`4648`.Strictness,
        padding: IETF.RFC.`4648`.Padding.Requirement
    ) -> [Byte]? {
        do throws(IETF.RFC.`4648`.Error) {
            return try encodingTable.bytes(of: codes, strictness: strictness, padding: padding)
        } catch {
            return nil
        }
    }

    @inlinable
    package static func string(
        _ bytes: some Swift::Collection<Byte>,
        padding: IETF.RFC.`4648`.Padding
    ) -> String {
        encodingTable.text(of: bytes, padding: padding)
    }
}
