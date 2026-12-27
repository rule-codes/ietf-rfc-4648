import ASCII
public import Binary

extension IETF.RFC.`4648` {
    public enum Base16 {
    }
}

extension IETF.RFC.`4648`.Base16 {
    public static let alphabet = Binary.Base.`16`.Alphabet(constant: "0123456789ABCDEF", case: .ignored)

    @usableFromInline
    static let lowercase = Binary.Base.`16`.Alphabet(constant: "0123456789abcdef", case: .ignored)

    @inlinable
    static func alphabet(_ `case`: ASCII.Case) -> Binary.Base.`16`.Alphabet {
        switch `case` {
        case .upper: alphabet
        case .lower: lowercase
        }
    }
}

extension IETF.RFC.`4648`.Base16 {
    @inlinable
    public static func encode<Buffer: RangeReplaceableCollection, T: FixedWidthInteger>(
        _ value: T,
        into buffer: inout Buffer,
        `case`: ASCII.Case = .upper,
        width: IETF.RFC.`4648`.Base16.Width = .fixed
    ) where Buffer.Element == ASCII.Code {
        let size = MemoryLayout<T>.size
        let unused = size &* 8 &- T.bitWidth &+ value.leadingZeroBitCount
        let zeros = width == .trimmed ? min(unused / 4, size &* 2 &- 1) : 0
        alphabet(`case`).append(IETF.RFC.`4648`.BigEndian(value), to: &buffer, padding: .omitted, dropping: zeros)
    }

    @inlinable
    public static func encode<Bytes: Swift::Collection, Buffer: RangeReplaceableCollection>(
        _ bytes: Bytes,
        into buffer: inout Buffer,
        `case`: ASCII.Case = .upper
    ) where Bytes.Element == Byte, Buffer.Element == ASCII.Code {
        alphabet(`case`).append(bytes, to: &buffer, padding: .omitted)
    }

    @inlinable
    public static func encode<Bytes: Swift::Collection, Result: RangeReplaceableCollection>(
        _ bytes: Bytes,
        `case`: ASCII.Case = .upper
    ) -> Result where Bytes.Element == Byte, Result.Element == ASCII.Code {
        var result = Result()
        encode(bytes, into: &result, case: `case`)
        return result
    }
}

extension IETF.RFC.`4648`.Base16 {
    @inlinable
    public static func decode(nibble: ASCII.Code) -> UInt8? {
        alphabet.value(of: nibble.byte)
    }

    @inlinable
    public static func decode(high: ASCII.Code, low: ASCII.Code) -> UInt8? {
        guard let highNibble = decode(nibble: high),
            let lowNibble = decode(nibble: low)
        else { return nil }
        return (highNibble << 4) | lowNibble
    }

    @inlinable
    @discardableResult
    public static func decode<Bytes: Swift::Collection, Buffer: RangeReplaceableCollection>(
        _ bytes: Bytes,
        into buffer: inout Buffer,
        prefix: IETF.RFC.`4648`.Base16.Prefix = .rejected,
        strictness: IETF.RFC.`4648`.Strictness = .strict
    ) -> Bool where Bytes.Element == ASCII.Code, Buffer.Element == Byte {
        switch prefix {
        case .rejected: read(bytes, into: &buffer, strictness: strictness)
        case .accepted: read(digits(of: bytes, strictness: strictness), into: &buffer, strictness: strictness)
        }
    }

    @inlinable
    static func digits<Codes: Swift::Collection<ASCII.Code>>(
        of codes: Codes,
        strictness: IETF.RFC.`4648`.Strictness
    ) -> Codes.SubSequence {
        let whole = codes[...]
        let zero = whole.drop { strictness.skips($0.byte) }
        guard zero.first == ASCII.Code.`0` else { return whole }
        let mark = zero.dropFirst().drop { strictness.skips($0.byte) }
        guard let first = mark.first, first == ASCII.Code.x || first == ASCII.Code.X else { return whole }
        return mark.dropFirst()
    }

    @inlinable
    static func read(
        _ digits: some Swift::Collection<ASCII.Code>,
        into buffer: inout some RangeReplaceableCollection<Byte>,
        strictness: IETF.RFC.`4648`.Strictness
    ) -> Bool {
        alphabet.read(digits, strictness: strictness, padding: .absent) { bytes in
            bytes.withUnsafeBufferPointer { unsafe buffer.append(contentsOf: $0) }
        } == nil
    }

    @inlinable
    public static func decode<Bytes: Swift::Collection>(
        _ bytes: Bytes,
        prefix: IETF.RFC.`4648`.Base16.Prefix = .rejected,
        strictness: IETF.RFC.`4648`.Strictness = .strict
    ) -> [Byte]? where Bytes.Element == ASCII.Code {
        do throws(IETF.RFC.`4648`.Error) {
            return switch prefix {
            case .rejected:
                try alphabet.bytes(of: bytes, strictness: strictness, padding: .absent)

            case .accepted:
                try alphabet.bytes(of: digits(of: bytes, strictness: strictness), strictness: strictness, padding: .absent)
            }
        } catch {
            return nil
        }
    }

    @inlinable
    public static func decode(
        _ string: some StringProtocol,
        prefix: IETF.RFC.`4648`.Base16.Prefix = .rejected,
        strictness: IETF.RFC.`4648`.Strictness = .strict
    ) -> [Byte]? {
        guard prefix == .rejected else {
            guard let codes = IETF.RFC.`4648`.codes(of: string) else { return nil }
            return decode(codes, prefix: prefix, strictness: strictness)
        }
        do throws(IETF.RFC.`4648`.Error) {
            return try alphabet.bytes(of: string, strictness: strictness, padding: .absent)
        } catch {
            return nil
        }
    }

    @inlinable
    public static func decode<Bytes: Swift::Collection, T: FixedWidthInteger>(
        _ bytes: Bytes,
        as type: T.Type = T.self,
        prefix: IETF.RFC.`4648`.Base16.Prefix = .rejected
    ) -> T? where Bytes.Element == ASCII.Code {
        switch prefix {
        case .rejected: alphabet.integer(of: bytes, padding: .absent)
        case .accepted: alphabet.integer(of: digits(of: bytes, strictness: .strict), padding: .absent)
        }
    }
}

extension IETF.RFC.`4648`.Base16.Wrapper where Wrapped: Swift::Collection, Wrapped.Element == Byte {
    @inlinable
    public func encode<Buffer: RangeReplaceableCollection>(
        into buffer: inout Buffer,
        `case`: ASCII.Case = .upper
    ) where Buffer.Element == ASCII.Code {
        IETF.RFC.`4648`.Base16.encode(wrapped, into: &buffer, case: `case`)
    }

    @inlinable
    public func encoded(`case`: ASCII.Case = .upper) -> String {
        IETF.RFC.`4648`.Base16.string(wrapped, case: `case`)
    }

    @inlinable
    public func callAsFunction(`case`: ASCII.Case = .upper) -> String {
        encoded(case: `case`)
    }
}

extension IETF.RFC.`4648`.Base16.Wrapper where Wrapped: Swift::Collection, Wrapped.Element == ASCII.Code {
    @inlinable
    @discardableResult
    public func decode<Buffer: RangeReplaceableCollection>(
        into buffer: inout Buffer,
        prefix: IETF.RFC.`4648`.Base16.Prefix = .rejected,
        strictness: IETF.RFC.`4648`.Strictness = .strict
    ) -> Bool where Buffer.Element == Byte {
        IETF.RFC.`4648`.Base16.decode(wrapped, into: &buffer, prefix: prefix, strictness: strictness)
    }

    @inlinable
    public func decoded(
        prefix: IETF.RFC.`4648`.Base16.Prefix = .rejected,
        strictness: IETF.RFC.`4648`.Strictness = .strict
    ) -> [Byte]? {
        IETF.RFC.`4648`.Base16.decode(wrapped, prefix: prefix, strictness: strictness)
    }

    @inlinable
    public func decoded<T: FixedWidthInteger>(
        as type: T.Type = T.self,
        prefix: IETF.RFC.`4648`.Base16.Prefix = .rejected
    ) -> T? {
        IETF.RFC.`4648`.Base16.decode(wrapped, as: type, prefix: prefix)
    }
}

extension IETF.RFC.`4648`.Base16.Wrapper where Wrapped: StringProtocol {
    @inlinable
    @discardableResult
    public func decode<Buffer: RangeReplaceableCollection>(
        into buffer: inout Buffer,
        prefix: IETF.RFC.`4648`.Base16.Prefix = .rejected,
        strictness: IETF.RFC.`4648`.Strictness = .strict
    ) -> Bool where Buffer.Element == Byte {
        guard let codes = IETF.RFC.`4648`.codes(of: wrapped) else { return false }
        return IETF.RFC.`4648`.Base16.decode(codes, into: &buffer, prefix: prefix, strictness: strictness)
    }

    @inlinable
    public func decoded(
        prefix: IETF.RFC.`4648`.Base16.Prefix = .rejected,
        strictness: IETF.RFC.`4648`.Strictness = .strict
    ) -> [Byte]? {
        IETF.RFC.`4648`.Base16.decode(wrapped, prefix: prefix, strictness: strictness)
    }

    @inlinable
    public func decoded<T: FixedWidthInteger>(
        as type: T.Type = T.self,
        prefix: IETF.RFC.`4648`.Base16.Prefix = .rejected
    ) -> T? {
        guard let codes = IETF.RFC.`4648`.codes(of: wrapped) else { return nil }
        return IETF.RFC.`4648`.Base16.decode(codes, as: type, prefix: prefix)
    }
}

extension IETF.RFC.`4648`.Base16 {
    @inlinable
    package static func string(_ bytes: some Swift::Collection<Byte>, `case`: ASCII.Case) -> String {
        alphabet(`case`).encode(bytes)
    }

    @inlinable
    package static func string<T: FixedWidthInteger>(_ value: T, prefix: String, `case`: ASCII.Case) -> String {
        let bytes = IETF.RFC.`4648`.BigEndian(value)
        guard !prefix.isEmpty else { return string(bytes, case: `case`) }
        var text = prefix
        text.reserveCapacity(prefix.utf8.count &+ MemoryLayout<T>.size &* 2)
        alphabet(`case`).encode(bytes, into: &text)
        return text
    }
}

extension IETF.RFC.`4648` {
    public typealias Hex = Base16
}
