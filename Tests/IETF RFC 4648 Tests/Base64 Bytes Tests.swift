import IETF_RFC_4648
import Testing

extension `IETF.RFC.4648.Base64 Tests` {
    @Suite
    struct Bytes {

        @Test(arguments: [("", ""), ("f", "Zg=="), ("fo", "Zm8="), ("foobar", "Zm9vYmFy")])
        func `bytes are written as padded Base64 text and read back`(input: String, expected: String) throws {
            let value = IETF.RFC.`4648`.Base64.Bytes(bytes: input.utf8.map(Byte.init(bitPattern:)))
            #expect(value.text == expected)
            #expect("\(value)" == expected)
            #expect(try IETF.RFC.`4648`.Base64.Bytes(expected) == value)
        }

        @Test(arguments: ["Zg=", "Zg", "Z!==", "Zm9v YmFy"])
        func `text that is not padded Base64 is refused`(text: String) {
            #expect(throws: IETF.RFC.`4648`.Base64.Bytes.Error.invalid) {
                try IETF.RFC.`4648`.Base64.Bytes(text)
            }
        }
    }
}
