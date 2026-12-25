public import ASCII_Code

extension IETF.RFC.`4648` {
    @inlinable
    package static func isWhitespace(_ code: ASCII.Code) -> Bool {
        code.isWhitespace || code == .vtab || code == .ff
    }

    @inlinable
    package static func codes<Text: StringProtocol>(
        of string: Text
    ) -> LazyMapCollection<Text.UTF8View, ASCII.Code>? {
        guard string.utf8.allSatisfy({ $0 < 0x80 }) else { return nil }
        return string.utf8.lazy.map { ASCII.Code(unchecked: Byte(bitPattern: $0)) }
    }

    @inlinable
    package static func string(capacity: Int, _ body: ((UInt8) -> Void) -> Void) -> String {
        String(unsafeUninitializedCapacity: capacity) { buffer in
            var count = 0
            body { unit in
                precondition(count < buffer.count)
                unsafe buffer[count] = unit
                count += 1
            }
            return count
        }
    }

    @inlinable
    package static func integer<T: FixedWidthInteger>(
        _ type: T.Type,
        _ body: ((Byte) -> Void) -> Bool
    ) -> T? {
        var value: T = 0
        var count = 0
        let decoded = body { byte in
            value = (value &<< 8) | T(truncatingIfNeeded: byte.bitPattern)
            count += 1
        }
        guard decoded, count == MemoryLayout<T>.size else { return nil }
        return value
    }
}
