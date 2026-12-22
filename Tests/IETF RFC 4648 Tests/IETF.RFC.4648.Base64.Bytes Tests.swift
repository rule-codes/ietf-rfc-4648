import IETF_RFC_4648
import Testing

@Suite struct `IETF.RFC.4648.Base64.Bytes Tests` {
    @Test(arguments: [("", ""), ("f", "Zg=="), ("fo", "Zm8="), ("foobar", "Zm9vYmFy")])
    func `bytes are written as padded Base64 text and read back`(input: String, expected: String) throws {
        let value = IETF.RFC.`4648`.Base64.Bytes(bytes: input.utf8.map(Byte.init(bitPattern:)))

        #expect(value.text == expected)
        #expect(value.description == expected)
        #expect(try IETF.RFC.`4648`.Base64.Bytes(expected) == value)
    }
}
