import ASCII_Code
import IETF_RFC_4648
import Testing

private func octets(_ text: String) -> [Byte] { text.utf8.map(Byte.init(bitPattern:)) }
private func text(_ codes: [ASCII.Code]) -> String { String(decoding: codes.map(\.underlying), as: UTF8.self) }

@Suite struct `IETF.RFC.4648.Base16.Encoder Tests` {
    @Test func `bytes are written uppercase unless asked otherwise`() {
        let bytes = [0x00, 0x0F, 0xFF, 0xAB, 0xCD, 0xEF].map { Byte(bitPattern: UInt8($0)) }

        #expect(String.hex(bytes) == "000FFFABCDEF")
        #expect(String.base16(bytes) == "000FFFABCDEF")
        #expect(String.hex(bytes, case: .lower) == "000fffabcdef")
        #expect(String.hex(octets("")).isEmpty)
    }

    @Test(
        arguments: [
            (String.hex(UInt8(0)), "00"), (String.hex(UInt8(15)), "0F"), (String.hex(UInt8(16)), "10"), (String.hex(UInt8.max), "FF"),
            (String.hex(UInt16(255)), "00FF"), (String.hex(UInt16(0xABCD)), "ABCD"), (String.hex(UInt16.max), "FFFF"),
            (String.hex(UInt32(123_456)), "0001E240"), (String.hex(UInt32(0xDEAD_BEEF)), "DEADBEEF"), (String.hex(UInt32.max), "FFFFFFFF"),
            (String.hex(UInt64(0)), "0000000000000000"), (String.hex(UInt64(0x1234_5678_9ABC_DEF0)), "123456789ABCDEF0"),
            (String.hex(UInt64.max), "FFFFFFFFFFFFFFFF"), (String.hex(Int8(-1)), "FF"), (String.hex(Int8(-128)), "80"),
            (String.hex(Int8(127)), "7F"), (String.hex(Int16(-1)), "FFFF"), (String.hex(Int32(-1)), "FFFFFFFF"),
            (String.hex(UInt(42)), String(repeating: "0", count: UInt.bitWidth / 4 - 2) + "2A"),
            (String.hex(Int(42)), String(repeating: "0", count: Int.bitWidth / 4 - 2) + "2A"),
            (String.hex(Int64(42)), "000000000000002A"),
        ] as [(String, String)]
    )
    func `an integer is written big-endian at its full width, without a prefix`(written: String, expected: String) {
        #expect(written == expected)
    }

    @Test func `the prefix and the case of an integer can be chosen`() {
        #expect(String.hex(UInt8(255), prefix: "0x") == "0xFF")
        #expect(String.hex(UInt8(255), prefix: "#") == "#FF")
        #expect(String.hex(UInt16(0xABCD), case: .lower) == "abcd")
    }

    @Test(arguments: [UInt32(0), 0xAB, 0xDEAD_BEEF, .max])
    func `the default text of an integer is read back by the default reader`(value: UInt32) {
        #expect(UInt32(hexEncoded: String.hex(value)) == value)
    }

    @Test(arguments: [
        ("", "", ""), ("f", "66", "66"), ("fo", "666F", "666f"), ("foo", "666F6F", "666f6f"),
        ("foob", "666F6F62", "666f6f62"), ("fooba", "666F6F6261", "666f6f6261"), ("foobar", "666F6F626172", "666f6f626172"),
    ])
    func `every way to write bytes gives the section 10 vectors, uppercase unless asked otherwise`(input: String, upper: String, lower: String) {
        let bytes = octets(input)
        let codes: [ASCII.Code] = IETF.RFC.`4648`.Base16.encode(bytes)
        var appended: [ASCII.Code] = []
        IETF.RFC.`4648`.Base16.encode(bytes, into: &appended)
        var wrapped: [ASCII.Code] = []
        bytes.hex.encode(into: &wrapped)
        var integers: [ASCII.Code] = []
        for byte in bytes { IETF.RFC.`4648`.Base16.encode(byte.bitPattern, into: &integers) }
        let written = [
            text(codes), text(appended), text(wrapped), text(integers), String.hex(bytes), String.base16(bytes),
            bytes.hex.encoded(), bytes.hex(), bytes.span.hex.encoded(), bytes.span.hex(),
        ]

        #expect(written.allSatisfy { $0 == upper })

        let lowerCodes: [ASCII.Code] = IETF.RFC.`4648`.Base16.encode(bytes, case: .lower)
        var lowerAppended: [ASCII.Code] = []
        IETF.RFC.`4648`.Base16.encode(bytes, into: &lowerAppended, case: .lower)
        var lowerWrapped: [ASCII.Code] = []
        bytes.hex.encode(into: &lowerWrapped, case: .lower)
        var lowerIntegers: [ASCII.Code] = []
        for byte in bytes { IETF.RFC.`4648`.Base16.encode(byte.bitPattern, into: &lowerIntegers, case: .lower) }
        let lowered = [
            text(lowerCodes), text(lowerAppended), text(lowerWrapped), text(lowerIntegers), String.hex(bytes, case: .lower),
            String.base16(bytes, case: .lower), bytes.hex.encoded(case: .lower), bytes.hex(case: .lower),
            bytes.span.hex.encoded(case: .lower), bytes.span.hex(case: .lower),
        ]

        #expect(lowered.allSatisfy { $0 == lower })
    }
}
