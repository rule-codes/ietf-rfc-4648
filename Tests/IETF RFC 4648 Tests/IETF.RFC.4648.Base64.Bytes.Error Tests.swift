import IETF_RFC_4648
import Testing

@Suite struct `IETF.RFC.4648.Base64.Bytes.Error Tests` {
    @Test(arguments: ["Zg=", "Zg", "Z!==", "Zm9v YmFy"])
    func `text that is not padded Base64 is refused as invalid`(text: String) {
        #expect(throws: IETF.RFC.`4648`.Base64.Bytes.Error.invalid) {
            try IETF.RFC.`4648`.Base64.Bytes(text)
        }
    }
}
