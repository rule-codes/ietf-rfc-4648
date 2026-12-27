import ASCII
import Binary
import Cardinal
import IETF_RFC_4648
import Ordinal
import Testing

private typealias RFC = IETF.RFC.`4648`

private func refused(_ code: UInt8, at place: Ordinal) -> IETF.RFC.`4648`.Error {
    .character(Byte(bitPattern: code), at: place)
}

private struct Seeded: RandomNumberGenerator {
    var state: UInt64

    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var value = state
        value = (value ^ (value >> 30)) &* 0xBF58_476D_1CE4_E5B9
        value = (value ^ (value >> 27)) &* 0x94D0_49BB_1331_11EB
        return value ^ (value >> 31)
    }
}

private struct Reference {
    let alphabet: [UInt8]
    let ignoresCase: Bool

    var bits: Int { alphabet.count == 64 ? 6 : 5 }
    var group: Int { alphabet.count == 64 ? 4 : 8 }

    func encode(_ bytes: [UInt8], padding: RFC.Padding) -> [UInt8] {
        let digits = bytes.flatMap { byte in (0..<8).map { byte >> (7 - $0) & 1 } }
        var text = stride(from: 0, to: digits.count, by: bits).map { start in
            alphabet[Int((0..<bits).reduce(0) { $0 << 1 | (start + $1 < digits.count ? digits[start + $1] : 0) })]
        }
        while padding == .included, !text.count.isMultiple(of: group) { text.append(0x3D) }
        return text
    }

    func value(_ code: UInt8) -> UInt8? {
        let upper = ignoresCase && (0x61...0x7A).contains(code) ? code - 0x20 : code
        return alphabet.firstIndex(of: upper).map(UInt8.init)
    }

    func decode(_ text: [UInt8], strictness: RFC.Strictness, padding: RFC.Padding.Requirement) -> (bytes: [UInt8], whole: Bool) {
        var rest = text[...]
        var output: [UInt8] = []
        let whitespace: Set<UInt8> = [0x20, 0x09, 0x0A, 0x0B, 0x0C, 0x0D]
        while true {
            var values: [UInt8] = []
            var pads = 0
            while values.count + pads < group, let code = rest.popFirst() {
                if code == 0x3D {
                    pads += 1
                } else if whitespace.contains(code) {
                    if strictness.rejectWhitespace { return (output, false) }
                } else if pads > 0 {
                    return (output, false)
                } else if let value = value(code) {
                    values.append(value)
                } else {
                    return (output, false)
                }
            }
            let total = values.count + pads
            if total == 0 { return (output, true) }
            if pads > 0, padding == .omitted { return (output, false) }
            if padding == .included || pads > 0, total != group { return (output, false) }
            guard (group == 4 ? [2, 3, 4] : [2, 4, 5, 7, 8]).contains(values.count) else { return (output, false) }
            let digits = values.flatMap { value in (0..<bits).map { value >> (bits - 1 - $0) & 1 } }
            let count = digits.count / 8
            if strictness.rejectNonzeroTrailingBits, digits[(count * 8)...].contains(1) { return (output, false) }
            output += (0..<count).map { byte in digits[(byte * 8)..<(byte * 8 + 8)].reduce(0) { $0 << 1 | $1 } }
            if values.count < group {
                return (output, rest.allSatisfy { !strictness.rejectWhitespace && whitespace.contains($0) })
            }
        }
    }
}

private enum Form: CaseIterable, CustomTestStringConvertible {
    case base64, url, base32, hex

    var testDescription: String { "\(self)" }

    var reference: Reference {
        switch self {
        case .base64: Reference(alphabet: Array("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/".utf8), ignoresCase: false)
        case .url: Reference(alphabet: Array("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_".utf8), ignoresCase: false)
        case .base32: Reference(alphabet: Array("ABCDEFGHIJKLMNOPQRSTUVWXYZ234567".utf8), ignoresCase: true)
        case .hex: Reference(alphabet: Array("0123456789ABCDEFGHIJKLMNOPQRSTUV".utf8), ignoresCase: true)
        }
    }

    func length(_ count: Int, _ padding: RFC.Padding) -> Cardinal? {
        let count = Cardinal(UInt(count))
        return switch self {
        case .base64: RFC.Base64.length(encoding: count, padding: padding)
        case .url: RFC.Base64.URL.length(encoding: count, padding: padding)
        case .base32: RFC.Base32.length(encoding: count, padding: padding)
        case .hex: RFC.Base32.Hex.length(encoding: count, padding: padding)
        }
    }

    func capacity(_ count: Int) -> Int {
        let count = Cardinal(UInt(count))
        let capacity =
            switch self {
            case .base64: RFC.Base64.capacity(decoding: count)
            case .url: RFC.Base64.URL.capacity(decoding: count)
            case .base32: RFC.Base32.capacity(decoding: count)
            case .hex: RFC.Base32.Hex.capacity(decoding: count)
            }
        return Int(clamping: capacity)
    }

    func text(_ bytes: some Swift.Collection<Byte>, _ padding: RFC.Padding) -> String {
        switch self {
        case .base64: String.base64(bytes, padding: padding)
        case .url: String.base64URL(bytes, padding: padding)
        case .base32: String.base32(bytes, padding: padding)
        case .hex: String.base32Hex(bytes, padding: padding)
        }
    }

    func append(_ bytes: some Swift.Collection<Byte>, to buffer: inout [ASCII.Code], _ padding: RFC.Padding) {
        switch self {
        case .base64: RFC.Base64.encode(bytes, into: &buffer, padding: padding)
        case .url: RFC.Base64.URL.encode(bytes, into: &buffer, padding: padding)
        case .base32: RFC.Base32.encode(bytes, into: &buffer, padding: padding)
        case .hex: RFC.Base32.Hex.encode(bytes, into: &buffer, padding: padding)
        }
    }

    func write(_ bytes: [Byte], into output: inout OutputSpan<ASCII.Code>, _ padding: RFC.Padding) throws(Binary.Base.Encode.Error) {
        switch self {
        case .base64: try RFC.Base64.encode(bytes.span, into: &output, padding: padding)
        case .url: try RFC.Base64.URL.encode(bytes.span, into: &output, padding: padding)
        case .base32: try RFC.Base32.encode(bytes.span, into: &output, padding: padding)
        case .hex: try RFC.Base32.Hex.encode(bytes.span, into: &output, padding: padding)
        }
    }

    func bytes(_ codes: some Swift.Collection<ASCII.Code>, _ strictness: RFC.Strictness, _ padding: RFC.Padding.Requirement) -> [Byte]? {
        switch self {
        case .base64: RFC.Base64.decode(codes, strictness: strictness, padding: padding)
        case .url: RFC.Base64.URL.decode(codes, strictness: strictness, padding: padding)
        case .base32: RFC.Base32.decode(codes, strictness: strictness, padding: padding)
        case .hex: RFC.Base32.Hex.decode(codes, strictness: strictness, padding: padding)
        }
    }

    func append(_ codes: some Swift.Collection<ASCII.Code>, to buffer: inout [Byte], _ strictness: RFC.Strictness, _ padding: RFC.Padding.Requirement) -> Bool {
        switch self {
        case .base64: RFC.Base64.decode(codes, into: &buffer, strictness: strictness, padding: padding)
        case .url: RFC.Base64.URL.decode(codes, into: &buffer, strictness: strictness, padding: padding)
        case .base32: RFC.Base32.decode(codes, into: &buffer, strictness: strictness, padding: padding)
        case .hex: RFC.Base32.Hex.decode(codes, into: &buffer, strictness: strictness, padding: padding)
        }
    }

    func read(
        _ codes: [ASCII.Code],
        into output: inout OutputSpan<Byte>,
        _ strictness: RFC.Strictness,
        _ padding: RFC.Padding.Requirement
    ) throws(RFC.Error) {
        switch self {
        case .base64: try RFC.Base64.decode(codes.span, into: &output, strictness: strictness, padding: padding)
        case .url: try RFC.Base64.URL.decode(codes.span, into: &output, strictness: strictness, padding: padding)
        case .base32: try RFC.Base32.decode(codes.span, into: &output, strictness: strictness, padding: padding)
        case .hex: try RFC.Base32.Hex.decode(codes.span, into: &output, strictness: strictness, padding: padding)
        }
    }

    func fault(_ text: String, _ strictness: RFC.Strictness = .strict, _ padding: RFC.Padding.Requirement) -> RFC.Error? {
        switch self {
        case .base64: RFC.Base64.fault(in: text, strictness: strictness, padding: padding)
        case .url: RFC.Base64.URL.fault(in: text, strictness: strictness, padding: padding)
        case .base32: RFC.Base32.fault(in: text, strictness: strictness, padding: padding)
        case .hex: RFC.Base32.Hex.fault(in: text, strictness: strictness, padding: padding)
        }
    }
}

@Suite struct `Binary.Base.Alphabet+IETF.RFC.4648 Tests` {
    static let lengths = Array(0...260) + [719, 720, 721, 1025]

    @Test(arguments: Form.allCases)
    private func `seeded bytes of every length are written as the definition says, by every route`(form: Form) throws {
        var random = Seeded(state: 4648)
        for length in Self.lengths {
            let raw = (0..<length).map { _ in UInt8.random(in: 0...255, using: &random) }
            let bytes = raw.map(Byte.init(bitPattern:))
            for padding in [RFC.Padding.included, .omitted] {
                let expected = form.reference.encode(raw, padding: padding)
                var appended: [ASCII.Code] = []
                form.append(bytes, to: &appended, padding)
                var gathered: [ASCII.Code] = []
                form.append(bytes.lazy.map { $0 }, to: &gathered, padding)
                let written = try [ASCII.Code](capacity: expected.count) { output throws(Binary.Base.Encode.Error) in
                    try form.write(bytes, into: &output, padding)
                }

                #expect(Array(form.text(bytes, padding).utf8) == expected)
                #expect(appended.map(\.underlying) == expected)
                #expect(gathered.map(\.underlying) == expected)
                #expect(written.map(\.underlying) == expected)
                #expect(form.length(length, padding) == Cardinal(UInt(expected.count)))
                #expect(form.capacity(expected.count) >= length)
            }
        }
    }

    @Test(arguments: Form.allCases)
    private func `seeded text of every length, faults included, is read and refused as the definition says`(form: Form) {
        var random = Seeded(state: 8610)
        let faults = Array("=\n \t!~-+/_a1=".utf8) + [0x0B, 0x0C, 0x00]
        for length in Self.lengths {
            let raw = (0..<length).map { _ in UInt8.random(in: 0...255, using: &random) }
            for change in 0..<6 {
                var text = form.reference.encode(raw, padding: change.isMultiple(of: 2) ? .included : .omitted)
                switch change {
                case 2, 3: text.insert(faults[Int.random(in: 0..<faults.count, using: &random)], at: Int.random(in: 0...text.count, using: &random))
                case 4 where !text.isEmpty: text.removeLast(Int.random(in: 1...min(3, text.count), using: &random))

                case 5 where !text.isEmpty:
                    text[max(0, text.endIndex - 1 - Int.random(in: 0...4, using: &random))] = form.reference.alphabet[Int.random(in: 0..<32, using: &random)]

                default: break
                }
                check(form, text)
            }
        }
    }

    private func check(_ form: Form, _ text: [UInt8]) {
        let codes = text.map { ASCII.Code($0) }
        let string = String(decoding: text, as: UTF8.self)
        for strictness in [RFC.Strictness.strict, .lenient] {
            for padding in [RFC.Padding.Requirement.included, .omitted, .optional] {
                let expected = form.reference.decode(text, strictness: strictness, padding: padding)
                let whole = expected.whole ? expected.bytes : nil
                var appended: [Byte] = []
                let accepted = form.append(codes, to: &appended, strictness, padding)
                var spanned: [UInt8]?
                do throws(RFC.Error) {
                    spanned = try [Byte](capacity: expected.bytes.count + 8) { output throws(RFC.Error) in
                        try form.read(codes, into: &output, strictness, padding)
                    }.map(\.bitPattern)
                } catch {
                    #expect(form.fault(string, strictness, padding) == error)
                }

                #expect(form.bytes(codes, strictness, padding)?.map(\.bitPattern) == whole, "\(string)")
                #expect(form.bytes(codes.lazy.map { $0 }, strictness, padding)?.map(\.bitPattern) == whole, "\(string)")
                #expect(accepted == expected.whole, "\(string)")
                #expect(appended.map(\.bitPattern) == expected.bytes, "\(string)")
                #expect(spanned == whole, "\(string)")
                #expect((form.fault(string, strictness, padding) == nil) == expected.whole, "\(string)")
            }
        }
    }

    @Test(
        arguments: [
            ("Zg==", nil),
            ("Zm9v!mFy", refused(0x21, at: 4)),
            ("Zm9vYmFyZm9vYmFyZm9v*m==", refused(0x2A, at: 20)),
            ("Zm9v Zg==", refused(0x20, at: 4)),
            ("Zm9vé", refused(0xC3, at: 4)),
            ("Zh==", refused(0x68, at: 1)),
            ("Zg==Zg==", refused(0x5A, at: 4)),
            ("Zg=v", refused(0x76, at: 3)),
            ("Z===", refused(0x3D, at: 1)),
            ("====", refused(0x3D, at: 0)),
            ("Zg", .length(2)),
            ("Zm9vZg=", .length(7)),
        ] as [(String, IETF.RFC.`4648`.Error?)]
    )
    func `a refusal names the length, or the byte and its place`(text: String, expected: IETF.RFC.`4648`.Error?) {
        #expect(IETF.RFC.`4648`.Base64.fault(in: text) == expected)
    }

    @Test func `padding that must be left out is refused at its place`() {
        #expect(IETF.RFC.`4648`.Base32.fault(in: "MY======", padding: .omitted) == refused(0x3D, at: 2))
        #expect(IETF.RFC.`4648`.Base32.fault(in: "MZX") == .length(3))
    }

    @Test func `a refused text leaves the caller's output as it was`() {
        let codes = "Zm9vYmFyZm9v!mFy".utf8.map { ASCII.Code($0) }
        let bytes = [Byte](capacity: 16) { output in
            output.append(Byte(bitPattern: 7))
            #expect(throws: refused(0x21, at: 12)) {
                try IETF.RFC.`4648`.Base64.decode(codes.span, into: &output)
            }
        }

        #expect(bytes == [Byte(bitPattern: 7)])
    }

    @Test(arguments: Form.allCases)
    private func `text longer than the caller's memory is refused`(form: Form) {
        let bytes = [Byte](repeating: Byte(bitPattern: 7), count: 20)
        let written = [ASCII.Code](capacity: form.text(bytes, .included).utf8.count) { output in
            output.append(ASCII.Code(0x2A))
            #expect(throws: Binary.Base.Encode.Error.full) { try form.write(bytes, into: &output, .included) }
        }

        #expect(written == [ASCII.Code(0x2A)])
    }

    @Test func `a length no number holds is nil`() {
        #expect(RFC.Base64.length(encoding: .max) == nil)
        #expect(RFC.Base64.URL.length(encoding: .max) == nil)
        #expect(RFC.Base32.length(encoding: .max) == nil)
        #expect(RFC.Base32.Hex.length(encoding: .max) == nil)
    }
}
