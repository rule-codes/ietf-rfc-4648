import ASCII
public import Binary

extension IETF.RFC.`4648` {
    @frozen public enum Base16 {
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

        for i in (0..<nibbleCount).reversed() {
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

    @inlinable
    public static func encode<Bytes: Swift::Collection, Result: RangeReplaceableCollection>(
        _ bytes: Bytes,
        `case`: ASCII.Case = .lower
    ) -> Result where Bytes.Element == Byte, Result.Element == ASCII.Code {
        var result = Result()
        encode(bytes, into: &result, case: `case`)
        return result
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
        decode(bytes, prefix: prefix) { buffer.append($0) }
    }

    @inlinable
    package static func decode<Bytes: Swift::Collection>(
        _ bytes: Bytes,
        prefix: IETF.RFC.`4648`.Base16.Prefix = .accepted,
        emitting emit: (Byte) -> Void
    ) -> Bool where Bytes.Element == ASCII.Code {
        guard !bytes.isEmpty else { return true }

        var iterator = bytes.makeIterator()

        func nextSignificant() -> ASCII.Code? {
            while let code = iterator.next() {
                if !IETF.RFC.`4648`.isWhitespace(code) { return code }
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
                emit(Byte(bitPattern: (highNibble << 4) | lowNibble))
                pending = nextSignificant()
            }
        }

        while let high = pending {
            guard let low = nextSignificant() else { return false }
            guard let highNibble = decode(nibble: high), let lowNibble = decode(nibble: low) else {
                return false
            }
            emit(Byte(bitPattern: (highNibble << 4) | lowNibble))
            pending = nextSignificant()
        }

        return true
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

    @inlinable
    public static func decode(
        _ string: some StringProtocol,
        prefix: IETF.RFC.`4648`.Base16.Prefix = .accepted
    ) -> [Byte]? {
        guard let codes = IETF.RFC.`4648`.codes(of: string) else { return nil }
        return decode(codes, prefix: prefix)
    }

    @inlinable
    public static func decode<Bytes: Swift::Collection, T: FixedWidthInteger>(
        _ bytes: Bytes,
        as type: T.Type = T.self,
        prefix: IETF.RFC.`4648`.Base16.Prefix = .accepted
    ) -> T? where Bytes.Element == ASCII.Code {
        IETF.RFC.`4648`.integer(T.self) { emit in decode(bytes, prefix: prefix, emitting: emit) }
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

    @inlinable
    public func encoded(`case`: ASCII.Case = .lower) -> String {
        IETF.RFC.`4648`.Base16.string(wrapped, case: `case`)
    }

    @inlinable
    public func callAsFunction(`case`: ASCII.Case = .lower) -> String {
        encoded(case: `case`)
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

    @inlinable
    public func decoded(prefix: IETF.RFC.`4648`.Base16.Prefix = .accepted) -> [Byte]? {
        IETF.RFC.`4648`.Base16.decode(wrapped, prefix: prefix)
    }

    @inlinable
    public func decoded<T: FixedWidthInteger>(
        as type: T.Type = T.self,
        prefix: IETF.RFC.`4648`.Base16.Prefix = .accepted
    ) -> T? {
        IETF.RFC.`4648`.Base16.decode(wrapped, as: type, prefix: prefix)
    }
}

extension IETF.RFC.`4648`.Base16.Wrapper where Wrapped: StringProtocol {
    @inlinable
    @discardableResult
    public func decode<Buffer: RangeReplaceableCollection>(
        into buffer: inout Buffer,
        prefix: IETF.RFC.`4648`.Base16.Prefix = .accepted
    ) -> Bool where Buffer.Element == Byte {
        guard let codes = IETF.RFC.`4648`.codes(of: wrapped) else { return false }
        return IETF.RFC.`4648`.Base16.decode(codes, into: &buffer, prefix: prefix)
    }

    @inlinable
    public func decoded(prefix: IETF.RFC.`4648`.Base16.Prefix = .accepted) -> [Byte]? {
        IETF.RFC.`4648`.Base16.decode(wrapped, prefix: prefix)
    }

    @inlinable
    public func decoded<T: FixedWidthInteger>(
        as type: T.Type = T.self,
        prefix: IETF.RFC.`4648`.Base16.Prefix = .accepted
    ) -> T? {
        guard let codes = IETF.RFC.`4648`.codes(of: wrapped) else { return nil }
        return IETF.RFC.`4648`.Base16.decode(codes, as: type, prefix: prefix)
    }
}

extension IETF.RFC.`4648`.Base16 {
    @inlinable
    package static func encode<Bytes: Swift::Collection>(
        _ bytes: Bytes,
        `case`: ASCII.Case,
        emitting emit: (ASCII.Code) -> Void
    ) where Bytes.Element == Byte {
        for byte in bytes {
            guard let high = ASCII.Hexadecimal.code(byte.bitPattern >> 4, case: `case`),
                let low = ASCII.Hexadecimal.code(byte.bitPattern & 0x0F, case: `case`)
            else {
                preconditionFailure("a nibble is always a valid hexadecimal digit")
            }
            emit(high)
            emit(low)
        }
    }

    @inlinable
    package static func string<Bytes: Swift::Collection>(
        _ bytes: Bytes,
        prefix: String = "",
        `case`: ASCII.Case
    ) -> String where Bytes.Element == Byte {
        IETF.RFC.`4648`.string(capacity: prefix.utf8.count + bytes.count * 2) { emit in
            for unit in prefix.utf8 { emit(unit) }
            encode(bytes, case: `case`) { emit($0.underlying) }
        }
    }
}

extension IETF.RFC.`4648` {
    public typealias Hex = Base16
}
