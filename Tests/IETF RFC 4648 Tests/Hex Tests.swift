import ASCII
import IETF_RFC_4648
import Testing

enum `IETF.RFC.4648.Base16 Tests` {}

extension `IETF.RFC.4648.Base16 Tests` {
    @Suite
    struct Test {

        @Test(
            arguments: [
                ("", ""),
                ("f", "66"),
                ("fo", "666f"),
                ("foo", "666f6f"),
                ("foob", "666f6f62"),
                ("fooba", "666f6f6261"),
                ("foobar", "666f6f626172"),
            ]
        )
        func `RFC 4648 test vectors`(input: String, expected: String) {
            let bytes = input.utf8.map(Byte.init(bitPattern:))
            let encoded = String.hex(bytes)
            #expect(encoded == expected, "Encoding '\(input)' should produce '\(expected)'")

            let decoded = [Byte](hexEncoded: encoded)
            #expect(decoded == bytes, "Round-trip failed for '\(input)'")
        }

        @Test
        func `Hex encoding lowercase by default`() {
            let input: [Byte] = ([0xFF, 0xAB, 0xCD] as [UInt8]).map(Byte.init(bitPattern:))
            let encoded = String.hex(input)
            #expect(encoded == "ffabcd")
        }

        @Test
        func `Hex encoding uppercase when requested`() {
            let input: [Byte] = ([0xFF, 0xAB, 0xCD] as [UInt8]).map(Byte.init(bitPattern:))
            let encoded = String.hex(input, case: .upper)
            #expect(encoded == "FFABCD")
        }

        @Test(
            arguments: [
                "ffab",
                "FFAB",
                "FfAb",
                "fFaB",
            ]
        )
        func `Hex decoding is case-insensitive`(encoded: String) {
            let expected: [Byte] = ([0xFF, 0xAB] as [UInt8]).map(Byte.init(bitPattern:))
            let decoded = [Byte](hexEncoded: encoded)
            #expect(decoded == expected, "Case-insensitive decoding should work for '\(encoded)'")
        }

        @Test(
            arguments: [
                ("0xFF", ([0xFF] as [UInt8]).map(Byte.init(bitPattern:))),
                ("0XFF", ([0xFF] as [UInt8]).map(Byte.init(bitPattern:))),
                ("FF", ([0xFF] as [UInt8]).map(Byte.init(bitPattern:))),
                ("0xDEADBEEF", ([0xDE, 0xAD, 0xBE, 0xEF] as [UInt8]).map(Byte.init(bitPattern:))),
                ("0Xdeadbeef", ([0xDE, 0xAD, 0xBE, 0xEF] as [UInt8]).map(Byte.init(bitPattern:))),
            ]
        )
        func `Hex decoding with various prefix formats`(input: String, expected: [Byte]) {
            let decoded = [Byte](hexEncoded: input)
            #expect(decoded == expected, "'\(input)' should decode to \(expected)")
        }

        @Test(
            arguments: [
                "DE AD BE EF",
                "DE\nAD\nBE\nEF",
                "DE\tAD\tBE\tEF",
                "DE AD\nBE\tEF",
                "DEADBEEF",
            ]
        )
        func `Hex decoding with whitespace`(input: String) {
            let expected: [Byte] = ([0xDE, 0xAD, 0xBE, 0xEF] as [UInt8]).map(Byte.init(bitPattern:))
            let decoded = [Byte](hexEncoded: input)
            #expect(decoded == expected, "Whitespace should be ignored in '\(input)'")
        }

        @Test(
            arguments: [
                "GGGG",
                "FFF",
                "FF!!",
                "#FF5733",
            ]
        )
        func `Hex decoding rejects invalid input`(input: String) {
            let decoded = [Byte](hexEncoded: input)
            #expect(decoded == nil, "\(input) should be rejected")
        }

        @Test
        func `Hex encoding all byte values`() {
            for byte in (0...255) {
                let input: [Byte] = [Byte(bitPattern: UInt8(byte))]
                let encoded = String.hex(input)
                let decoded = [Byte](hexEncoded: encoded)
                #expect(decoded == input)
            }
        }

        @Test
        func `Hex encoding all zeros`() {
            let input: [Byte] = ([0x00, 0x00, 0x00] as [UInt8]).map(Byte.init(bitPattern:))
            let encoded = String.hex(input)
            #expect(encoded == "000000")

            let decoded = [Byte](hexEncoded: encoded)
            #expect(decoded == input)
        }

        @Test
        func `Hex encoding all ones`() {
            let input: [Byte] = ([0xFF, 0xFF, 0xFF] as [UInt8]).map(Byte.init(bitPattern:))
            let encoded = String.hex(input)
            #expect(encoded == "ffffff")

            let decoded = [Byte](hexEncoded: encoded)
            #expect(decoded == input)
        }

        @Test
        func `Hex encoding sequential bytes`() {
            let input: [Byte] = ([0x00, 0x01, 0x02, 0x03, 0x04, 0x05] as [UInt8]).map(Byte.init(bitPattern:))
            let encoded = String.hex(input)
            #expect(encoded == "000102030405")

            let decoded = [Byte](hexEncoded: encoded)
            #expect(decoded == input)
        }

        @Test
        func `Hex encoding SHA-256 hash`() {

            let hash: [Byte] =
                ([
                    0xE3, 0xB0, 0xC4, 0x42, 0x98, 0xFC, 0x1C, 0x14,
                    0x9A, 0xFB, 0xF4, 0xC8, 0x99, 0x6F, 0xB9, 0x24,
                    0x27, 0xAE, 0x41, 0xE4, 0x64, 0x9B, 0x93, 0x4C,
                    0xA4, 0x95, 0x99, 0x1B, 0x78, 0x52, 0xB8, 0x55,
                ] as [UInt8]).map(Byte.init(bitPattern:))

            let encoded = String.hex(hash)
            #expect(encoded.count == 64)

            let decoded = [Byte](hexEncoded: encoded)
            #expect(decoded == hash)
        }

        @Test
        func `Hex encoding UUID bytes`() {

            let uuid: [Byte] =
                ([
                    0x12, 0x34, 0x56, 0x78, 0x9A, 0xBC, 0xDE, 0xF0,
                    0x12, 0x34, 0x56, 0x78, 0x9A, 0xBC, 0xDE, 0xF0,
                ] as [UInt8]).map(Byte.init(bitPattern:))

            let encoded = String.hex(uuid)
            let decoded = [Byte](hexEncoded: encoded)
            #expect(decoded == uuid)
        }

        @Test
        func `Hex encoding color values`() {

            let color: [Byte] = ([0xFF, 0x57, 0x33] as [UInt8]).map(Byte.init(bitPattern:))
            let encoded = String.hex(color, case: .upper)
            #expect(encoded == "FF5733")

            let decoded = [Byte](hexEncoded: "#FF5733")
            #expect(decoded == nil)

            let decoded2 = [Byte](hexEncoded: "FF5733")
            #expect(decoded2 == color)
        }

        @Test
        func `Hex round-trip various sizes`() {
            for size in [1, 2, 10, 100, 1000] {
                let input: [Byte] = (0..<size).map { Byte(bitPattern: UInt8($0 % 256)) }
                let encoded = String.hex(input)
                let decoded = [Byte](hexEncoded: encoded)
                #expect(decoded == input)
            }
        }

        @Test
        func `Hex round-trip long string`() {
            let longString = String(repeating: "Hello, World! ", count: 100)
            let input = longString.utf8.map(Byte.init(bitPattern:))
            let encoded = String.hex(input)
            let decoded = [Byte](hexEncoded: encoded)
            #expect(decoded == input)
        }

        @Test(
            arguments: [
                "DEAD",
                "0xDEAD",
                "DE AD",
                "dead",
                "DeAd",
                "0xde ad",
            ]
        )
        func `Hex decoding common format variations`(input: String) {
            let expected: [Byte] = ([0xDE, 0xAD] as [UInt8]).map(Byte.init(bitPattern:))
            let decoded = [Byte](hexEncoded: input)
            #expect(decoded == expected, "'\(input)' should decode to \(expected)")
        }

        @Test
        func `Hex encoding produces consistent output`() {
            let input: [Byte] = ([0xAB, 0xCD, 0xEF] as [UInt8]).map(Byte.init(bitPattern:))

            let encoded1 = String.hex(input)
            let encoded2 = String.hex(input)

            #expect(encoded1 == encoded2)
        }
    }
}

extension `IETF.RFC.4648.Base16 Tests`.Test {
    @Suite
    struct `Edge Case` {
        @Test
        func `leading whitespace before a pair does not swap its nibbles`() {

            #expect([Byte](hexEncoded: " DEAD") == ([0xDE, 0xAD] as [UInt8]).map(Byte.init(bitPattern:)))
        }

        @Test
        func
            `whitespace between prefix-shaped digits and following digits leaves an odd count invalid`()
        {

            #expect([Byte](hexEncoded: "0 12") == nil)
        }

        @Test
        func `whitespace adjacent to the 0x prefix is skipped like any other whitespace`() {
            #expect([Byte](hexEncoded: "0x DEAD") == ([0xDE, 0xAD] as [UInt8]).map(Byte.init(bitPattern:)))
            #expect([Byte](hexEncoded: "0 xDEAD") == ([0xDE, 0xAD] as [UInt8]).map(Byte.init(bitPattern:)))
        }

        @Test
        func `0-prefixed and non-0-prefixed input behave identically around whitespace`() {
            #expect([Byte](hexEncoded: " 0123") == [Byte](hexEncoded: "0123"))
            #expect([Byte](hexEncoded: " 1234") == [Byte](hexEncoded: "1234"))
        }
    }
}

extension `IETF.RFC.4648.Base16 Tests`.Test.`Edge Case` {
    @Test
    func `decode(as:) matches octet semantics of the FixedWidthInteger init family`() throws {
        let codes = try "0xDEADBEEF".utf8.map { try ASCII.Code(Byte(bitPattern: $0)) }
        #expect(IETF.RFC.`4648`.Base16.decode(codes, as: UInt32.self) == 0xDEAD_BEEF)
        #expect(IETF.RFC.`4648`.Base16.decode(codes, as: UInt32.self) == UInt32(hexEncoded: "0xDEADBEEF"))
    }

    @Test
    func `decode(as:) rejects a byte count that does not match the target width`() throws {
        let codes = try "BEEF".utf8.map { try ASCII.Code(Byte(bitPattern: $0)) }
        #expect(IETF.RFC.`4648`.Base16.decode(codes, as: UInt32.self) == nil)
        #expect(IETF.RFC.`4648`.Base16.decode(codes, as: UInt8.self) == nil)
        #expect(UInt32(hexEncoded: "BEEF") == nil)
    }

    @Test
    func `decode(as:) on empty input returns nil like the FixedWidthInteger init family`() {
        let value: UInt32? = IETF.RFC.`4648`.Base16.decode([ASCII.Code]())
        #expect(value == nil)
        #expect(value == UInt32(hexEncoded: ""))
    }
}

extension `IETF.RFC.4648.Base16 Tests`.Test {
    @Suite
    struct `String Round Trip` {
        @Test(
            arguments: [
                ("", "", ""),
                ("f", "66", "66"),
                ("fo", "666f", "666F"),
                ("foo", "666f6f", "666F6F"),
                ("foob", "666f6f62", "666F6F62"),
                ("fooba", "666f6f6261", "666F6F6261"),
                ("foobar", "666f6f626172", "666F6F626172"),
            ]
        )
        func `RFC 4648 Section 10 test vectors, lowercase and uppercase`(
            input: String,
            lowercase: String,
            uppercase: String
        ) {
            let bytes = input.utf8.map(Byte.init(bitPattern:))

            #expect(String.hex(bytes) == lowercase)
            #expect(String.base16(bytes) == lowercase)
            #expect(String.hex(bytes, case: .upper) == uppercase)
            #expect(bytes.hex() == lowercase)

            #expect([Byte](hexEncoded: lowercase) == bytes)
            #expect([Byte](hexEncoded: uppercase) == bytes)
            #expect(lowercase.hex.decoded() == bytes)
            #expect(uppercase.base16.decoded() == bytes)
        }

        @Test
        func `every octet encodes to two lowercase digits and decodes back`() {
            let bytes: [Byte] = (UInt8.min...UInt8.max).map(Byte.init(bitPattern:))
            let encoded = String.hex(bytes)
            #expect(encoded.utf8.count == 512)
            #expect(encoded.utf8.allSatisfy { (0x30...0x39).contains($0) || (0x61...0x66).contains($0) })
            #expect([Byte](hexEncoded: encoded) == bytes)
        }

        @Test(
            arguments: [
                "6",
                "666",
                "6g",
                "g6",
                "66=",
                "66==",
                "0x6",
                "66-6F",
                "é6",
            ]
        )
        func `invalid input is refused`(input: String) {
            #expect([Byte](hexEncoded: input) == nil, "'\(input)' should be refused")
            #expect(input.hex.decoded() == nil, "'\(input)' should be refused")
        }
    }
}

extension `IETF.RFC.4648.Base16 Tests` {
    @Suite
    struct `Entry Points` {
        static let bytes: [Byte] = "foob".utf8.map(Byte.init(bitPattern:))
        static let text = "666f6f62"
        static let codes: [ASCII.Code] = IETF.RFC.`4648`.Base16.encode(bytes)

        @Test
        func `every way to encode gives the same text`() {
            var buffer: [ASCII.Code] = []
            IETF.RFC.`4648`.Base16.encode(Self.bytes, into: &buffer)
            var wrapped: [ASCII.Code] = []
            Self.bytes.hex.encode(into: &wrapped)

            #expect(String(decoding: Self.codes.map(\.underlying), as: UTF8.self) == Self.text)
            #expect(buffer == Self.codes)
            #expect(wrapped == Self.codes)
            #expect(Self.bytes.hex() == Self.text)
            #expect(Self.bytes.hex.encoded() == Self.text)
        }

        @Test
        func `every way to decode the codes gives the bytes back`() {
            var buffer: [Byte] = []
            var wrapped: [Byte] = []

            #expect(IETF.RFC.`4648`.Base16.decode(Self.codes) == Self.bytes)
            #expect(IETF.RFC.`4648`.Base16.decode(Self.codes, into: &buffer))
            #expect(IETF.RFC.`4648`.Base16.decode(Self.codes, as: UInt32.self) == 0x666F_6F62)
            #expect(Self.codes.hex.decoded() == Self.bytes)
            #expect(Self.codes.hex.decode(into: &wrapped))
            #expect(Self.codes.hex.decoded(as: UInt32.self) == 0x666F_6F62)
            #expect(buffer == Self.bytes)
            #expect(wrapped == Self.bytes)
        }

        @Test
        func `every way to decode the text gives the bytes back`() {
            var wrapped: [Byte] = []

            #expect(IETF.RFC.`4648`.Base16.decode(Self.text) == Self.bytes)
            #expect(Self.text.hex.decoded() == Self.bytes)
            #expect(Self.text.hex.decode(into: &wrapped))
            #expect(Self.text.hex.decoded(as: UInt32.self) == 0x666F_6F62)
            #expect(Self.text.hex.isValid)
            #expect(IETF.RFC.`4648`.Base16.isValid(Self.text))
            #expect(wrapped == Self.bytes)
        }

        @Test
        func `one code stands for its value`() {
            #expect(IETF.RFC.`4648`.Base16.decode(nibble: .C) == 12)
        }

        @Test
        func `two codes stand for one byte`() {
            #expect(IETF.RFC.`4648`.Base16.decode(high: .`6`, low: .F) == 0x6F)
        }

        @Test(arguments: [(UInt16(0x00AF), "00af", "af"), (0, "0000", "0")])
        func `an integer is written at full width or trimmed`(value: UInt16, fixed: String, trimmed: String) {
            var full: [ASCII.Code] = []
            var short: [ASCII.Code] = []
            IETF.RFC.`4648`.Base16.encode(value, into: &full)
            IETF.RFC.`4648`.Base16.encode(value, into: &short, width: .trimmed)

            #expect(String(decoding: full.map(\.underlying), as: UTF8.self) == fixed)
            #expect(String(decoding: short.map(\.underlying), as: UTF8.self) == trimmed)
        }

        @Test
        func `the base16 accessor of a string reads it as hex does`() {
            #expect(Self.text.base16.decoded() == Self.bytes)
        }
    }
}
