import ASCII
import Binary
import IETF_RFC_4648
import Testing

private func octets(_ values: [UInt8]) -> [Byte] { values.map(Byte.init(bitPattern:)) }
private func octets(_ text: String) -> [Byte] { text.utf8.map(Byte.init(bitPattern:)) }
private func codes(_ text: String) throws -> [ASCII.Code] { try text.utf8.map { try ASCII.Code(Byte(bitPattern: $0)) } }
private func text(_ codes: [ASCII.Code]) -> String { String(decoding: codes.map(\.underlying), as: UTF8.self) }

@Suite struct `IETF.RFC.4648.Base32.Hex Tests` {
    static let bytes = octets("foob")
    static let encoded = "CPNMUOG="

    @Test(
        .tags(.`section 3.2`, .`section 3.5`, .`section 7`, .`section 10`),
        arguments: [
            ("", "", ""),
            ("f", "CO======", "CO"),
            ("fo", "CPNG====", "CPNG"),
            ("foo", "CPNMU===", "CPNMU"),
            ("foob", "CPNMUOG=", "CPNMUOG"),
            ("fooba", "CPNMUOJ1", "CPNMUOJ1"),
            ("foobar", "CPNMUOJ1E8======", "CPNMUOJ1E8"),
        ]
    )
    func `the RFC 4648 section 10 vectors, encoded and decoded`(input: String, padded: String, unpadded: String) {
        let bytes = octets(input)
        let withPadding: [ASCII.Code] = IETF.RFC.`4648`.Base32.Hex.encode(bytes, padding: .included)
        let withoutPadding: [ASCII.Code] = IETF.RFC.`4648`.Base32.Hex.encode(bytes, padding: .omitted)

        #expect(text(withPadding) == padded)
        #expect(text(withoutPadding) == unpadded)
        #expect(IETF.RFC.`4648`.Base32.Hex.decode(padded) == bytes)
    }

    @Test(.tags(.`section 7`)) func `the alphabet is the one of the RFC`() {
        #expect(IETF.RFC.`4648`.Base32.Hex.alphabet.symbols == [Byte](utf8: "0123456789ABCDEFGHIJKLMNOPQRSTUV"))
    }

    @Test(.tags(.`section 3.2`)) func `bytes are appended to a buffer, padded as the form asks`() {
        var buffer: [ASCII.Code] = []
        IETF.RFC.`4648`.Base32.Hex.encode(Self.bytes, into: &buffer)

        #expect(text(buffer) == Self.encoded)
    }

    @Test func `one code stands for its value`() {
        #expect(IETF.RFC.`4648`.Base32.Hex.decode(quintet: .C) == 12)
        #expect(IETF.RFC.`4648`.Base32.Hex.decode(quintet: .equalsSign) == nil)
    }

    @Test func `codes are decoded into a buffer`() throws {
        var buffer: [Byte] = []
        let decoded = IETF.RFC.`4648`.Base32.Hex.decode(try codes(Self.encoded), into: &buffer)

        #expect(decoded)
        #expect(buffer == Self.bytes)
        #expect(IETF.RFC.`4648`.Base32.Hex.decode(try codes(Self.encoded)) == Self.bytes)
    }

    @Test func `an integer is read when the bytes fill its width exactly`() throws {
        let encoded = try codes(String.base32.hex(UInt32(123_456)))
        let value: UInt32? = IETF.RFC.`4648`.Base32.Hex.decode(encoded)
        let narrow: UInt8? = IETF.RFC.`4648`.Base32.Hex.decode(encoded)
        let wide: UInt64? = IETF.RFC.`4648`.Base32.Hex.decode(encoded)
        let empty: UInt32? = IETF.RFC.`4648`.Base32.Hex.decode([ASCII.Code]())

        #expect(value == 123_456)
        #expect(narrow == nil)
        #expect(wide == nil)
        #expect(empty == nil)
    }

    @Test func `the wrapper of bytes encodes them in every form`() {
        let wrapper = IETF.RFC.`4648`.Base32.Hex.Wrapper(Self.bytes)
        var buffer: [ASCII.Code] = []
        wrapper.encode(into: &buffer)

        #expect(text(buffer) == Self.encoded)
        #expect(wrapper.encoded() == Self.encoded)
        #expect(wrapper() == Self.encoded)
    }

    @Test func `the wrapper of codes decodes them`() throws {
        let wrapper = IETF.RFC.`4648`.Base32.Hex.Wrapper(try codes(Self.encoded))
        var buffer: [Byte] = []
        let decoded = wrapper.decode(into: &buffer)

        #expect(decoded)
        #expect(buffer == Self.bytes)
        #expect(wrapper.decoded() == Self.bytes)
        #expect(wrapper.decoded(as: UInt32.self) == 0x666F_6F62)
    }

    @Test func `the wrapper of text decodes it, and refuses what is not the encoding`() {
        var buffer: [Byte] = []
        let decoded = Self.encoded.base32Hex.decode(into: &buffer)
        let refused = "é".base32Hex.decode(into: &buffer)

        #expect(decoded)
        #expect(refused == false)
        #expect(buffer == Self.bytes)
        #expect(Self.encoded.base32Hex.decoded() == Self.bytes)
        #expect(Self.encoded.base32Hex.decoded(as: UInt32.self) == 0x666F_6F62)
        #expect("é".base32Hex.decoded(as: UInt32.self) == nil)
        #expect("!!!!".base32Hex.decoded() == nil)
    }

    @Test(arguments: ["cpnmu===", "CpNmU===", "cPnMu==="])
    func `decoding does not depend on case`(input: String) {
        #expect(IETF.RFC.`4648`.Base32.Hex.decode(input) == octets("foo"))
    }

    @Test(arguments: ["CPNMUOJ1\nE8======", "CPNMUOJ1\t\tE8======", "CPNMUOJ1 E8======", "CPNMUOJ1 \t E8======"])
    func `lenient decoding skips whitespace that strict decoding refuses`(input: String) {
        #expect(IETF.RFC.`4648`.Base32.Hex.decode(input, strictness: .lenient) == octets("foobar"))
        #expect(IETF.RFC.`4648`.Base32.Hex.decode(input) == nil)
    }

    @Test(
        .tags(.`section 3.5`),
        arguments: [
            ("01======", "00======", 1), ("0001====", "0000====", 2), ("00001===", "00000===", 3), ("0000001=", "0000000=", 4),
        ]
    )
    func `strict decoding refuses trailing bits that lenient decoding drops`(input: String, canonical: String, count: Int) {
        let zeros = octets([UInt8](repeating: 0, count: count))

        #expect(IETF.RFC.`4648`.Base32.Hex.decode(input, strictness: .lenient) == zeros)
        #expect(IETF.RFC.`4648`.Base32.Hex.decode(input, strictness: .strict) == nil)
        #expect(IETF.RFC.`4648`.Base32.Hex.decode(canonical, strictness: .strict) == zeros)
    }

    @Test(.tags(.`section 3.1`)) func `no line feed or carriage return is added`() {
        let encoded = String.base32.hex(octets((0..<4000).map { UInt8($0 % 256) }))

        #expect(encoded.utf8.count > 4000)
        #expect(encoded.utf8.allSatisfy { $0 != 0x0A && $0 != 0x0D })
    }

    @Test(.tags(.`section 12`), arguments: ["\u{0}", "\u{0}CPNMUOJ1", "CPNMUOJ1\u{0}", "CPNM\u{0}OJ1", "CPNMUOJ1\u{0}E8======", "CO\u{0}=====", "CO======\u{0}"])
    func `a NUL character is refused`(input: String) throws {
        #expect(IETF.RFC.`4648`.Base32.Hex.decode(input) == nil)
        #expect(IETF.RFC.`4648`.Base32.Hex.decode(input, strictness: .lenient) == nil)
        #expect(IETF.RFC.`4648`.Base32.Hex.decode(try codes(input)) == nil)
    }

    @Test(.tags(.`section 3.3`, .`section 7`)) func `of the ASCII characters exactly those of the alphabet are taken, in either case`() {
        let taken = (0..<128).map { String(Unicode.Scalar(UInt8($0))) }
            .filter { IETF.RFC.`4648`.Base32.Hex.decode($0 + "0000000") != nil }

        #expect(Set(taken) == Set("0123456789ABCDEFGHIJKLMNOPQRSTUVabcdefghijklmnopqrstuv".map { String($0) }))
    }

    @Test(.tags(.`section 3.3`, .`section 12`), arguments: ["CPNMW===", "CPNMZ===", "C", "CPNM!@#$", "========", "CO======X", "CO======CPNG====", "CPNMUOJ1========"])
    func `text that is not the encoding is refused`(input: String) {
        #expect(IETF.RFC.`4648`.Base32.Hex.decode(input) == nil)
    }

    @Test(arguments: ["CO=", "CO=====", "CPNG==="])
    func `a final group carries its full padding or none`(input: String) {
        #expect(IETF.RFC.`4648`.Base32.Hex.decode(input) == nil)
    }

    @Test(arguments: [("CO======", "CO"), ("CPNG====", "CPNG")])
    func `padded and unpadded text of the same bytes read alike`(padded: String, unpadded: String) throws {
        let bytes = try #require(IETF.RFC.`4648`.Base32.Hex.decode(padded))

        #expect(IETF.RFC.`4648`.Base32.Hex.decode(unpadded) == bytes)
    }

    @Test(
        .tags(.`section 7`),
        arguments: [
            ([0x00, 0x00, 0x00, 0x00, 0x00] as [UInt8], "00000000"),
            ([0x00, 0x01, 0x02, 0x03, 0x04] as [UInt8], "000G40O4"),
            ([0xFF, 0xFF, 0xFF, 0xFF, 0xFF] as [UInt8], "VVVVVVVV"),
            ([0x00, 0xFF, 0x80, 0x7F] as [UInt8], "03VO0VO="),
        ]
    )
    func `bytes at the ends of their range are encoded`(values: [UInt8], expected: String) {
        let encoded: [ASCII.Code] = IETF.RFC.`4648`.Base32.Hex.encode(octets(values))

        #expect(text(encoded) == expected)
        #expect(IETF.RFC.`4648`.Base32.Hex.decode(expected) == octets(values))
    }

    @Test(arguments: [1, 2, 3, 4, 5, 10, 20, 50, 100, 1400])
    func `any length survives a round trip`(size: Int) {
        let bytes = octets((0..<size).map { UInt8($0 % 256) })
        let encoded: [ASCII.Code] = IETF.RFC.`4648`.Base32.Hex.encode(bytes)

        #expect(IETF.RFC.`4648`.Base32.Hex.decode(encoded) == bytes)
    }

    @Test func `the text sorts as the bytes do`() {
        let encoded = [UInt8(0x00), 0x01, 0xFF].map { text(IETF.RFC.`4648`.Base32.Hex.encode(octets([$0]), padding: .omitted)) }

        #expect(encoded == encoded.sorted())
        #expect(encoded == ["00", "04", "VS"])
    }

    @Test(.tags(.`section 7`)) func `texts of every byte and of mixed lengths sort as their bytes do`() {
        let single = (UInt8.min...UInt8.max).map { [$0] }
        let mixed = (0..<600).map { seed in (0..<(seed % 12)).map { UInt8(truncatingIfNeeded: (seed &* 167 &+ $0 &* 59) >> ($0 % 3)) } }
        let sorted = (single + mixed).sorted { $0.lexicographicallyPrecedes($1) }
        let encoded = sorted.map { text(IETF.RFC.`4648`.Base32.Hex.encode(octets($0), padding: .omitted)) }

        #expect(zip(encoded, encoded.dropFirst()).allSatisfy { !$1.utf8.lexicographicallyPrecedes($0.utf8) })
    }

    @Test func `padding can be required or refused`() {
        #expect(IETF.RFC.`4648`.Base32.Hex.decode("CO======", padding: .included) == octets("f"))
        #expect(IETF.RFC.`4648`.Base32.Hex.decode("CO", padding: .included) == nil)
        #expect(IETF.RFC.`4648`.Base32.Hex.decode("CO", padding: .omitted) == octets("f"))
        #expect(IETF.RFC.`4648`.Base32.Hex.decode("CO======", padding: .omitted) == nil)
        #expect(IETF.RFC.`4648`.Base32.Hex.decode("CO") == octets("f"))
        #expect(IETF.RFC.`4648`.Base32.Hex.decode("CO======") == octets("f"))
        #expect([Byte](base32HexEncoded: "CO======", padding: .omitted) == nil)
    }
}
