import IETF_RFC_4648
import Testing

private func octets(_ text: String) -> [Byte] { text.utf8.map(Byte.init(bitPattern:)) }

@Suite struct `IETF.RFC.4648.Base32.Hex.Encoder Tests` {
    @Test func `bytes are written with the form's own padding unless asked otherwise`() {
        #expect(String.base32Hex(octets("f")) == "CO======")
        #expect(String.base32Hex(octets("f"), padding: .omitted) == "CO")
        #expect(String.base32Hex(octets("f"), padding: .included) == "CO======")
        #expect(String.base32Hex(octets("")).isEmpty)
    }

    @Test(
        arguments: [
            (String.base32Hex(UInt8(0)), "00======"),
            (String.base32Hex(UInt8(255)), "VS======"),
            (String.base32Hex(UInt16(258)), "0410===="),
            (String.base32Hex(UInt32(0)), "0000000="),
            (String.base32Hex(UInt32(123456)), "000U4G0="),
            (String.base32Hex(UInt64(1)), "0000000000002==="),
            (String.base32Hex(UInt32(4_294_967_295)), "VVVVVVO="),
            (String.base32Hex(UInt32(123_456), padding: .omitted), "000U4G0"),
        ] as [(String, String)]
    )
    func `an integer is written big-endian at its full width`(written: String, expected: String) {
        #expect(written == expected)
    }

}
