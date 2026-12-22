import IETF_RFC_4648
import Testing

private func octets(_ text: String) -> [Byte] { text.utf8.map(Byte.init(bitPattern:)) }

@Suite struct `IETF.RFC.4648.Base32.Encoder Tests` {
    @Test func `bytes are written with the form's own padding unless asked otherwise`() {
        #expect(String.base32(octets("f")) == "MY======")
        #expect(String.base32(octets("f"), padding: .omitted) == "MY")
        #expect(String.base32(octets("f"), padding: .included) == "MY======")
        #expect(String.base32(octets("")).isEmpty)
    }

    @Test(
        arguments: [
            (String.base32(UInt8(0)), "AA======"),
            (String.base32(UInt8(255)), "74======"),
            (String.base32(UInt16(258)), "AEBA===="),
            (String.base32(UInt32(0)), "AAAAAAA="),
            (String.base32(UInt32(123456)), "AAA6EQA="),
            (String.base32(UInt64(1)), "AAAAAAAAAAAAC==="),
            (String.base32(UInt32(4_294_967_295)), "777777Y="),
            (String.base32(UInt32(123_456), padding: .omitted), "AAA6EQA"),
        ] as [(String, String)]
    )
    func `an integer is written big-endian at its full width`(written: String, expected: String) {
        #expect(written == expected)
    }

    @Test func `the extended hex form is reached through the encoder`() {
        #expect(String.base32.hex(octets("f")) == "CO======")
    }
}
