import IETF_RFC_4648
import Testing

private func octets(_ text: String) -> [Byte] { text.utf8.map(Byte.init(bitPattern:)) }

@Suite struct `IETF.RFC.4648.Base64.URL.Encoder Tests` {
    @Test func `bytes are written with the form's own padding unless asked otherwise`() {
        #expect(String.base64URL(octets("f")) == "Zg")
        #expect(String.base64URL(octets("f"), padding: .omitted) == "Zg")
        #expect(String.base64URL(octets("f"), padding: .included) == "Zg==")
        #expect(String.base64URL(octets("")).isEmpty)
    }

    @Test(
        arguments: [
            (String.base64URL(UInt8(0)), "AA"),
            (String.base64URL(UInt8(255)), "_w"),
            (String.base64URL(UInt16(258)), "AQI"),
            (String.base64URL(UInt32(0)), "AAAAAA"),
            (String.base64URL(UInt32(123456)), "AAHiQA"),
            (String.base64URL(UInt64(1)), "AAAAAAAAAAE"),
            (String.base64URL(UInt32(4_294_967_295)), "_____w"),
            (String.base64URL(UInt32(123_456), padding: .included), "AAHiQA=="),
        ] as [(String, String)]
    )
    func `an integer is written big-endian at its full width`(written: String, expected: String) {
        #expect(written == expected)
    }

}
