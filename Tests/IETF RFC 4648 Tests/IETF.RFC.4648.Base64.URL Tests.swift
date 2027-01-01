import ASCII
import Binary
import IETF_RFC_4648
import Testing

private func octets(_ values: [UInt8]) -> [Byte] { values.map(Byte.init(bitPattern:)) }
private func octets(_ text: String) -> [Byte] { text.utf8.map(Byte.init(bitPattern:)) }
private func codes(_ text: String) throws -> [ASCII.Code] { try text.utf8.map { try ASCII.Code(Byte(bitPattern: $0)) } }
private func text(_ codes: [ASCII.Code]) -> String { String(decoding: codes.map(\.underlying), as: UTF8.self) }

@Suite struct `IETF.RFC.4648.Base64.URL Tests` {
    static let bytes = octets("foob")
    static let encoded = "Zm9vYg=="

    @Test(
        .tags(.`section 3.2`, .`section 3.5`, .`section 5`),
        arguments: [
            ("", "", ""),
            ("f", "Zg==", "Zg"),
            ("fo", "Zm8=", "Zm8"),
            ("foo", "Zm9v", "Zm9v"),
            ("foob", "Zm9vYg==", "Zm9vYg"),
            ("fooba", "Zm9vYmE=", "Zm9vYmE"),
            ("foobar", "Zm9vYmFy", "Zm9vYmFy"),
        ]
    )
    func `the RFC 4648 section 10 vectors, encoded and decoded`(input: String, padded: String, unpadded: String) {
        let bytes = octets(input)
        let withPadding: [ASCII.Code] = IETF.RFC.`4648`.Base64.URL.encode(bytes, padding: .included)
        let withoutPadding: [ASCII.Code] = IETF.RFC.`4648`.Base64.URL.encode(bytes, padding: .omitted)

        #expect(text(withPadding) == padded)
        #expect(text(withoutPadding) == unpadded)
        #expect(IETF.RFC.`4648`.Base64.URL.decode(padded) == bytes)
    }

    @Test(.tags(.`section 5`)) func `the alphabet is the one of the RFC`() {
        #expect(IETF.RFC.`4648`.Base64.URL.alphabet.symbols == [Byte](utf8: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_"))
    }

    @Test(.tags(.`section 3.2`)) func `bytes are appended to a buffer, padded as the form asks`() {
        var buffer: [ASCII.Code] = []
        IETF.RFC.`4648`.Base64.URL.encode(Self.bytes, into: &buffer)

        #expect(text(buffer) == Self.encoded)
    }

    @Test func `one code stands for its value`() {
        #expect(IETF.RFC.`4648`.Base64.URL.decode(sextet: .Z) == 25)
        #expect(IETF.RFC.`4648`.Base64.URL.decode(sextet: .equalsSign) == nil)
    }

    @Test func `codes are decoded into a buffer`() throws {
        var buffer: [Byte] = []
        let decoded = IETF.RFC.`4648`.Base64.URL.decode(try codes(Self.encoded), into: &buffer)

        #expect(decoded)
        #expect(buffer == Self.bytes)
        #expect(IETF.RFC.`4648`.Base64.URL.decode(try codes(Self.encoded)) == Self.bytes)
    }

    @Test func `an integer is read when the bytes fill its width exactly`() throws {
        let encoded = try codes(String.base64.url(UInt32(123_456)))
        let value: UInt32? = IETF.RFC.`4648`.Base64.URL.decode(encoded)
        let narrow: UInt8? = IETF.RFC.`4648`.Base64.URL.decode(encoded)
        let wide: UInt64? = IETF.RFC.`4648`.Base64.URL.decode(encoded)
        let empty: UInt32? = IETF.RFC.`4648`.Base64.URL.decode([ASCII.Code]())

        #expect(value == 123_456)
        #expect(narrow == nil)
        #expect(wide == nil)
        #expect(empty == nil)
    }

    @Test func `the wrapper of bytes encodes them in every form`() {
        let wrapper = IETF.RFC.`4648`.Base64.URL.Wrapper(Self.bytes)
        var buffer: [ASCII.Code] = []
        wrapper.encode(into: &buffer)

        #expect(text(buffer) == Self.encoded)
        #expect(wrapper.encoded() == Self.encoded)
        #expect(wrapper() == Self.encoded)
    }

    @Test func `the wrapper of codes decodes them`() throws {
        let wrapper = IETF.RFC.`4648`.Base64.URL.Wrapper(try codes(Self.encoded))
        var buffer: [Byte] = []
        let decoded = wrapper.decode(into: &buffer)

        #expect(decoded)
        #expect(buffer == Self.bytes)
        #expect(wrapper.decoded() == Self.bytes)
        #expect(wrapper.decoded(as: UInt32.self) == 0x666F_6F62)
    }

    @Test func `the wrapper of text decodes it, and refuses what is not the encoding`() {
        var buffer: [Byte] = []
        let decoded = Self.encoded.base64URL.decode(into: &buffer)
        let refused = "é".base64URL.decode(into: &buffer)

        #expect(decoded)
        #expect(refused == false)
        #expect(buffer == Self.bytes)
        #expect(Self.encoded.base64URL.decoded() == Self.bytes)
        #expect(Self.encoded.base64URL.decoded(as: UInt32.self) == 0x666F_6F62)
        #expect("é".base64URL.decoded(as: UInt32.self) == nil)
        #expect("!!!!".base64URL.decoded() == nil)
    }

    @Test(arguments: ["Zm9v\nYmFy"])
    func `whitespace is skipped only when asked`(input: String) {
        #expect(IETF.RFC.`4648`.Base64.URL.decode(input, strictness: .lenient) == octets("foobar"))
        #expect(IETF.RFC.`4648`.Base64.URL.decode(input) == nil)
    }

    @Test(.tags(.`section 3.3`, .`section 12`), arguments: ["Zg=", "Zg===", "Zm8==", "Zm9v=", "Zm9vYg=", "=", "Z", "Zm9vY", "++__", "//__", "Zg+A", "Zg/A", "Zm9v!", "Zm9v!!!!", "Zm9vé"])
    func `text that is not the encoding is refused`(input: String) {
        #expect(IETF.RFC.`4648`.Base64.URL.decode(input) == nil)
    }

    @Test(arguments: [("Zg", "Zg=="), ("Zm8", "Zm8="), ("Zm9vYg", "Zm9vYg==")])
    func `padded and unpadded text read alike, strictly too`(unpadded: String, padded: String) throws {
        let bytes = try #require(IETF.RFC.`4648`.Base64.URL.decode(unpadded))

        #expect(IETF.RFC.`4648`.Base64.URL.decode(padded) == bytes)
        #expect(IETF.RFC.`4648`.Base64.URL.decode(unpadded, strictness: .strict) == bytes)
        #expect(IETF.RFC.`4648`.Base64.URL.decode(padded, strictness: .strict) == bytes)
    }

    @Test func `the JWT header of an HS256 token has no padding and only URL-safe characters`() {
        let header = octets(#"{"alg":"HS256","typ":"JWT"}"#)
        let encoded = String.base64.url(header)

        #expect(encoded == "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9")
        #expect(IETF.RFC.`4648`.Base64.URL.decode(encoded) == header)
    }

    @Test(.tags(.`section 3.1`)) func `no line feed or carriage return is added`() {
        let encoded = String.base64.url(octets((0..<4000).map { UInt8($0 % 256) }))

        #expect(encoded.utf8.count > 4000)
        #expect(encoded.utf8.allSatisfy { $0 != 0x0A && $0 != 0x0D })
    }

    @Test(.tags(.`section 3.5`), arguments: [("AB==", "AA==", 1), ("AAB=", "AAA=", 2)])
    func `strict decoding refuses trailing bits that lenient decoding drops`(input: String, canonical: String, count: Int) {
        let zeros = octets([UInt8](repeating: 0, count: count))

        #expect(IETF.RFC.`4648`.Base64.URL.decode(input, strictness: .lenient) == zeros)
        #expect(IETF.RFC.`4648`.Base64.URL.decode(input, strictness: .strict) == nil)
        #expect(IETF.RFC.`4648`.Base64.URL.decode(canonical, strictness: .strict) == zeros)
    }

    @Test(.tags(.`section 12`), arguments: ["\u{0}", "\u{0}Zm9v", "Zm9v\u{0}", "Zm\u{0}v", "Zm9v\u{0}YmFy", "Zg\u{0}=", "Zg==\u{0}"])
    func `a NUL character is refused`(input: String) throws {
        #expect(IETF.RFC.`4648`.Base64.URL.decode(input) == nil)
        #expect(IETF.RFC.`4648`.Base64.URL.decode(input, strictness: .lenient) == nil)
        #expect(IETF.RFC.`4648`.Base64.URL.decode(try codes(input)) == nil)
    }

    @Test(.tags(.`section 3.3`, .`section 5`)) func `of the ASCII characters exactly those of the alphabet are taken`() {
        let taken = (0..<128).map { String(Unicode.Scalar(UInt8($0))) }
            .filter { IETF.RFC.`4648`.Base64.URL.decode($0 + "AAA") != nil }

        #expect(Set(taken) == Set("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_".map { String($0) }))
    }

    @Test(
        .tags(.`section 5`),
        arguments: [
            ([0x00, 0x00, 0x00] as [UInt8], "AAAA"),
            ([0xFB, 0xEF, 0xFF] as [UInt8], "--__"),
            ([0xFF, 0xFF] as [UInt8], "__8="),
            ([0x00, 0xFF, 0x80, 0x7F, 0x3E, 0x3F] as [UInt8], "AP-Afz4_"),
            ([0xFF, 0xEF, 0xFF, 0xEF] as [UInt8], "_-__7w=="),
        ]
    )
    func `bytes at the ends of their range are encoded`(values: [UInt8], expected: String) {
        let encoded: [ASCII.Code] = IETF.RFC.`4648`.Base64.URL.encode(octets(values))

        #expect(text(encoded) == expected)
        #expect(IETF.RFC.`4648`.Base64.URL.decode(expected) == octets(values))
    }

    @Test(arguments: [1, 2, 3, 4, 5, 10, 20, 50, 100, 1400])
    func `any length survives a round trip`(size: Int) {
        let bytes = octets((0..<size).map { UInt8($0 % 256) })
        let encoded: [ASCII.Code] = IETF.RFC.`4648`.Base64.URL.encode(bytes)

        #expect(IETF.RFC.`4648`.Base64.URL.decode(encoded) == bytes)
    }

    @Test func `padding can be required or refused`() {
        #expect(IETF.RFC.`4648`.Base64.URL.decode("Zg==", padding: .included) == octets("f"))
        #expect(IETF.RFC.`4648`.Base64.URL.decode("Zg", padding: .included) == nil)
        #expect(IETF.RFC.`4648`.Base64.URL.decode("Zg", padding: .omitted) == octets("f"))
        #expect(IETF.RFC.`4648`.Base64.URL.decode("Zg==", padding: .omitted) == nil)
        #expect(IETF.RFC.`4648`.Base64.URL.decode("Zg") == octets("f"))
        #expect(IETF.RFC.`4648`.Base64.URL.decode("Zg==") == octets("f"))
        #expect([Byte](base64URLEncoded: "Zg==", padding: .omitted) == nil)
    }
}
