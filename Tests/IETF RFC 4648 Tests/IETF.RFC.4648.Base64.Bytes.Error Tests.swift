import Binary
import IETF_RFC_4648
import Testing

@Suite struct `IETF.RFC.4648.Base64.Bytes.Error Tests` {
    @Test(
        arguments: [
            ("Zg=", .length(3)),
            ("Zg", .length(2)),
            ("Z!==", .character(Byte(bitPattern: 0x21), at: 1)),
            ("Zm9v YmFy", .character(Byte(bitPattern: 0x20), at: 4)),
        ] as [(String, IETF.RFC.`4648`.Base64.Bytes.Error)]
    )
    func `text that is not padded Base64 is refused with its fault`(
        text: String,
        expected: IETF.RFC.`4648`.Base64.Bytes.Error
    ) {
        #expect(throws: expected) {
            try IETF.RFC.`4648`.Base64.Bytes(text)
        }
    }
}
