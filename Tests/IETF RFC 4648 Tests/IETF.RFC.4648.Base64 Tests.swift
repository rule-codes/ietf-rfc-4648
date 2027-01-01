import ASCII
import Binary
import Foundation
import IETF_RFC_4648
import Testing

private func octets(_ values: [UInt8]) -> [Byte] { values.map(Byte.init(bitPattern:)) }
private func octets(_ text: String) -> [Byte] { text.utf8.map(Byte.init(bitPattern:)) }
private func codes(_ text: String) throws -> [ASCII.Code] { try text.utf8.map { try ASCII.Code(Byte(bitPattern: $0)) } }
private func text(_ codes: [ASCII.Code]) -> String { String(decoding: codes.map(\.underlying), as: UTF8.self) }

@Suite struct `IETF.RFC.4648.Base64 Tests` {
    static let bytes = octets("foob")
    static let encoded = "Zm9vYg=="

    @Test(
        .tags(.`section 3.2`, .`section 3.5`, .`section 4`, .`section 10`),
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
        let withPadding: [ASCII.Code] = IETF.RFC.`4648`.Base64.encode(bytes, padding: .included)
        let withoutPadding: [ASCII.Code] = IETF.RFC.`4648`.Base64.encode(bytes, padding: .omitted)

        #expect(text(withPadding) == padded)
        #expect(text(withoutPadding) == unpadded)
        #expect(IETF.RFC.`4648`.Base64.decode(padded) == bytes)
    }

    @Test(.tags(.`section 4`)) func `the alphabet is the one of the RFC`() {
        #expect(IETF.RFC.`4648`.Base64.alphabet.symbols == [Byte](utf8: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"))
    }

    @Test(.tags(.`section 3.2`)) func `bytes are appended to a buffer, padded as the form asks`() {
        var buffer: [ASCII.Code] = []
        IETF.RFC.`4648`.Base64.encode(Self.bytes, into: &buffer)

        #expect(text(buffer) == Self.encoded)
    }

    @Test func `bytes are appended to a buffer of bytes after what it holds`() {
        var buffer = octets("> ")
        IETF.RFC.`4648`.Base64.encode(Self.bytes, into: &buffer)

        #expect(buffer == octets("> " + Self.encoded))
    }

    @Test func `bytes are appended to a string after what it holds`() {
        var string = "> "
        IETF.RFC.`4648`.Base64.encode(Self.bytes, into: &string)

        #expect(string == "> " + Self.encoded)
    }

    @Test func `one code stands for its value`() {
        #expect(IETF.RFC.`4648`.Base64.decode(sextet: .Z) == 25)
        #expect(IETF.RFC.`4648`.Base64.decode(sextet: .equalsSign) == nil)
    }

    @Test func `codes are decoded into a buffer`() throws {
        var buffer: [Byte] = []
        let decoded = IETF.RFC.`4648`.Base64.decode(try codes(Self.encoded), into: &buffer)

        #expect(decoded)
        #expect(buffer == Self.bytes)
        #expect(IETF.RFC.`4648`.Base64.decode(try codes(Self.encoded)) == Self.bytes)
    }

    @Test func `an integer is read when the bytes fill its width exactly`() throws {
        let encoded = try codes(String.base64(UInt32(123_456)))
        let value: UInt32? = IETF.RFC.`4648`.Base64.decode(encoded)
        let narrow: UInt8? = IETF.RFC.`4648`.Base64.decode(encoded)
        let wide: UInt64? = IETF.RFC.`4648`.Base64.decode(encoded)
        let empty: UInt32? = IETF.RFC.`4648`.Base64.decode([ASCII.Code]())

        #expect(value == 123_456)
        #expect(narrow == nil)
        #expect(wide == nil)
        #expect(empty == nil)
    }

    @Test func `the wrapper of bytes encodes them in every form`() {
        let wrapper = IETF.RFC.`4648`.Base64.Wrapper(Self.bytes)
        var buffer: [ASCII.Code] = []
        wrapper.encode(into: &buffer)

        #expect(text(buffer) == Self.encoded)
        #expect(wrapper.encoded() == Self.encoded)
        #expect(wrapper() == Self.encoded)
    }

    @Test func `the wrapper of codes decodes them`() throws {
        let wrapper = IETF.RFC.`4648`.Base64.Wrapper(try codes(Self.encoded))
        var buffer: [Byte] = []
        let decoded = wrapper.decode(into: &buffer)

        #expect(decoded)
        #expect(buffer == Self.bytes)
        #expect(wrapper.decoded() == Self.bytes)
        #expect(wrapper.decoded(as: UInt32.self) == 0x666F_6F62)
    }

    @Test func `the wrapper of text decodes it, and refuses what is not the encoding`() {
        var buffer: [Byte] = []
        let decoded = Self.encoded.base64.decode(into: &buffer)
        let refused = "é".base64.decode(into: &buffer)

        #expect(decoded)
        #expect(refused == false)
        #expect(buffer == Self.bytes)
        #expect(Self.encoded.base64.decoded() == Self.bytes)
        #expect(Self.encoded.base64.decoded(as: UInt32.self) == 0x666F_6F62)
        #expect("é".base64.decoded(as: UInt32.self) == nil)
        #expect("!!!!".base64.decoded() == nil)
    }

    @Test(arguments: ["Zm9v\nYmFy", "Zm9v\tYmFy", "Zm9v YmFy", "Zm9v\n\t YmFy", "Zm9v\u{0B}YmFy", "Zm9v\u{0C}YmFy", "Zm9v\r\n\t \u{0B}\u{0C}YmFy"])
    func `lenient decoding skips whitespace that strict decoding refuses`(input: String) {
        #expect(IETF.RFC.`4648`.Base64.decode(input, strictness: .lenient) == octets("foobar"))
        #expect(IETF.RFC.`4648`.Base64.decode(input) == nil)
    }

    @Test(.tags(.`section 3.5`), arguments: [("AB==", "AA==", 1), ("AAB=", "AAA=", 2)])
    func `strict decoding refuses trailing bits that lenient decoding drops`(input: String, canonical: String, count: Int) {
        let zeros = octets([UInt8](repeating: 0, count: count))

        #expect(IETF.RFC.`4648`.Base64.decode(input, strictness: .lenient) == zeros)
        #expect(IETF.RFC.`4648`.Base64.decode(input, strictness: .strict) == nil)
        #expect(IETF.RFC.`4648`.Base64.decode(canonical, strictness: .strict) == zeros)
    }

    @Test(.tags(.`section 3.3`, .`section 12`), arguments: ["Zm9v!!!!", "Zm9", "Z", "Zg==X", "Zg==Zm8=", "AAAA====", "MY=X", "!!!!", "Zm\u{80}v", "Zm\u{FF}v", "\u{80}\u{FF}=="])
    func `text that is not the encoding is refused`(input: String) {
        #expect(IETF.RFC.`4648`.Base64.decode(input) == nil)
    }

    @Test(arguments: ["Zg=", "Zm9v===", "===="])
    func `a final group carries its full padding or none`(input: String) {
        #expect(IETF.RFC.`4648`.Base64.decode(input) == nil)
    }

    @Test(
        .tags(.`section 4`),
        arguments: [
            ([0x00, 0x00, 0x00] as [UInt8], "AAAA"),
            ([0xFF, 0xFF, 0xFF] as [UInt8], "////"),
            ([0x00, 0xFF, 0x80, 0x7F] as [UInt8], "AP+Afw=="),
            ([0xFB, 0xEF, 0xFF] as [UInt8], "++//"),
        ]
    )
    func `bytes at the ends of their range are encoded`(values: [UInt8], expected: String) {
        let encoded: [ASCII.Code] = IETF.RFC.`4648`.Base64.encode(octets(values))

        #expect(text(encoded) == expected)
        #expect(IETF.RFC.`4648`.Base64.decode(expected) == octets(values))
    }

    @Test(
        .tags(.`section 9`),
        arguments: [
            ([0x14, 0xFB, 0x9C, 0x03, 0xD9, 0x7E] as [UInt8], "FPucA9l+"),
            ([0x14, 0xFB, 0x9C, 0x03, 0xD9] as [UInt8], "FPucA9k="),
            ([0x14, 0xFB, 0x9C, 0x03] as [UInt8], "FPucAw=="),
        ]
    )
    func `the RFC 4648 section 9 examples, written and read`(values: [UInt8], expected: String) {
        let encoded: [ASCII.Code] = IETF.RFC.`4648`.Base64.encode(octets(values))

        #expect(text(encoded) == expected)
        #expect(IETF.RFC.`4648`.Base64.decode(expected) == octets(values))
    }

    @Test(.tags(.`section 12`), arguments: ["\u{0}", "\u{0}Zm9v", "Zm9v\u{0}", "Zm\u{0}v", "Zm9v\u{0}YmFy", "Zg\u{0}=", "Zg==\u{0}"])
    func `a NUL character is refused`(input: String) throws {
        #expect(IETF.RFC.`4648`.Base64.decode(input) == nil)
        #expect(IETF.RFC.`4648`.Base64.decode(input, strictness: .lenient) == nil)
        #expect(IETF.RFC.`4648`.Base64.decode(try codes(input)) == nil)
    }

    @Test(.tags(.`section 3.3`, .`section 4`)) func `of the ASCII characters exactly those of the alphabet are taken`() {
        let taken = (0..<128).map { String(Unicode.Scalar(UInt8($0))) }
            .filter { IETF.RFC.`4648`.Base64.decode($0 + "AAA") != nil }

        #expect(Set(taken) == Set("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/".map { String($0) }))
    }

    @Test(arguments: [1, 2, 3, 4, 5, 10, 20, 50, 100, 1400])
    func `any length survives a round trip`(size: Int) {
        let bytes = octets((0..<size).map { UInt8($0 % 256) })
        let encoded: [ASCII.Code] = IETF.RFC.`4648`.Base64.encode(bytes)

        #expect(IETF.RFC.`4648`.Base64.decode(encoded) == bytes)
    }

    @Test(arguments: [("Zg", "f"), ("Zm8", "fo"), ("Zm9v", "foo"), ("Zg==", "f")])
    func `padded and unpadded text is read when padding is optional`(input: String, expected: String) {
        #expect(IETF.RFC.`4648`.Base64.decode(input, padding: .optional) == octets(expected))
        #expect(input.base64.decoded(padding: .optional) == octets(expected))
    }

    @Test(arguments: ["Zg", "Zm8"])
    func `padding is required unless it is omitted`(input: String) {
        #expect(IETF.RFC.`4648`.Base64.decode(input) == nil)
    }

    @Test(.tags(.`section 3.3`)) func `an unqualified decode is a strict one`() {
        #expect(IETF.RFC.`4648`.Base64.decode("Zm9v YmFy") == nil)
        #expect("Zm9v YmFy".base64.decoded() == nil)
        #expect([Byte](base64Encoded: "Zm9v YmFy") == nil)
        #expect(IETF.RFC.`4648`.Base64.decode("Zm9v YmFy", strictness: .lenient) != nil)
    }

    @Test func `padding can be required or refused`() {
        #expect(IETF.RFC.`4648`.Base64.decode("Zg==", padding: .included) == octets("f"))
        #expect(IETF.RFC.`4648`.Base64.decode("Zg", padding: .included) == nil)
        #expect(IETF.RFC.`4648`.Base64.decode("Zg", padding: .omitted) == octets("f"))
        #expect(IETF.RFC.`4648`.Base64.decode("Zg==", padding: .omitted) == nil)
        #expect(IETF.RFC.`4648`.Base64.decode("Zm9v", padding: .omitted) == octets("foo"))
    }

    @Test(arguments: [
        "Hello, World!", "The quick brown fox jumps over the lazy dog", "1234567890", "!@#$%^&*()_+-=[]{}|;':\",./<>?",
        "αβγδεζηθικλμνξοπρστυφχψω", "你好世界", "こんにちは世界", "🚀🌟💻🎉🔥", "Iñtërnâtiônàlizætiøn", "", " ", "\n\r\t",
        String(repeating: "A", count: 1000), String(repeating: "😀", count: 100),
    ])
    func `UTF-8 text is encoded as Foundation encodes it`(input: String) {
        let data = Data(input.utf8)
        let encoded = String.base64(octets(input))

        #expect(encoded == data.base64EncodedString())
        #expect(IETF.RFC.`4648`.Base64.decode(encoded) == octets(input))
    }

    @Test(arguments: [
        1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 15, 16, 17, 31, 32, 33, 63, 64, 65, 100, 127, 128, 129, 255, 256, 257, 511, 512, 513, 1000,
        1023, 1024, 1025,
    ])
    func `every length and every byte value agree with Foundation`(length: Int) {
        let values = (0..<length).map { UInt8($0 % 256) }
        let encoded = String.base64(octets(values))

        #expect(encoded == Data(values).base64EncodedString())
        #expect(IETF.RFC.`4648`.Base64.decode(encoded) == octets(values))
    }

    @Test func `every pair and sampled triples of byte values agree with Foundation`() {
        let pairs = stride(from: 0, through: 255, by: 17).flatMap { i in stride(from: 0, through: 255, by: 17).map { [UInt8(i), UInt8($0)] } }
        let steps: [UInt8] = [0, 51, 102, 153, 204, 255]
        let triples = steps.flatMap { i in steps.flatMap { j in steps.map { [i, j, $0] } } }
        let inputs = pairs + triples + (0...255).map { [UInt8($0)] }

        #expect(inputs.allSatisfy { text(IETF.RFC.`4648`.Base64.encode(octets($0))) == Data($0).base64EncodedString() })
    }

    @Test(.tags(.`section 3.1`)) func `repeated, alternating and seeded patterns agree with Foundation, without line breaks`() {
        var state: UInt64 = 42
        let random = (0..<2000).map { _ in
            state = state &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
            return UInt8(truncatingIfNeeded: state >> 33)
        }
        let inputs: [[UInt8]] = [
            Array(repeating: 0x00, count: 1000), Array(repeating: 0xFF, count: 1000), Array(repeating: 0xAA, count: 1000),
            (0..<300).map { [0x00, 0x80, 0xFF][$0 % 3] }, (0..<200).map { [0x55, 0xAA][$0 % 2] }, random,
        ]

        for values in inputs {
            let encoded = String.base64(octets(values))

            #expect(encoded == Data(values).base64EncodedString())
            #expect(encoded.utf8.allSatisfy { $0 != 0x0A && $0 != 0x0D })
            #expect(IETF.RFC.`4648`.Base64.decode(encoded) == octets(values))
        }
    }

    @Test(arguments: ["", "Zg==", "Zm8=", "Zm9v", "YWJjZA==", "dGVzdA==", "SGVsbG8gV29ybGQh", "////", "++++", "MDEyMzQ1Njc4OQ=="])
    func `valid text is read as Foundation reads it`(input: String) {
        #expect(IETF.RFC.`4648`.Base64.decode(input) == Data(base64Encoded: input).map { $0.map(Byte.init(bitPattern:)) })
    }

    @Test(arguments: ["!!!!", "Zm9", "Zm9v\nYmFy"])
    func `Foundation refuses what strict decoding refuses`(input: String) {
        #expect(Data(base64Encoded: input) == nil)
        #expect(IETF.RFC.`4648`.Base64.decode(input, strictness: .strict) == nil)
    }

    @Test func `the wrapper of bytes reaches the URL-safe one`() {
        let bytes = octets([0xFB, 0xEF, 0xFF])

        #expect(IETF.RFC.`4648`.Base64.Wrapper(bytes).url.encoded() == "--__")
    }
}
