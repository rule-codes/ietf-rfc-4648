public import ASCII_Code

extension IETF.RFC.`4648` {

    @inlinable
    package static func encodeBase64<Bytes: Swift::Collection>(
        _ bytes: Bytes,
        table: [ASCII.Code],
        padding: IETF.RFC.`4648`.Padding,
        _ emit: (ASCII.Code) -> Void
    ) where Bytes.Element == Byte {
        guard !bytes.isEmpty else { return }

        var iterator = bytes.makeIterator()

        while let b1Byte = iterator.next() {

            let b1 = b1Byte.bitPattern
            let b2 = iterator.next()?.bitPattern
            let b3 = iterator.next()?.bitPattern

            emit(table[Int((b1 >> 2) & 0x3F)])

            let c2 = ((b1 << 4) | ((b2 ?? 0) >> 4)) & 0x3F
            emit(table[Int(c2)])

            guard let b2 else {
                if padding == .included {
                    emit(IETF.RFC.`4648`.padding)
                    emit(IETF.RFC.`4648`.padding)
                }
                break
            }

            let c3 = ((b2 << 2) | ((b3 ?? 0) >> 6)) & 0x3F
            emit(table[Int(c3)])

            guard let b3 else {
                if padding == .included {
                    emit(IETF.RFC.`4648`.padding)
                }
                break
            }

            emit(table[Int(b3 & 0x3F)])
        }
    }

    @inlinable
    @discardableResult
    package static func decodeBase64<Bytes: Swift::Collection>(
        _ bytes: Bytes,
        decodeTable: [UInt8?],
        padding: IETF.RFC.`4648`.Padding.Requirement,
        strictness: IETF.RFC.`4648`.Strictness = .strict,
        _ emit: (Byte) -> Void
    ) -> Bool where Bytes.Element == ASCII.Code {
        guard !bytes.isEmpty else { return true }

        var iterator = bytes.makeIterator()
        var values = IETF.RFC.`4648`.Group()

        func onlyTrailingWhitespaceRemains() -> Bool {
            while let code = iterator.next() {
                if strictness.rejectWhitespace || !IETF.RFC.`4648`.isWhitespace(code) { return false }
            }
            return true
        }

        while true {
            values.removeAll()
            var paddingCount = 0

            while values.count + paddingCount < 4 {
                guard let code = iterator.next() else { break }
                if code == IETF.RFC.`4648`.padding {
                    paddingCount += 1
                    continue
                }
                if IETF.RFC.`4648`.isWhitespace(code) {
                    if strictness.rejectWhitespace { return false }
                    continue
                }

                if paddingCount > 0 { return false }
                let index = Int(code.underlying)
                guard index < decodeTable.count, let value = decodeTable[index] else { return false }
                values.append(value)
            }

            let totalChars = values.count + paddingCount

            if totalChars == 0 { break }

            if paddingCount > 0 && padding == .omitted { return false }

            if padding == .included || paddingCount > 0 {

                if totalChars != 4 { return false }
            }

            if values.isEmpty { return false }

            guard values.count >= 2 else { return false }

            if strictness.rejectNonzeroTrailingBits {
                switch values.count {
                case 2 where (values[1] & 0x0F) != 0: return false
                case 3 where (values[2] & 0x03) != 0: return false
                default: break
                }
            }

            emit(Byte(bitPattern: (values[0] << 2) | (values[1] >> 4)))

            if values.count >= 3 {

                emit(Byte(bitPattern: (values[1] << 4) | (values[2] >> 2)))

                if values.count >= 4 {

                    emit(Byte(bitPattern: (values[2] << 6) | values[3]))
                }
            }

            if values.count < 4 {

                return onlyTrailingWhitespaceRemains()
            }
        }

        return true
    }
}

extension IETF.RFC.`4648` {

    @inlinable
    package static func encodeBase32<Bytes: Swift::Collection>(
        _ bytes: Bytes,
        table: [ASCII.Code],
        padding: IETF.RFC.`4648`.Padding,
        _ emit: (ASCII.Code) -> Void
    ) where Bytes.Element == Byte {
        guard !bytes.isEmpty else { return }

        var iterator = bytes.makeIterator()

        while let b1Byte = iterator.next() {

            let b1 = b1Byte.bitPattern
            let b2 = iterator.next()?.bitPattern
            let b3 = iterator.next()?.bitPattern
            let b4 = iterator.next()?.bitPattern
            let b5 = iterator.next()?.bitPattern

            emit(table[Int((b1 >> 3) & 0x1F)])

            let c2 = ((b1 << 2) | ((b2 ?? 0) >> 6)) & 0x1F
            emit(table[Int(c2)])

            guard let b2 else {
                if padding == .included {
                    for _ in 0..<6 { emit(IETF.RFC.`4648`.padding) }
                }
                break
            }

            emit(table[Int((b2 >> 1) & 0x1F)])

            let c4 = ((b2 << 4) | ((b3 ?? 0) >> 4)) & 0x1F
            emit(table[Int(c4)])

            guard let b3 else {
                if padding == .included {
                    for _ in 0..<4 { emit(IETF.RFC.`4648`.padding) }
                }
                break
            }

            let c5 = ((b3 << 1) | ((b4 ?? 0) >> 7)) & 0x1F
            emit(table[Int(c5)])

            guard let b4 else {
                if padding == .included {
                    for _ in 0..<3 { emit(IETF.RFC.`4648`.padding) }
                }
                break
            }

            emit(table[Int((b4 >> 2) & 0x1F)])

            let c7 = ((b4 << 3) | ((b5 ?? 0) >> 5)) & 0x1F
            emit(table[Int(c7)])

            guard let b5 else {
                if padding == .included {
                    emit(IETF.RFC.`4648`.padding)
                }
                break
            }

            emit(table[Int(b5 & 0x1F)])
        }
    }

    @inlinable
    @discardableResult
    package static func decodeBase32<Bytes: Swift::Collection>(
        _ bytes: Bytes,
        decodeTable: [UInt8?],
        padding: IETF.RFC.`4648`.Padding.Requirement,
        strictness: IETF.RFC.`4648`.Strictness = .strict,
        _ emit: (Byte) -> Void
    ) -> Bool where Bytes.Element == ASCII.Code {
        guard !bytes.isEmpty else { return true }

        var iterator = bytes.makeIterator()
        var values = IETF.RFC.`4648`.Group()

        func onlyTrailingWhitespaceRemains() -> Bool {
            while let code = iterator.next() {
                if strictness.rejectWhitespace || !IETF.RFC.`4648`.isWhitespace(code) { return false }
            }
            return true
        }

        while true {
            values.removeAll()
            var paddingCount = 0

            while values.count + paddingCount < 8 {
                guard let code = iterator.next() else { break }
                if code == IETF.RFC.`4648`.padding {
                    paddingCount += 1
                    continue
                }
                if IETF.RFC.`4648`.isWhitespace(code) {
                    if strictness.rejectWhitespace { return false }
                    continue
                }

                if paddingCount > 0 { return false }
                let index = Int(code.underlying)
                guard index < decodeTable.count, let value = decodeTable[index] else { return false }
                values.append(value)
            }

            let totalChars = values.count + paddingCount

            if totalChars == 0 { break }

            if paddingCount > 0 && padding == .omitted { return false }

            if padding == .included || paddingCount > 0 {

                if totalChars != 8 { return false }
            }

            if values.isEmpty { return false }

            guard
                values.count == 2 || values.count == 4 || values.count == 5
                    || values.count == 7 || values.count == 8
            else { return false }

            if strictness.rejectNonzeroTrailingBits {
                switch values.count {
                case 2 where (values[1] & 0x03) != 0: return false
                case 4 where (values[3] & 0x0F) != 0: return false
                case 5 where (values[4] & 0x01) != 0: return false
                case 7 where (values[6] & 0x07) != 0: return false
                default: break
                }
            }

            emit(Byte(bitPattern: (values[0] << 3) | (values[1] >> 2)))

            if values.count >= 4 {

                emit(
                    Byte(bitPattern: (values[1] << 6) | (values[2] << 1) | (values[3] >> 4))
                )
            }

            if values.count >= 5 {

                emit(Byte(bitPattern: (values[3] << 4) | (values[4] >> 1)))
            }

            if values.count >= 7 {

                emit(
                    Byte(bitPattern: (values[4] << 7) | (values[5] << 2) | (values[6] >> 3))
                )
            }

            if values.count >= 8 {

                emit(Byte(bitPattern: (values[6] << 5) | values[7]))
            }

            if values.count < 8 {

                return onlyTrailingWhitespaceRemains()
            }
        }

        return true
    }
}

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
