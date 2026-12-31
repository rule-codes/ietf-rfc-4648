import IETF_RFC_4648
import Testing

@Suite struct `IETF.RFC.4648.Base64.URL.Unpadded Tests` {

    @Test
    func `text is written without padding and read with or without it`() throws {
        let value = IETF.RFC.`4648`.Base64.URL.Unpadded(bytes: [0xFB, 0xFF].map { Byte(bitPattern: $0) })

        #expect(value.text == "-_8")
        #expect(value.description == "-_8")
        #expect(try IETF.RFC.`4648`.Base64.URL.Unpadded("-_8") == value)
        #expect(try IETF.RFC.`4648`.Base64.URL.Unpadded("-_8=") == value)
        #expect(throws: IETF.RFC.`4648`.Base64.URL.Unpadded.Error.self) { try IETF.RFC.`4648`.Base64.URL.Unpadded("+/8") }
    }
}
