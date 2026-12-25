import ASCII_Code
import Binary
import Cardinal
import Ordinal

extension IETF.RFC.`4648` {

    @usableFromInline
    struct Decoder {

        let width: EncodingTable.Width

        let strictness: Strictness

        let padding: Padding.Requirement

        var word: UInt64 = 0

        var values = 0

        var pads = 0

        var ended = false

        var position = 0

        var last: (code: UInt8, position: Int) = (0, 0)

        @usableFromInline
        var filled = 0

        @usableFromInline
        var failure: IETF.RFC.`4648`.Error?

        @usableFromInline
        init(width: EncodingTable.Width, strictness: Strictness, padding: Padding.Requirement) {
            self.width = width
            self.strictness = strictness
            self.padding = padding
        }
    }
}

extension IETF.RFC.`4648`.Decoder {

    @usableFromInline
    mutating func read(
        _ input: UnsafeRawBufferPointer,
        into output: UnsafeMutableRawBufferPointer,
        table: borrowing IETF.RFC.`4648`.EncodingTable
    ) {
        table.values.withUnsafeBufferPointer { table in
            guard let table = table.baseAddress else { return }
            unsafe read(input, into: output, table: table)
        }
    }

    private mutating func read(
        _ input: UnsafeRawBufferPointer,
        into output: UnsafeMutableRawBufferPointer,
        table: UnsafePointer<UInt32>
    ) {
        guard failure == nil, let source = input.baseAddress else { return }
        var offset = 0
        while offset < input.count {
            if values == 0, pads == 0, !ended {
                let read =
                    switch width {
                    case .sextet:
                        unsafe IETF.RFC.`4648`.Group<6>.read(source + offset, input.count - offset, into: output, &filled, table: table)

                    case .quintet:
                        unsafe IETF.RFC.`4648`.Group<5>.read(source + offset, input.count - offset, into: output, &filled, table: table)
                    }
                position += read
                offset += read
            }
            let gathered = unsafe gather(source + offset, input.count - offset, into: output, table: table)
            offset += gathered
            if offset == input.count || gathered > 0 && values == 0 { continue }
            let closed = unsafe close(source + offset, input.count - offset, into: output)
            guard failure == nil else { return }
            position += closed
            offset += closed
        }
    }

    @usableFromInline
    mutating func finish(into output: UnsafeMutableRawBufferPointer) {
        guard failure == nil, !ended, values + pads > 0 else { return }
        guard pads == 0, padding != .included || values == width.characters, isWhole else {
            failure = .length(Cardinal(UInt(position)))
            return
        }
        guard !hasTrailingBits else { return refuse(last.code, at: last.position) }
        unsafe emit(into: output)
    }
}

extension IETF.RFC.`4648`.Decoder {

    private var isWhole: Bool { values > 0 && values * width.bits % 8 < width.bits }

    private var hasTrailingBits: Bool {
        strictness.rejectNonzeroTrailingBits && word << UInt64(values * width.bits / 8 * 8) != 0
    }

    private mutating func refuse(_ code: UInt8, at position: Int) {
        failure = .character(Byte(bitPattern: code), at: Ordinal(UInt(position)))
    }

    private mutating func gather(
        _ source: UnsafeRawPointer,
        _ length: Int,
        into output: UnsafeMutableRawBufferPointer,
        table: UnsafePointer<UInt32>
    ) -> Int {
        guard pads == 0, !ended else { return 0 }
        let bits = width.bits
        let count = min(length, width.characters - values)
        var word = word
        var shift = 64 - bits * values
        var read = 0
        while read < count {
            let code = unsafe source.load(fromByteOffset: read, as: UInt8.self)
            let value = unsafe table[Int(code)]
            guard value != .max else { break }
            shift &-= bits
            word |= UInt64(value) &<< UInt64(shift)
            last = (code, position &+ read)
            read &+= 1
        }
        self.word = word
        values += read
        position += read
        if values == width.characters { unsafe emit(into: output) }
        return read
    }

    private mutating func close(
        _ source: UnsafeRawPointer,
        _ length: Int,
        into output: UnsafeMutableRawBufferPointer
    ) -> Int {
        let pad = IETF.RFC.`4648`.padding.underlying
        let code = unsafe source.load(as: UInt8.self)
        guard code == pad, !ended, padding != .omitted, isWhole else {
            if strictness.rejectWhitespace || !Self.isWhitespace(code) { refuse(code, at: position) }
            return 1
        }
        guard !hasTrailingBits else {
            refuse(last.code, at: last.position)
            return 0
        }
        let count = min(length, width.characters - values - pads)
        var read = 0
        while read < count, unsafe source.load(fromByteOffset: read, as: UInt8.self) == pad { read += 1 }
        pads += read
        if values + pads == width.characters {
            unsafe emit(into: output)
            ended = true
        }
        return read
    }

    private static func isWhitespace(_ code: UInt8) -> Bool {
        code < 0x80 && IETF.RFC.`4648`.isWhitespace(ASCII.Code(code))
    }

    private mutating func emit(into output: UnsafeMutableRawBufferPointer) {
        let count = values * width.bits / 8
        precondition(count <= output.count - filled)
        for place in 0..<count {
            unsafe output[filled + place] = UInt8(truncatingIfNeeded: word >> UInt64(56 - 8 * place))
        }
        filled += count
        word = 0
        values = 0
        pads = 0
    }
}
