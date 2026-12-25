import IETF_RFC_4648
import Testing

private func octets(_ text: String) -> [Byte] { text.utf8.map(Byte.init(bitPattern:)) }

@Suite struct `IETF.RFC.4648.Base64.Encoder Tests` {
    @Test func `bytes are written with the form's own padding unless asked otherwise`() {
        #expect(String.base64(octets("f")) == "Zg==")
        #expect(String.base64(octets("f"), padding: .omitted) == "Zg")
        #expect(String.base64(octets("f"), padding: .included) == "Zg==")
        #expect(String.base64(octets("")).isEmpty)
    }

    @Test(
        arguments: [
            (String.base64(UInt8(0)), "AA=="),
            (String.base64(UInt8(255)), "/w=="),
            (String.base64(UInt16(258)), "AQI="),
            (String.base64(UInt32(0)), "AAAAAA=="),
            (String.base64(UInt32(123456)), "AAHiQA=="),
            (String.base64(UInt64(1)), "AAAAAAAAAAE="),
            (String.base64(UInt32(4_294_967_295)), "/////w=="),
            (String.base64(UInt32(123_456), padding: .omitted), "AAHiQA"),
            (String.base64(Int32(-1)), "/////w=="),
        ] as [(String, String)]
    )
    func `an integer is written big-endian at its full width`(written: String, expected: String) {
        #expect(written == expected)
    }

    @Test func `the URL-safe form is reached through the encoder`() {
        #expect(String.base64.url(octets("f")) == "Zg==")
        #expect(String.base64.url(UInt32(0x00FF_FFFF)) == "AP___w==")
    }
}
