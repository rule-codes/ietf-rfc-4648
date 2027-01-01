import ASCII
import Binary
import IETF_RFC_4648
import Testing

private func octets(_ values: [UInt8]) -> [Byte] { values.map(Byte.init(bitPattern:)) }
private func octets(_ text: String) -> [Byte] { text.utf8.map(Byte.init(bitPattern:)) }
private func codes(_ text: String) throws -> [ASCII.Code] { try text.utf8.map { try ASCII.Code(Byte(bitPattern: $0)) } }
private func text(_ codes: [ASCII.Code]) -> String { String(decoding: codes.map(\.underlying), as: UTF8.self) }

private struct Narrow<let bits: Int>: FixedWidthInteger, UnsignedInteger {
    static var bitWidth: Int { bits }
    static var mask: UInt8 { .max >> (8 - bits) }

    let storage: UInt8

    init(storage: UInt8) { self.storage = storage & Self.mask }
    init(integerLiteral value: UInt8) { self.init(storage: value) }
    init<T: BinaryInteger>(_ source: T) { self.init(storage: UInt8(source)) }
    init<T: BinaryInteger>(truncatingIfNeeded source: T) { self.init(storage: UInt8(truncatingIfNeeded: source)) }
    init(_truncatingBits bits: UInt) { self.init(storage: UInt8(truncatingIfNeeded: bits)) }

    var words: UInt8.Words { storage.words }
    var magnitude: Self { self }
    var nonzeroBitCount: Int { storage.nonzeroBitCount }
    var leadingZeroBitCount: Int { storage.leadingZeroBitCount - 8 + bits }
    var trailingZeroBitCount: Int { Swift.min(storage.trailingZeroBitCount, bits) }
    var byteSwapped: Self { self }

    private func report(_ value: Int) -> (partialValue: Self, overflow: Bool) {
        let partial = Self(storage: UInt8(truncatingIfNeeded: value))
        return (partial, Int(partial.storage) != value)
    }

    func addingReportingOverflow(_ other: Self) -> (partialValue: Self, overflow: Bool) { report(Int(storage) + Int(other.storage)) }
    func subtractingReportingOverflow(_ other: Self) -> (partialValue: Self, overflow: Bool) { report(Int(storage) - Int(other.storage)) }
    func multipliedReportingOverflow(by other: Self) -> (partialValue: Self, overflow: Bool) { report(Int(storage) * Int(other.storage)) }
    func dividedReportingOverflow(by other: Self) -> (partialValue: Self, overflow: Bool) { report(Int(storage) / Int(other.storage)) }
    func remainderReportingOverflow(dividingBy other: Self) -> (partialValue: Self, overflow: Bool) { report(Int(storage) % Int(other.storage)) }
    func dividingFullWidth(_ dividend: (high: Self, low: Self)) -> (quotient: Self, remainder: Self) {
        let whole = Int(dividend.high.storage) << bits | Int(dividend.low.storage)
        return (report(whole / Int(storage)).partialValue, report(whole % Int(storage)).partialValue)
    }

    static func + (left: Self, right: Self) -> Self { Self(left.storage + right.storage) }
    static func - (left: Self, right: Self) -> Self { Self(left.storage - right.storage) }
    static func * (left: Self, right: Self) -> Self { Self(left.storage * right.storage) }
    static func / (left: Self, right: Self) -> Self { Self(left.storage / right.storage) }
    static func % (left: Self, right: Self) -> Self { Self(left.storage % right.storage) }
    static func += (left: inout Self, right: Self) { left = left + right }
    static func -= (left: inout Self, right: Self) { left = left - right }
    static func *= (left: inout Self, right: Self) { left = left * right }
    static func /= (left: inout Self, right: Self) { left = left / right }
    static func %= (left: inout Self, right: Self) { left = left % right }
    static func &= (left: inout Self, right: Self) { left = Self(storage: left.storage & right.storage) }
    static func |= (left: inout Self, right: Self) { left = Self(storage: left.storage | right.storage) }
    static func ^= (left: inout Self, right: Self) { left = Self(storage: left.storage ^ right.storage) }
    static func &>>= (left: inout Self, right: Self) { left = Self(storage: left.storage &>> (right.storage % UInt8(bits))) }
    static func &<<= (left: inout Self, right: Self) { left = Self(storage: left.storage &<< (right.storage % UInt8(bits))) }
}

@Suite struct `IETF.RFC.4648.Base16 Tests` {
    static let bytes = octets("foob")
    static let encoded = "666F6F62"

    @Test(
        .tags(.`section 8`, .`section 10`),
        arguments: [
            ("", "", ""), ("f", "66", "66"), ("fo", "666f", "666F"), ("foo", "666f6f", "666F6F"),
            ("foob", "666f6f62", "666F6F62"), ("fooba", "666f6f6261", "666F6F6261"), ("foobar", "666f6f626172", "666F6F626172"),
        ]
    )
    func `the RFC 4648 section 10 vectors, in either case`(input: String, lower: String, upper: String) throws {
        let bytes = octets(input)
        let lowercase: [ASCII.Code] = IETF.RFC.`4648`.Base16.encode(bytes, case: .lower)
        let uppercase: [ASCII.Code] = IETF.RFC.`4648`.Base16.encode(bytes)

        #expect(text(lowercase) == lower)
        #expect(text(uppercase) == upper)
        #expect(IETF.RFC.`4648`.Base16.decode(lower) == bytes)
        #expect(IETF.RFC.`4648`.Base16.decode(upper) == bytes)
    }

    @Test(.tags(.`section 8`)) func `the alphabet is the one of the RFC`() {
        #expect(IETF.RFC.`4648`.Base16.alphabet.symbols == [Byte](utf8: "0123456789ABCDEF"))
    }

    @Test(.tags(.`section 8`)) func `every byte is two uppercase digits and decodes back`() {
        let all = (UInt8.min...UInt8.max).map(Byte.init(bitPattern:))
        let encoded = all.hex()

        #expect(encoded.utf8.count == 512)
        #expect(encoded.utf8.allSatisfy { (0x30...0x39).contains($0) || (0x41...0x46).contains($0) })
        #expect(IETF.RFC.`4648`.Base16.decode(encoded) == all)
    }

    @Test func `bytes are appended to a buffer`() {
        var buffer: [ASCII.Code] = []
        IETF.RFC.`4648`.Base16.encode(Self.bytes, into: &buffer)

        #expect(text(buffer) == Self.encoded)
    }

    @Test(arguments: [(UInt16(0x00AF), "00AF", "AF"), (0, "0000", "0"), (0xABCD, "ABCD", "ABCD")])
    func `an integer is written at full width or trimmed of leading zeros`(value: UInt16, fixed: String, trimmed: String) {
        var full: [ASCII.Code] = []
        var short: [ASCII.Code] = []
        IETF.RFC.`4648`.Base16.encode(value, into: &full)
        IETF.RFC.`4648`.Base16.encode(value, into: &short, width: .trimmed)

        #expect(text(full) == fixed)
        #expect(text(short) == trimmed)
    }

    private static func trimmed(_ value: some FixedWidthInteger) -> String {
        var buffer: [ASCII.Code] = []
        IETF.RFC.`4648`.Base16.encode(value, into: &buffer, width: .trimmed)
        return text(buffer)
    }

    @Test(arguments: [0, 1, 0xF, 0x10, 0xFF, 0x100, 0xDEAD_BEEF, .max - 1, .max] as [UInt64])
    func `a trimmed integer is written as the standard library writes it in radix 16`(value: UInt64) {
        #expect(Self.trimmed(value) == String(value, radix: 16, uppercase: true))
        #expect(Self.trimmed(UInt128(value) << 64) == String(UInt128(value) << 64, radix: 16, uppercase: true))
        #expect(Self.trimmed(UInt8(truncatingIfNeeded: value)) == String(UInt8(truncatingIfNeeded: value), radix: 16, uppercase: true))
        #expect(Self.trimmed(Int8(truncatingIfNeeded: value)) == String(UInt8(truncatingIfNeeded: value), radix: 16, uppercase: true))
    }

    @Test func `an integer narrower than a byte is trimmed to its one digit`() {
        #expect(Self.trimmed(Narrow<1>(storage: 0)) == "0")
        #expect(Self.trimmed(Narrow<1>(storage: 1)) == "1")
        #expect(Self.trimmed(Narrow<4>(storage: 0)) == "0")
        #expect(Self.trimmed(Narrow<4>(storage: 0xA)) == "A")
        #expect(Self.trimmed(Narrow<6>(storage: 0x3F)) == "3F")
    }

    @Test func `one code or two stand for a value`() {
        #expect(IETF.RFC.`4648`.Base16.decode(nibble: .C) == 12)
        #expect(IETF.RFC.`4648`.Base16.decode(nibble: .G) == nil)
        #expect(IETF.RFC.`4648`.Base16.decode(high: .`6`, low: .F) == 0x6F)
        #expect(IETF.RFC.`4648`.Base16.decode(high: .`6`, low: .G) == nil)
    }

    @Test(arguments: [
        "DEAD", "dead", "DeAd", "0xDEAD", "0XDEAD", "0xde ad", "DE AD", "DE\nAD", "DE\tAD", " DEAD", "0x DEAD", "0 xDEAD",
    ])
    func `case, prefix and whitespace do not change what is read`(input: String) throws {
        #expect(IETF.RFC.`4648`.Base16.decode(input, prefix: .accepted, strictness: .lenient) == octets([0xDE, 0xAD]))
        #expect(IETF.RFC.`4648`.Base16.decode(try codes(input), prefix: .accepted, strictness: .lenient) == octets([0xDE, 0xAD]))
    }

    @Test(.tags(.`section 3.3`, .`section 12`), arguments: ["6", "666", "6g", "g6", "66=", "66==", "0x6", "0 12", "0", "66-6F", "é6", "GGGG", "FF!!", "#FF5733"])
    func `text that is not hex is refused`(input: String) {
        #expect(IETF.RFC.`4648`.Base16.decode(input) == nil)
    }

    @Test(arguments: [(" 0123", "0123"), (" 1234", "1234")])
    func `leading whitespace does not change which digits pair up`(spaced: String, bare: String) {
        #expect(IETF.RFC.`4648`.Base16.decode(spaced, strictness: .lenient) == IETF.RFC.`4648`.Base16.decode(bare))
    }

    @Test func `a prefix is read only when it is accepted`() throws {
        #expect(IETF.RFC.`4648`.Base16.decode("0xff", prefix: .rejected) == nil)
        #expect(IETF.RFC.`4648`.Base16.decode("00ff", prefix: .rejected) == octets([0x00, 0xFF]))
        #expect(IETF.RFC.`4648`.Base16.decode(try codes("0xff"), prefix: .accepted) == octets([0xFF]))
    }

    @Test func `a prefix is refused unless asked for`() {
        #expect(IETF.RFC.`4648`.Base16.decode("0x666F") == nil)
        #expect(IETF.RFC.`4648`.Base16.decode("0x") == nil)
        #expect("0x666F".hex.decoded() == nil)
        #expect([Byte](hexEncoded: "0x666F") == nil)
        #expect([Byte](hexEncoded: "0x666F", prefix: .accepted) == octets([0x66, 0x6F]))
    }

    @Test(arguments: [("0xDEAD", [0xDE, 0xAD]), ("DEAD", [0xDE, 0xAD]), ("00DE", [0x00, 0xDE]), ("0x", []), ("0b11", [0x0B, 0x11]), ("x0", nil)] as [(String, [UInt8]?)])
    func `an accepted prefix is passed over by every reader, and text without one is read whole`(input: String, expected: [UInt8]?) throws {
        let expected = expected.map(octets)
        var buffer: [Byte] = []
        let whole = IETF.RFC.`4648`.Base16.decode(try codes(input), into: &buffer, prefix: .accepted)

        #expect((whole ? buffer : nil) == expected)
        #expect(IETF.RFC.`4648`.Base16.decode(try codes(input), prefix: .accepted) == expected)
        #expect(IETF.RFC.`4648`.Base16.decode(input, prefix: .accepted) == expected)
    }

    @Test func `text outside ASCII is refused where a prefix is accepted`() {
        #expect(IETF.RFC.`4648`.Base16.decode("0xé6", prefix: .accepted) == nil)
        #expect(IETF.RFC.`4648`.Base16.decode("é", prefix: .accepted) == nil)
    }

    @Test(.tags(.`section 3.1`)) func `no line feed or carriage return is added`() {
        let encoded = octets((0..<4000).map { UInt8($0 % 256) }).hex()

        #expect(encoded.utf8.count == 8000)
        #expect(encoded.utf8.allSatisfy { $0 != 0x0A && $0 != 0x0D })
    }

    @Test(.tags(.`section 12`), arguments: ["\u{0}", "\u{0}666F", "666F\u{0}", "66\u{0}6F", "6\u{0}", "0x\u{0}66"])
    func `a NUL character is refused`(input: String) throws {
        #expect(IETF.RFC.`4648`.Base16.decode(input, prefix: .accepted) == nil)
        #expect(IETF.RFC.`4648`.Base16.decode(input, prefix: .accepted, strictness: .lenient) == nil)
        #expect(IETF.RFC.`4648`.Base16.decode(try codes(input), prefix: .accepted) == nil)
    }

    @Test(.tags(.`section 3.3`, .`section 8`)) func `of the ASCII characters exactly those of the alphabet are taken, in either case`() {
        let taken = (0..<128).map { String(Unicode.Scalar(UInt8($0))) }
            .filter { IETF.RFC.`4648`.Base16.decode($0 + "0") != nil }

        #expect(Set(taken) == Set("0123456789ABCDEFabcdef".map { String($0) }))
    }

    @Test(.tags(.`section 3.3`), arguments: ["DE AD", "DE\nAD", " DEAD", "DEAD\n"])
    func `whitespace is skipped only when asked`(input: String) {
        #expect(IETF.RFC.`4648`.Base16.decode(input) == nil)
        #expect(input.hex.decoded() == nil)
        #expect(IETF.RFC.`4648`.Base16.isValid(input) == false)
        #expect(IETF.RFC.`4648`.Base16.decode(input, strictness: .lenient) == octets([0xDE, 0xAD]))
    }

    @Test func `codes are decoded into a buffer, and an odd count fails`() throws {
        var buffer: [Byte] = []
        let decoded = IETF.RFC.`4648`.Base16.decode(try codes(Self.encoded), into: &buffer)
        let odd = IETF.RFC.`4648`.Base16.decode(try codes("abc"), into: &buffer)

        #expect(decoded)
        #expect(odd == false)
    }

    @Test func `an integer is read when the bytes fill its width exactly`() throws {
        let value: UInt32? = IETF.RFC.`4648`.Base16.decode(try codes("0xDEADBEEF"), prefix: .accepted)
        let narrow: UInt32? = IETF.RFC.`4648`.Base16.decode(try codes("BEEF"))
        let wide: UInt8? = IETF.RFC.`4648`.Base16.decode(try codes("BEEF"))
        let empty: UInt32? = IETF.RFC.`4648`.Base16.decode([ASCII.Code]())

        #expect(value == 0xDEAD_BEEF)
        #expect(narrow == nil)
        #expect(wide == nil)
        #expect(empty == nil)
    }

    @Test func `the wrapper of bytes encodes them in every form`() {
        var buffer: [ASCII.Code] = []
        Self.bytes.hex.encode(into: &buffer)

        #expect(text(buffer) == Self.encoded)
        #expect(Self.bytes.hex.encoded() == Self.encoded)
        #expect(Self.bytes.hex() == Self.encoded)
        #expect(Self.bytes.hex(case: .lower) == "666f6f62")
    }

    @Test func `the wrapper of codes decodes them`() throws {
        let wrapper = try codes(Self.encoded).hex
        var buffer: [Byte] = []
        let decoded = wrapper.decode(into: &buffer)

        #expect(decoded)
        #expect(buffer == Self.bytes)
        #expect(wrapper.decoded() == Self.bytes)
        #expect(wrapper.decoded(as: UInt32.self) == 0x666F_6F62)
    }

    @Test func `the wrapper of text decodes it, and refuses what is not hex`() {
        var buffer: [Byte] = []
        let decoded = Self.encoded.hex.decode(into: &buffer)
        let refused = "é".hex.decode(into: &buffer)

        #expect(decoded)
        #expect(refused == false)
        #expect(buffer == Self.bytes)
        #expect(Self.encoded.hex.decoded() == Self.bytes)
        #expect(Self.encoded.hex.decoded(as: UInt32.self) == 0x666F_6F62)
        #expect("é".hex.decoded(as: UInt32.self) == nil)
        #expect("66-6F".hex.decoded() == nil)
    }
}
