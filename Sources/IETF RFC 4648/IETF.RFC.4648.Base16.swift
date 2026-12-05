import ASCII
public import Binary

extension IETF.RFC.`4648` {
    public enum Base16 {
    }
}

extension IETF.RFC.`4648`.Base16 {
}

extension IETF.RFC.`4648`.Base16 {
    public static let encodingTable = IETF.RFC.`4648`.EncodingTable(
        encode: (0...15).map { nibble in
            guard let code = ASCII.Hexadecimal.code(UInt8(nibble), case: .lower) else {
                preconditionFailure("0...15 are all valid hexadecimal digits")
            }
            return code
        },
        case: .ignored
    )

    public static let encodingTableUppercase = IETF.RFC.`4648`.EncodingTable(
        encode: (0...15).map { nibble in
            guard let code = ASCII.Hexadecimal.code(UInt8(nibble), case: .upper) else {
                preconditionFailure("0...15 are all valid hexadecimal digits")
            }
            return code
        },
        case: .ignored
    )
}

extension IETF.RFC.`4648`.Base16 {
    @inlinable
    public static func encode<Buffer: RangeReplaceableCollection, T: FixedWidthInteger>(
        _ value: T,
        into buffer: inout Buffer,
        `case`: ASCII.Case = .lower,
        width: IETF.RFC.`4648`.Base16.Width = .fixed
    ) where Buffer.Element == ASCII.Code {
        let nibbleCount = T.bitWidth / 4

        var foundNonZero = false

        (0..<nibbleCount).reversed().forEach { i in
            let nibble = Int((value >> (i * 4)) & 0x0F)

            guard let code = ASCII.Hexadecimal.code(UInt8(nibble), case: `case`)
            else {
                preconditionFailure("a masked nibble is always a valid hexadecimal digit")
            }

            if width == .trimmed {
                if nibble != 0 {
                    foundNonZero = true
                }

                if foundNonZero || i == 0 {
                    buffer.append(code)
                }
            } else {
                buffer.append(code)
            }
        }
    }

    @available(
        *,
        deprecated,
        message: "rewrite: encode($0, into: $1, case: $2 ? .upper : .lower, width: $3 ? .trimmed : .fixed)"
    )
    @inlinable
    public static func encode<Buffer: RangeReplaceableCollection, T: FixedWidthInteger>(
        _ value: T,
        into buffer: inout Buffer,
        uppercase: Bool,
        suppressLeadingZeros: Bool
    ) where Buffer.Element == ASCII.Code {
        encode(
            value,
            into: &buffer,
            case: uppercase ? .upper : .lower,
            width: suppressLeadingZeros ? .trimmed : .fixed
        )
    }

    @available(*, deprecated, message: "rewrite: encode($0, into: $1, case: $2 ? .upper : .lower)")
    @inlinable
    public static func encode<Buffer: RangeReplaceableCollection, T: FixedWidthInteger>(
        _ value: T,
        into buffer: inout Buffer,
        uppercase: Bool
    ) where Buffer.Element == ASCII.Code {
        encode(value, into: &buffer, case: uppercase ? .upper : .lower)
    }

    @available(*, deprecated, message: "rewrite: encode($0, into: $1, width: $2 ? .trimmed : .fixed)")
    @inlinable
    public static func encode<Buffer: RangeReplaceableCollection, T: FixedWidthInteger>(
        _ value: T,
        into buffer: inout Buffer,
        suppressLeadingZeros: Bool
    ) where Buffer.Element == ASCII.Code {
        encode(value, into: &buffer, width: suppressLeadingZeros ? .trimmed : .fixed)
    }

    @inlinable
    public static func encode<Bytes: Swift::Collection, Buffer: RangeReplaceableCollection>(
        _ bytes: Bytes,
        into buffer: inout Buffer,
        `case`: ASCII.Case = .lower
    ) where Bytes.Element == Byte, Buffer.Element == ASCII.Code {
        for byte in bytes {
            encode(
                byte.bitPattern,
                into: &buffer,
                case: `case`,
                width: .fixed
            )
        }
    }

    @available(*, deprecated, message: "rewrite: encode($0, into: $1, case: $2 ? .upper : .lower)")
    @inlinable
    public static func encode<Bytes: Swift::Collection, Buffer: RangeReplaceableCollection>(
        _ bytes: Bytes,
        into buffer: inout Buffer,
        uppercase: Bool
    ) where Bytes.Element == Byte, Buffer.Element == ASCII.Code {
        encode(bytes, into: &buffer, case: uppercase ? .upper : .lower)
    }

    @inlinable
    public static func encode<Bytes: Swift::Collection, Result: RangeReplaceableCollection>(
        _ bytes: Bytes,
        `case`: ASCII.Case = .lower
    ) -> Result where Bytes.Element == Byte, Result.Element == ASCII.Code {
        var result = Result()
        encode(bytes, into: &result, case: `case`)
        return result
    }

    @available(*, deprecated, message: "rewrite: encode($0, case: $1 ? .upper : .lower)")
    @inlinable
    public static func encode<Bytes: Swift::Collection, Result: RangeReplaceableCollection>(
        _ bytes: Bytes,
        uppercase: Bool
    ) -> Result where Bytes.Element == Byte, Result.Element == ASCII.Code {
        encode(bytes, case: uppercase ? .upper : .lower)
    }
}

extension IETF.RFC.`4648`.Base16 {
    @inlinable
    public static func decode(nibble: ASCII.Code) -> UInt8? {
        ASCII.Hexadecimal.value(nibble)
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
        prefix: IETF.RFC.`4648`.Base16.Prefix = .accepted
    ) -> Bool where Bytes.Element == ASCII.Code, Buffer.Element == Byte {
        guard !bytes.isEmpty else { return true }

        var iterator = bytes.makeIterator()

        func nextSignificant() -> ASCII.Code? {
            while let code = iterator.next() {
                if !code.isWhitespace { return code }
            }
            return nil
        }

        var pending = nextSignificant()

        if prefix == .accepted, let first = pending, first == ASCII.Code.`0` {
            guard let second = nextSignificant() else {
                return false
            }
            if second == ASCII.Code.x || second == ASCII.Code.X {
                pending = nextSignificant()
            } else {
                guard let highNibble = decode(nibble: first), let lowNibble = decode(nibble: second)
                else {
                    return false
                }
                buffer.append(Byte(bitPattern: (highNibble << 4) | lowNibble))
                pending = nextSignificant()
            }
        }

        while let high = pending {
            guard let low = nextSignificant() else { return false }
            guard let highNibble = decode(nibble: high), let lowNibble = decode(nibble: low) else {
                return false
            }
            buffer.append(Byte(bitPattern: (highNibble << 4) | lowNibble))
            pending = nextSignificant()
        }

        return true
    }

    @available(*, deprecated, message: "rewrite: decode($0, into: $1, prefix: $2 ? .accepted : .rejected)")
    @inlinable
    @discardableResult
    public static func decode<Bytes: Swift::Collection, Buffer: RangeReplaceableCollection>(
        _ bytes: Bytes,
        into buffer: inout Buffer,
        skipPrefix: Bool
    ) -> Bool where Bytes.Element == ASCII.Code, Buffer.Element == Byte {
        decode(bytes, into: &buffer, prefix: skipPrefix ? .accepted : .rejected)
    }

    @inlinable
    public static func decode<Bytes: Swift::Collection>(
        _ bytes: Bytes,
        prefix: IETF.RFC.`4648`.Base16.Prefix = .accepted
    ) -> [Byte]? where Bytes.Element == ASCII.Code {
        var result: [Byte] = []
        result.reserveCapacity(bytes.count / 2)
        guard decode(bytes, into: &result, prefix: prefix) else { return nil }
        return result
    }

    @available(*, deprecated, message: "rewrite: decode($0, prefix: $1 ? .accepted : .rejected)")
    @inlinable
    public static func decode<Bytes: Swift::Collection>(
        _ bytes: Bytes,
        skipPrefix: Bool
    ) -> [Byte]? where Bytes.Element == ASCII.Code {
        decode(bytes, prefix: skipPrefix ? .accepted : .rejected)
    }

    @inlinable
    public static func decode(
        _ string: some StringProtocol,
        prefix: IETF.RFC.`4648`.Base16.Prefix = .accepted
    ) -> [Byte]? {
        var codes: [ASCII.Code] = []
        for unit in string.utf8 {
            guard let code = try? ASCII.Code(Byte(bitPattern: unit)) else {
                return nil
            }
            codes.append(code)
        }
        return decode(codes, prefix: prefix)
    }

    @available(*, deprecated, message: "rewrite: decode($0, prefix: $1 ? .accepted : .rejected)")
    @inlinable
    public static func decode(_ string: some StringProtocol, skipPrefix: Bool) -> [Byte]? {
        decode(string, prefix: skipPrefix ? .accepted : .rejected)
    }

    @inlinable
    public static func decode<Bytes: Swift::Collection, T: FixedWidthInteger>(
        _ bytes: Bytes,
        as type: T.Type = T.self,
        prefix: IETF.RFC.`4648`.Base16.Prefix = .accepted
    ) -> T? where Bytes.Element == ASCII.Code {
        guard let decodedBytes = decode(bytes, prefix: prefix) else { return nil }
        return T(bytes: decodedBytes, endianness: .big)
    }

    @available(*, deprecated, message: "rewrite: decode($0, as: $1, prefix: $2 ? .accepted : .rejected)")
    @inlinable
    public static func decode<Bytes: Swift::Collection, T: FixedWidthInteger>(
        _ bytes: Bytes,
        as type: T.Type = T.self,
        skipPrefix: Bool
    ) -> T? where Bytes.Element == ASCII.Code {
        decode(bytes, as: type, prefix: skipPrefix ? .accepted : .rejected)
    }
}

extension IETF.RFC.`4648`.Base16.Wrapper where Wrapped: Swift::Collection, Wrapped.Element == Byte {
    @inlinable
    public func encode<Buffer: RangeReplaceableCollection>(
        into buffer: inout Buffer,
        `case`: ASCII.Case = .lower
    ) where Buffer.Element == ASCII.Code {
        IETF.RFC.`4648`.Base16.encode(wrapped, into: &buffer, case: `case`)
    }

    @available(*, deprecated, message: "rewrite: encode(into: $0, case: $1 ? .upper : .lower)")
    @inlinable
    public func encode<Buffer: RangeReplaceableCollection>(
        into buffer: inout Buffer,
        uppercase: Bool
    ) where Buffer.Element == ASCII.Code {
        encode(into: &buffer, case: uppercase ? .upper : .lower)
    }

    @inlinable
    public func encoded(`case`: ASCII.Case = .lower) -> String {
        let codes: [ASCII.Code] = IETF.RFC.`4648`.Base16.encode(wrapped, case: `case`)
        return String(decoding: codes.map({ $0.underlying }), as: UTF8.self)
    }

    @available(*, deprecated, message: "rewrite: encoded(case: $0 ? .upper : .lower)")
    @inlinable
    public func encoded(uppercase: Bool) -> String {
        encoded(case: uppercase ? .upper : .lower)
    }

    @inlinable
    public func callAsFunction(`case`: ASCII.Case = .lower) -> String {
        encoded(case: `case`)
    }

    @available(*, deprecated, message: "rewrite: callAsFunction(case: $0 ? .upper : .lower)")
    @inlinable
    public func callAsFunction(uppercase: Bool) -> String {
        callAsFunction(case: uppercase ? .upper : .lower)
    }
}

extension IETF.RFC.`4648`.Base16.Wrapper where Wrapped: Swift::Collection, Wrapped.Element == ASCII.Code {
    @inlinable
    @discardableResult
    public func decode<Buffer: RangeReplaceableCollection>(
        into buffer: inout Buffer,
        prefix: IETF.RFC.`4648`.Base16.Prefix = .accepted
    ) -> Bool where Buffer.Element == Byte {
        IETF.RFC.`4648`.Base16.decode(wrapped, into: &buffer, prefix: prefix)
    }

    @available(*, deprecated, message: "rewrite: decode(into: $0, prefix: $1 ? .accepted : .rejected)")
    @inlinable
    @discardableResult
    public func decode<Buffer: RangeReplaceableCollection>(
        into buffer: inout Buffer,
        skipPrefix: Bool
    ) -> Bool where Buffer.Element == Byte {
        decode(into: &buffer, prefix: skipPrefix ? .accepted : .rejected)
    }

    @inlinable
    public func decoded(prefix: IETF.RFC.`4648`.Base16.Prefix = .accepted) -> [Byte]? {
        IETF.RFC.`4648`.Base16.decode(wrapped, prefix: prefix)
    }

    @available(*, deprecated, message: "rewrite: decoded(prefix: $0 ? .accepted : .rejected)")
    @inlinable
    public func decoded(skipPrefix: Bool) -> [Byte]? {
        decoded(prefix: skipPrefix ? .accepted : .rejected)
    }

    @inlinable
    public func decoded<T: FixedWidthInteger>(
        as type: T.Type = T.self,
        prefix: IETF.RFC.`4648`.Base16.Prefix = .accepted
    ) -> T? {
        IETF.RFC.`4648`.Base16.decode(wrapped, as: type, prefix: prefix)
    }

    @available(*, deprecated, message: "rewrite: decoded(as: $0, prefix: $1 ? .accepted : .rejected)")
    @inlinable
    public func decoded<T: FixedWidthInteger>(as type: T.Type = T.self, skipPrefix: Bool) -> T? {
        decoded(as: type, prefix: skipPrefix ? .accepted : .rejected)
    }
}

extension IETF.RFC.`4648`.Base16.Wrapper where Wrapped: StringProtocol {
    @inlinable
    @discardableResult
    public func decode<Buffer: RangeReplaceableCollection>(
        into buffer: inout Buffer,
        prefix: IETF.RFC.`4648`.Base16.Prefix = .accepted
    ) -> Bool where Buffer.Element == Byte {
        var codes: [ASCII.Code] = []
        for unit in wrapped.utf8 {
            guard let code = try? ASCII.Code(Byte(bitPattern: unit)) else {
                return false
            }
            codes.append(code)
        }
        return IETF.RFC.`4648`.Base16.decode(codes, into: &buffer, prefix: prefix)
    }

    @available(*, deprecated, message: "rewrite: decode(into: $0, prefix: $1 ? .accepted : .rejected)")
    @inlinable
    @discardableResult
    public func decode<Buffer: RangeReplaceableCollection>(
        into buffer: inout Buffer,
        skipPrefix: Bool
    ) -> Bool where Buffer.Element == Byte {
        decode(into: &buffer, prefix: skipPrefix ? .accepted : .rejected)
    }

    @inlinable
    public func decoded(prefix: IETF.RFC.`4648`.Base16.Prefix = .accepted) -> [Byte]? {
        IETF.RFC.`4648`.Base16.decode(wrapped, prefix: prefix)
    }

    @available(*, deprecated, message: "rewrite: decoded(prefix: $0 ? .accepted : .rejected)")
    @inlinable
    public func decoded(skipPrefix: Bool) -> [Byte]? {
        decoded(prefix: skipPrefix ? .accepted : .rejected)
    }

    @inlinable
    public func decoded<T: FixedWidthInteger>(
        as type: T.Type = T.self,
        prefix: IETF.RFC.`4648`.Base16.Prefix = .accepted
    ) -> T? {
        var codes: [ASCII.Code] = []
        for unit in wrapped.utf8 {
            guard let code = try? ASCII.Code(Byte(bitPattern: unit)) else {
                return nil
            }
            codes.append(code)
        }
        return IETF.RFC.`4648`.Base16.decode(codes, as: type, prefix: prefix)
    }

    @available(*, deprecated, message: "rewrite: decoded(as: $0, prefix: $1 ? .accepted : .rejected)")
    @inlinable
    public func decoded<T: FixedWidthInteger>(as type: T.Type = T.self, skipPrefix: Bool) -> T? {
        decoded(as: type, prefix: skipPrefix ? .accepted : .rejected)
    }
}

extension IETF.RFC.`4648` {
    public typealias Hex = Base16
}
