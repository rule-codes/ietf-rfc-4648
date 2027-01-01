import ASCII
import Binary
import IETF_RFC_4648
import Testing

private func octets(_ values: [UInt8]) -> [Byte] { values.map(Byte.init(bitPattern:)) }
private func octets(_ text: String) -> [Byte] { text.utf8.map(Byte.init(bitPattern:)) }
private func codes(_ text: String) throws -> [ASCII.Code] { try text.utf8.map { try ASCII.Code(Byte(bitPattern: $0)) } }
private func text(_ codes: [ASCII.Code]) -> String { String(decoding: codes.map(\.underlying), as: UTF8.self) }

@Suite struct `IETF.RFC.4648.Base32 Tests` {
    static let bytes = octets("foob")
    static let encoded = "MZXW6YQ="

    @Test(
        .tags(.`section 3.2`, .`section 3.5`, .`section 6`, .`section 10`),
        arguments: [
            ("", "", ""),
            ("f", "MY======", "MY"),
            ("fo", "MZXQ====", "MZXQ"),
            ("foo", "MZXW6===", "MZXW6"),
            ("foob", "MZXW6YQ=", "MZXW6YQ"),
            ("fooba", "MZXW6YTB", "MZXW6YTB"),
            ("foobar", "MZXW6YTBOI======", "MZXW6YTBOI"),
        ]
    )
    func `the RFC 4648 section 10 vectors, encoded and decoded`(input: String, padded: String, unpadded: String) {
        let bytes = octets(input)
        let withPadding: [ASCII.Code] = IETF.RFC.`4648`.Base32.encode(bytes, padding: .included)
        let withoutPadding: [ASCII.Code] = IETF.RFC.`4648`.Base32.encode(bytes, padding: .omitted)

        #expect(text(withPadding) == padded)
        #expect(text(withoutPadding) == unpadded)
        #expect(IETF.RFC.`4648`.Base32.decode(padded) == bytes)
    }

    @Test(.tags(.`section 6`)) func `the alphabet is the one of the RFC`() {
        #expect(IETF.RFC.`4648`.Base32.alphabet.symbols == [Byte](utf8: "ABCDEFGHIJKLMNOPQRSTUVWXYZ234567"))
    }

    @Test(.tags(.`section 3.2`)) func `bytes are appended to a buffer, padded as the form asks`() {
        var buffer: [ASCII.Code] = []
        IETF.RFC.`4648`.Base32.encode(Self.bytes, into: &buffer)

        #expect(text(buffer) == Self.encoded)
    }

    @Test func `one code stands for its value`() {
        #expect(IETF.RFC.`4648`.Base32.decode(quintet: .M) == 12)
        #expect(IETF.RFC.`4648`.Base32.decode(quintet: .equalsSign) == nil)
    }

    @Test func `codes are decoded into a buffer`() throws {
        var buffer: [Byte] = []
        let decoded = IETF.RFC.`4648`.Base32.decode(try codes(Self.encoded), into: &buffer)

        #expect(decoded)
        #expect(buffer == Self.bytes)
        #expect(IETF.RFC.`4648`.Base32.decode(try codes(Self.encoded)) == Self.bytes)
    }

    @Test func `an integer is read when the bytes fill its width exactly`() throws {
        let encoded = try codes(String.base32(UInt32(123_456)))
        let value: UInt32? = IETF.RFC.`4648`.Base32.decode(encoded)
        let narrow: UInt8? = IETF.RFC.`4648`.Base32.decode(encoded)
        let wide: UInt64? = IETF.RFC.`4648`.Base32.decode(encoded)
        let empty: UInt32? = IETF.RFC.`4648`.Base32.decode([ASCII.Code]())

        #expect(value == 123_456)
        #expect(narrow == nil)
        #expect(wide == nil)
        #expect(empty == nil)
    }

    @Test func `the wrapper of bytes encodes them in every form`() {
        let wrapper = IETF.RFC.`4648`.Base32.Wrapper(Self.bytes)
        var buffer: [ASCII.Code] = []
        wrapper.encode(into: &buffer)

        #expect(text(buffer) == Self.encoded)
        #expect(wrapper.encoded() == Self.encoded)
        #expect(wrapper() == Self.encoded)
    }

    @Test func `the wrapper of codes decodes them`() throws {
        let wrapper = IETF.RFC.`4648`.Base32.Wrapper(try codes(Self.encoded))
        var buffer: [Byte] = []
        let decoded = wrapper.decode(into: &buffer)

        #expect(decoded)
        #expect(buffer == Self.bytes)
        #expect(wrapper.decoded() == Self.bytes)
        #expect(wrapper.decoded(as: UInt32.self) == 0x666F_6F62)
    }

    @Test func `the wrapper of text decodes it, and refuses what is not the encoding`() {
        var buffer: [Byte] = []
        let decoded = Self.encoded.base32.decode(into: &buffer)
        let refused = "é".base32.decode(into: &buffer)

        #expect(decoded)
        #expect(refused == false)
        #expect(buffer == Self.bytes)
        #expect(Self.encoded.base32.decoded() == Self.bytes)
        #expect(Self.encoded.base32.decoded(as: UInt32.self) == 0x666F_6F62)
        #expect("é".base32.decoded(as: UInt32.self) == nil)
        #expect("!!!!".base32.decoded() == nil)
    }

    @Test(.tags(.`section 6`), arguments: ["mzxw6===", "MzXw6===", "mZxW6==="])
    func `decoding does not depend on case`(input: String) {
        #expect(IETF.RFC.`4648`.Base32.decode(input) == octets("foo"))
    }

    @Test(arguments: ["MZXW6YTB\nOI======", "MZXW6YTB \tOI======", "MZXW6YTB\t\tOI======", "MZXW6YTB OI======"])
    func `lenient decoding skips whitespace that strict decoding refuses`(input: String) {
        #expect(IETF.RFC.`4648`.Base32.decode(input, strictness: .lenient) == octets("foobar"))
        #expect(IETF.RFC.`4648`.Base32.decode(input) == nil)
    }

    @Test(
        .tags(.`section 3.5`),
        arguments: [
            ("AB======", "AA======", 1), ("AAAB====", "AAAA====", 2), ("AAAAB===", "AAAAA===", 3), ("AAAAAAB=", "AAAAAAA=", 4),
        ]
    )
    func `strict decoding refuses trailing bits that lenient decoding drops`(input: String, canonical: String, count: Int) {
        let zeros = octets([UInt8](repeating: 0, count: count))

        #expect(IETF.RFC.`4648`.Base32.decode(input, strictness: .lenient) == zeros)
        #expect(IETF.RFC.`4648`.Base32.decode(input, strictness: .strict) == nil)
        #expect(IETF.RFC.`4648`.Base32.decode(canonical, strictness: .strict) == zeros)
    }

    @Test(.tags(.`section 3.1`)) func `no line feed or carriage return is added`() {
        let encoded = String.base32(octets((0..<4000).map { UInt8($0 % 256) }))

        #expect(encoded.utf8.count > 4000)
        #expect(encoded.utf8.allSatisfy { $0 != 0x0A && $0 != 0x0D })
    }

    @Test(.tags(.`section 12`), arguments: ["\u{0}", "\u{0}MZXW6YTB", "MZXW6YTB\u{0}", "MZXW\u{0}YTB", "MZXW6YTB\u{0}OI======", "MY\u{0}=====", "MY======\u{0}"])
    func `a NUL character is refused`(input: String) throws {
        #expect(IETF.RFC.`4648`.Base32.decode(input) == nil)
        #expect(IETF.RFC.`4648`.Base32.decode(input, strictness: .lenient) == nil)
        #expect(IETF.RFC.`4648`.Base32.decode(try codes(input)) == nil)
    }

    @Test(.tags(.`section 3.3`, .`section 3.4`, .`section 6`)) func `of the ASCII characters exactly those of the alphabet are taken, in either case`() {
        let taken = (0..<128).map { String(Unicode.Scalar(UInt8($0))) }
            .filter { IETF.RFC.`4648`.Base32.decode($0 + "AAAAAAA") != nil }

        #expect(Set(taken) == Set("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz234567".map { String($0) }))
    }

    @Test(
        .tags(.`section 3.3`, .`section 3.4`, .`section 12`),
        arguments: ["MZXW0===", "MZXW1===", "MZXW8===", "MZXW9===", "M", "MZX", "MZXW6Y", "MZXW!@#$", "========", "MY======X", "MY======MZXQ====", "MZXW6YTB========"]
    )
    func `text that is not the encoding is refused`(input: String) {
        #expect(IETF.RFC.`4648`.Base32.decode(input) == nil)
    }

    @Test(arguments: ["MY=", "MY=====", "MZXQ===", "MZXW6==", "MZXW=="])
    func `a final group carries its full padding or none`(input: String) {
        #expect(IETF.RFC.`4648`.Base32.decode(input) == nil)
    }

    @Test(arguments: [("MY======", "MY"), ("MZXQ====", "MZXQ")])
    func `padded and unpadded text of the same bytes read alike`(padded: String, unpadded: String) throws {
        let bytes = try #require(IETF.RFC.`4648`.Base32.decode(padded))

        #expect(IETF.RFC.`4648`.Base32.decode(unpadded) == bytes)
    }

    @Test(
        .tags(.`section 6`, .`section 9`),
        arguments: [
            ([0x00, 0x00, 0x00, 0x00, 0x00] as [UInt8], "AAAAAAAA"),
            ([0x00, 0x01, 0x02, 0x03, 0x04] as [UInt8], "AAAQEAYE"),
            ([0xFF, 0xFF, 0xFF, 0xFF, 0xFF] as [UInt8], "77777777"),
            ([0x00, 0xFF, 0x80, 0x7F] as [UInt8], "AD7YA7Y="),
        ]
    )
    func `bytes at the ends of their range are encoded`(values: [UInt8], expected: String) {
        let encoded: [ASCII.Code] = IETF.RFC.`4648`.Base32.encode(octets(values))

        #expect(text(encoded) == expected)
        #expect(IETF.RFC.`4648`.Base32.decode(expected) == octets(values))
    }

    @Test(arguments: [1, 2, 3, 4, 5, 10, 20, 50, 100, 1400])
    func `any length survives a round trip`(size: Int) {
        let bytes = octets((0..<size).map { UInt8($0 % 256) })
        let encoded: [ASCII.Code] = IETF.RFC.`4648`.Base32.encode(bytes)

        #expect(IETF.RFC.`4648`.Base32.decode(encoded) == bytes)
    }

    @Test func `the wrapper of bytes reaches the extended hex one`() {
        #expect(IETF.RFC.`4648`.Base32.Wrapper(Self.bytes).hex.encoded() == "CPNMUOG=")
    }

    @Test func `padding can be required or refused`() {
        #expect(IETF.RFC.`4648`.Base32.decode("MY======", padding: .included) == octets("f"))
        #expect(IETF.RFC.`4648`.Base32.decode("MY", padding: .included) == nil)
        #expect(IETF.RFC.`4648`.Base32.decode("MY", padding: .omitted) == octets("f"))
        #expect(IETF.RFC.`4648`.Base32.decode("MY======", padding: .omitted) == nil)
        #expect(IETF.RFC.`4648`.Base32.decode("MY") == octets("f"))
        #expect(IETF.RFC.`4648`.Base32.decode("MY======") == octets("f"))
        #expect([Byte](base32Encoded: "MY======", padding: .omitted) == nil)
    }
}
