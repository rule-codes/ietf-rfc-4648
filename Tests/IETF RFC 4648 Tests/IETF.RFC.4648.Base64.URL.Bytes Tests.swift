import IETF_RFC_4648
import Testing

@Suite struct `IETF.RFC.4648.Base64.URL.Bytes Tests` {
    @Test(arguments: [("", ""), ("f", "Zg=="), ("fo", "Zm8="), ("\u{FB}\u{FF}", "w7vDvw==")])
    func `bytes are written as padded base64url text and read back`(input: String, expected: String) throws {
        let value = IETF.RFC.`4648`.Base64.URL.Bytes(bytes: input.utf8.map(Byte.init(bitPattern:)))

        #expect(value.text == expected)
        #expect(value.description == expected)
        #expect(try IETF.RFC.`4648`.Base64.URL.Bytes(expected) == value)
    }

    @Test
    func `text without padding reads, and the URL alphabet is the one that counts`() throws {
        #expect(try IETF.RFC.`4648`.Base64.URL.Bytes("-_8").bytes == [0xFB, 0xFF].map { Byte(bitPattern: $0) })
        #expect(throws: IETF.RFC.`4648`.Base64.URL.Bytes.Error.self) { try IETF.RFC.`4648`.Base64.URL.Bytes("+/8=") }
    }
}
