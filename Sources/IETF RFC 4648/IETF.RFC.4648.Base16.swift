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
        case: .insensitive
    )

    public static let encodingTableUppercase = IETF.RFC.`4648`.EncodingTable(
        encode: (0...15).map { nibble in
            guard let code = ASCII.Hexadecimal.code(UInt8(nibble), case: .upper) else {
                preconditionFailure("0...15 are all valid hexadecimal digits")
            }
            return code
        },
        case: .insensitive
    )
}

extension IETF.RFC.`4648`.Base16 {
    @inlinable
    public static func encode<Buffer: RangeReplaceableCollection, T: FixedWidthInteger>(
        _ value: T,
        into buffer: inout Buffer,
        `case`: ASCII.Case = .lower,
        width: IETF.RFC.`4648`.Base16.Width = .full
    ) where Buffer.Element == ASCII.Code {
        let nibbleCount = T.bitWidth / 4

        var foundNonZero = false

        (0..<nibbleCount).reversed().forEach { i in
            let nibble = Int((value >> (i * 4)) & 0x0F)

            guard let code = ASCII.Hexadecimal.code(UInt8(nibble), case: `case`)
            else {
                preconditionFailure("a masked nibble is always a valid hexadecimal digit")
            }

            if width == .minimal {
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
                width: .full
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
        nibble.hexValue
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
        var codes: [ASCII.Code] = []
        for unit in string.utf8 {
            guard let code = try? ASCII.Code(Byte(bitPattern: unit)) else {
                return nil
            }
            codes.append(code)
        }
        return decode(codes, prefix: prefix)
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
        let codes: [ASCII.Code] = IETF.RFC.`4648`.Base16.encode(wrapped, case: `case`)
        return String(decoding: codes.map({ $0.underlying }), as: UTF8.self)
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
        var codes: [ASCII.Code] = []
        for unit in wrapped.utf8 {
            guard let code = try? ASCII.Code(Byte(bitPattern: unit)) else {
                return false
            }
            codes.append(code)
        }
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
        var codes: [ASCII.Code] = []
        for unit in wrapped.utf8 {
            guard let code = try? ASCII.Code(Byte(bitPattern: unit)) else {
                return nil
            }
            codes.append(code)
        }
        return IETF.RFC.`4648`.Base16.decode(codes, as: type, prefix: prefix)
    }
}

extension IETF.RFC.`4648` {
    public typealias Hex = Base16
}
