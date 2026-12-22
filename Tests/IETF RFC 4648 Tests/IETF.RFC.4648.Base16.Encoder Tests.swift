import IETF_RFC_4648
import Testing

private func octets(_ text: String) -> [Byte] { text.utf8.map(Byte.init(bitPattern:)) }

@Suite struct `IETF.RFC.4648.Base16.Encoder Tests` {
    @Test func `bytes are written lowercase unless asked otherwise`() {
        let bytes = [0x00, 0x0F, 0xFF, 0xAB, 0xCD, 0xEF].map { Byte(bitPattern: UInt8($0)) }

        #expect(String.hex(bytes) == "000fffabcdef")
        #expect(String.base16(bytes) == "000fffabcdef")
        #expect(String.hex(bytes, case: .upper) == "000FFFABCDEF")
        #expect(String.hex(octets("")).isEmpty)
    }

    @Test(
        arguments: [
            (String.hex(UInt8(0)), "0x00"), (String.hex(UInt8(15)), "0x0f"), (String.hex(UInt8(16)), "0x10"), (String.hex(UInt8.max), "0xff"),
            (String.hex(UInt16(255)), "0x00ff"), (String.hex(UInt16(0xABCD)), "0xabcd"), (String.hex(UInt16.max), "0xffff"),
            (String.hex(UInt32(123_456)), "0x0001e240"), (String.hex(UInt32(0xDEAD_BEEF)), "0xdeadbeef"), (String.hex(UInt32.max), "0xffffffff"),
            (String.hex(UInt64(0)), "0x0000000000000000"), (String.hex(UInt64(0x1234_5678_9ABC_DEF0)), "0x123456789abcdef0"),
            (String.hex(UInt64.max), "0xffffffffffffffff"), (String.hex(Int8(-1)), "0xff"), (String.hex(Int8(-128)), "0x80"),
            (String.hex(Int8(127)), "0x7f"), (String.hex(Int16(-1)), "0xffff"), (String.hex(Int32(-1)), "0xffffffff"),
            (String.hex(UInt(42)), "0x" + String(repeating: "0", count: UInt.bitWidth / 4 - 2) + "2a"),
            (String.hex(Int(42)), "0x" + String(repeating: "0", count: Int.bitWidth / 4 - 2) + "2a"),
            (String.hex(Int64(42)), "0x000000000000002a"),
        ] as [(String, String)]
    )
    func `an integer is written big-endian at its full width, after a prefix`(written: String, expected: String) {
        #expect(written == expected)
    }

    @Test func `the prefix and the case of an integer can be chosen`() {
        #expect(String.hex(UInt8(255), prefix: "") == "ff")
        #expect(String.hex(UInt8(255), prefix: "#") == "#ff")
        #expect(String.hex(UInt16(0xABCD), case: .upper) == "0xABCD")
    }
}
