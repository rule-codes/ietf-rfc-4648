import IETF_RFC_4648
import Testing

enum `IETF.RFC.4648.Base64 Input Tests` {}

extension `IETF.RFC.4648.Base64 Input Tests` {
    @Suite
    struct `Decode rejects or skips input` {

        @Test(arguments: ["Zm\u{80}v", "Zm\u{FF}v", "\u{80}\u{FF}=="])
        func `Text holding an octet of 0x80 or more is rejected`(text: String) {
            #expect([Byte](base64Encoded: text) == nil)
            #expect(IETF.RFC.`4648`.Base64.isValid(text) == false)
        }

        @Test
        func `A decode table shorter than the code rejects it`() {
            let table = Array(IETF.RFC.`4648`.Base64.encodingTable.decode.prefix(0x41))
            let codes: [ASCII.Code] = [.z, .z, .z, .z]
            let decoded = IETF.RFC.`4648`.decodeBase64(codes, decodeTable: table, requirePadding: true) { _ in }
            #expect(decoded == false)
        }

        @Test(arguments: [("Zg", "f"), ("Zm8", "fo"), ("Zm9v", "foo"), ("Zg==", "f")])
        func `Unpadded input decodes when padding is omitted`(text: String, expected: String) {
            let bytes = expected.utf8.map(Byte.init(bitPattern:))
            #expect([Byte](base64Encoded: text, padding: .omitted) == bytes)
            #expect(text.base64.decoded(padding: .omitted) == bytes)
        }

        @Test(arguments: ["Zg", "Zm8"])
        func `Unpadded input is rejected when padding is included`(text: String) {
            #expect([Byte](base64Encoded: text) == nil)
        }

        @Test(arguments: ["Zm9v\u{0B}YmFy", "Zm9v\u{0C}YmFy", "Zm9v\r\n\t \u{0B}\u{0C}YmFy"])
        func `Lenient decode skips all RFC 7468 whitespace`(text: String) {
            let bytes = "foobar".utf8.map(Byte.init(bitPattern:))
            #expect([Byte](base64Encoded: text) == bytes)
            #expect([Byte](base64Encoded: text, strictness: .strict) == nil)
        }
    }
}
