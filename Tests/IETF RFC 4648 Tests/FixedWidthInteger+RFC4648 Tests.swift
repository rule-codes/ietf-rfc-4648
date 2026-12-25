import IETF_RFC_4648
import Testing

@Suite struct `FixedWidthInteger+RFC4648 Tests` {
    @Test(arguments: [
        UInt32(0), 1, 255, 256, 65535, 123_456, 0xDEAD_BEEF, .max,
    ])
    func `an integer survives each encoding`(value: UInt32) {
        #expect(UInt32(base64Encoded: String.base64(value)) == value)
        #expect(UInt32(base64URLEncoded: String.base64URL(value)) == value)
        #expect(UInt32(base32Encoded: String.base32(value)) == value)
        #expect(UInt32(base32Encoded: String.base32(value).lowercased()) == value)
        #expect(UInt32(base32HexEncoded: String.base32Hex(value)) == value)
        #expect(UInt32(hexEncoded: String.hex(value)) == value)
        #expect(UInt32(hexEncoded: String.hex(value, prefix: "0x"), prefix: .accepted) == value)
    }

    @Test func `every width, signed or not, is read back`() {
        #expect(UInt8(base64Encoded: "Kg==") == 42)
        #expect(UInt16(base64Encoded: "q80=") == 0xABCD)
        #expect(UInt64(base64Encoded: "EjRWeJq83vA=") == 0x1234_5678_9ABC_DEF0)
        #expect(Int8(base64Encoded: String.base64(Int8(-128))) == -128)
        #expect(Int16(base64Encoded: String.base64(Int16(-1))) == -1)
        #expect(Int32(base64Encoded: String.base64(Int32.min)) == .min)
        #expect(Int64(base64Encoded: String.base64(Int64(-1))) == -1)
        #expect(Int(base64Encoded: String.base64(Int(42))) == 42)
        #expect(UInt(base64Encoded: String.base64(UInt(42))) == 42)
        #expect(UInt8(hexEncoded: "ab") == 0xAB)
        #expect(UInt16(hexEncoded: "ffff") == 0xFFFF)
        #expect(UInt64(hexEncoded: "ffffffffffffffff") == .max)
    }

    @Test(arguments: ["deadbeef", "0xdeadbeef", "0XDEADBEEF", "0xDEADBEEF", "DEADBEEF"])
    func `a hex integer may carry a prefix when asked to`(text: String) {
        #expect(UInt32(hexEncoded: text, prefix: .accepted) == 0xDEAD_BEEF)
        #expect((UInt32(hexEncoded: text) == nil) == text.lowercased().hasPrefix("0x"))
    }

    @Test func `the wrong number of bytes gives no integer`() {
        #expect(UInt8(base64Encoded: "AAHiQA==") == nil)
        #expect(UInt64(base64Encoded: "AAHiQA==") == nil)
        #expect(UInt32(hexEncoded: "BEEF") == nil)
    }

    @Test func `text that is not the encoding, or is empty, gives no integer`() {
        #expect(UInt32(base64Encoded: "invalid!@#$") == nil)
        #expect(UInt32(base64URLEncoded: "Zg+A") == nil)
        #expect(UInt32(base32Encoded: "189") == nil)
        #expect(UInt32(base32HexEncoded: "XYZ!") == nil)
        #expect(UInt32(hexEncoded: "GHIJK") == nil)
        #expect(UInt32(base64Encoded: "") == nil)
        #expect(UInt32(base64URLEncoded: "") == nil)
        #expect(UInt32(base32Encoded: "") == nil)
        #expect(UInt32(base32HexEncoded: "") == nil)
        #expect(UInt32(hexEncoded: "") == nil)
    }
}
