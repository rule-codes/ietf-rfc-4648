import ASCII
public import Binary
public import Cardinal

extension IETF.RFC.`4648` {
    public enum Base64 {
    }
}

extension IETF.RFC.`4648`.Base64 {
}

extension IETF.RFC.`4648`.Base64 {
    public static let alphabet = Binary.Base.`64`.Alphabet(
        constant: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    )
}

extension IETF.RFC.`4648`.Base64 {
    @inlinable
    public static func encode<Bytes: Swift::Collection, Buffer: RangeReplaceableCollection>(
        _ bytes: Bytes,
        into buffer: inout Buffer,
        padding: IETF.RFC.`4648`.Padding = .included
    ) where Bytes.Element == Byte, Buffer.Element == ASCII.Code {
        alphabet.append(bytes, to: &buffer, padding: padding)
    }

    @inlinable
    public static func encode<Bytes: Swift::Collection, Buffer: RangeReplaceableCollection>(
        _ bytes: Bytes,
        into buffer: inout Buffer,
        padding: IETF.RFC.`4648`.Padding = .included
    ) where Bytes.Element == Byte, Buffer.Element == Byte {
        alphabet.encode(bytes, padding: padding.rule) { octets in
            octets.withUnsafeBufferPointer { unsafe buffer.append(contentsOf: $0) }
        }
    }

    @inlinable
    public static func encode<Bytes: Swift::Collection>(
        _ bytes: Bytes,
        into string: inout String,
        padding: IETF.RFC.`4648`.Padding = .included
    ) where Bytes.Element == Byte {
        alphabet.encode(bytes, into: &string, padding: padding.rule)
    }

    @inlinable
    public static func encode<Bytes: Swift::Collection>(
        _ bytes: Bytes,
        padding: IETF.RFC.`4648`.Padding = .included
    ) -> [ASCII.Code] where Bytes.Element == Byte {
        alphabet.codes(of: bytes, padding: padding)
    }
}

extension IETF.RFC.`4648`.Base64 {
    @inlinable
    public static func decode(sextet: ASCII.Code) -> UInt8? {
        alphabet.value(of: sextet.byte)
    }

    @inlinable
    @discardableResult
    public static func decode<Bytes: Swift::Collection, Buffer: RangeReplaceableCollection>(
        _ bytes: Bytes,
        into buffer: inout Buffer,
        strictness: IETF.RFC.`4648`.Strictness = .strict,
        padding: IETF.RFC.`4648`.Padding.Requirement = .included
    ) -> Bool where Bytes.Element == ASCII.Code, Buffer.Element == Byte {
        alphabet.read(bytes, strictness: strictness, padding: padding.rule) { bytes in
            bytes.withUnsafeBufferPointer { unsafe buffer.append(contentsOf: $0) }
        } == nil
    }

    @inlinable
    public static func decode<Bytes: Swift::Collection>(
        _ bytes: Bytes,
        strictness: IETF.RFC.`4648`.Strictness = .strict,
        padding: IETF.RFC.`4648`.Padding.Requirement = .included
    ) -> [Byte]? where Bytes.Element == ASCII.Code {
        Self.bytes(of: bytes, strictness: strictness, padding: padding)
    }

    @inlinable
    public static func decode(
        _ string: some StringProtocol,
        strictness: IETF.RFC.`4648`.Strictness = .strict,
        padding: IETF.RFC.`4648`.Padding.Requirement = .included
    ) -> [Byte]? {
        Self.bytes(of: string, strictness: strictness, padding: padding)
    }

    @inlinable
    public static func decode<Bytes: Swift::Collection, T: FixedWidthInteger>(
        _ bytes: Bytes,
        as type: T.Type = T.self
    ) -> T? where Bytes.Element == ASCII.Code {
        alphabet.integer(of: bytes, padding: IETF.RFC.`4648`.Padding.Requirement.included.rule)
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
        guard IETF.RFC.`4648`.isASCII(wrapped) else { return false }
        let alphabet = IETF.RFC.`4648`.Base64.alphabet
        return alphabet.read(wrapped, strictness: strictness, padding: padding.rule) { bytes in
            bytes.withUnsafeBufferPointer { unsafe buffer.append(contentsOf: $0) }
        } == nil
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
    public static func length(encoding count: Cardinal, padding: IETF.RFC.`4648`.Padding = .included) -> Cardinal? {
        alphabet.length(encoding: count, padding: padding.rule)
    }

    @inlinable
    public static func capacity(decoding count: Cardinal) -> Cardinal {
        alphabet.capacity(decoding: count)
    }

    @inlinable
    @_lifetime(output: copy output)
    public static func encode(
        _ bytes: Swift::Span<Byte>,
        into output: inout Swift::OutputSpan<ASCII.Code>,
        padding: IETF.RFC.`4648`.Padding = .included
    ) throws(Binary.Base.Encode.Error) {
        try alphabet.write(bytes, into: &output, padding: padding)
    }

    @inlinable
    @_lifetime(output: copy output)
    public static func decode(
        _ codes: Swift::Span<ASCII.Code>,
        into output: inout Swift::OutputSpan<Byte>,
        strictness: IETF.RFC.`4648`.Strictness = .strict,
        padding: IETF.RFC.`4648`.Padding.Requirement = .included
    ) throws(IETF.RFC.`4648`.Error) {
        try alphabet.read(codes, into: &output, strictness: strictness, padding: padding.rule)
    }

    @inlinable
    public static func fault(
        in text: some StringProtocol,
        strictness: IETF.RFC.`4648`.Strictness = .strict,
        padding: IETF.RFC.`4648`.Padding.Requirement = .included
    ) -> IETF.RFC.`4648`.Error? {
        alphabet.read(text, strictness: strictness, padding: padding.rule) { _ in }
    }
}

extension IETF.RFC.`4648`.Base64 {
    @inlinable
    static func bytes(
        of codes: some Swift::Collection<ASCII.Code>,
        strictness: IETF.RFC.`4648`.Strictness,
        padding: IETF.RFC.`4648`.Padding.Requirement
    ) -> [Byte]? {
        do throws(IETF.RFC.`4648`.Error) {
            return try alphabet.bytes(of: codes, strictness: strictness, padding: padding.rule)
        } catch {
            return nil
        }
    }

    @inlinable
    static func bytes(
        of text: some StringProtocol,
        strictness: IETF.RFC.`4648`.Strictness,
        padding: IETF.RFC.`4648`.Padding.Requirement
    ) -> [Byte]? {
        do throws(IETF.RFC.`4648`.Error) {
            return try alphabet.bytes(of: text, strictness: strictness, padding: padding.rule)
        } catch {
            return nil
        }
    }

    @inlinable
    package static func string(
        _ bytes: some Swift::Collection<Byte>,
        padding: IETF.RFC.`4648`.Padding
    ) -> String {
        alphabet.text(of: bytes, padding: padding)
    }
}
