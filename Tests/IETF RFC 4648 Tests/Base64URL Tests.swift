import ASCII
import IETF_RFC_4648
import Testing

enum `IETF.RFC.4648.Base64.URL Tests` {}

extension `IETF.RFC.4648.Base64.URL Tests` {
    @Suite
    struct Test {

        @Test(
            arguments: [
                ([], ""),
                ("hello".utf8.map(Byte.init(bitPattern:)), nil),
            ]
        )
        func `Base64URL basic patterns`(input: [Byte], expectedEncoded: String?) {
            let encoded = String.base64.url(input)

            if let expected = expectedEncoded {
                #expect(encoded == expected)
            }

            let decoded = [Byte](base64URLEncoded: encoded)
            #expect(decoded == input)
        }

        @Test
        func `Base64URL uses URL-safe characters`() {

            let input: [Byte] = ([0xFB, 0xFF, 0xFF] as [UInt8]).map(Byte.init(bitPattern:))
            let encoded = String.base64.url(input)

            #expect(encoded.contains("-") || encoded.contains("_"))
            #expect(!encoded.contains("+"))
            #expect(!encoded.contains("/"))

            let decoded = [Byte](base64URLEncoded: encoded)
            #expect(decoded == input)
        }

        @Test
        func `Base64URL with special chars`() {

            let input: [Byte] = ([0xFF, 0xFF] as [UInt8]).map(Byte.init(bitPattern:))
            let encoded = String.base64.url(input)

            #expect(encoded.contains("_"))
            #expect(!encoded.contains("/"))
        }

        @Test(
            arguments: [
                ("f".utf8.map(Byte.init(bitPattern:)), IETF.RFC.`4648`.Padding.omitted, "Zg", false),
                ("f".utf8.map(Byte.init(bitPattern:)), .included, "Zg==", true),
                ("fo".utf8.map(Byte.init(bitPattern:)), .omitted, "Zm8", false),
                ("fo".utf8.map(Byte.init(bitPattern:)), .included, "Zm8=", true),
                ("foo".utf8.map(Byte.init(bitPattern:)), .omitted, "Zm9v", false),
            ]
        )
        func `Base64URL padding variations`(
            input: [Byte],
            padding: IETF.RFC.`4648`.Padding,
            expectedEncoded: String,
            shouldHavePadding: Bool
        ) {
            let encoded = String.base64.url(input, padding: padding)
            #expect(encoded == expectedEncoded)
            #expect(encoded.contains("=") == shouldHavePadding)

            let decoded = [Byte](base64URLEncoded: encoded)
            #expect(decoded == input)
        }

        @Test
        func `Base64URL decoding with whitespace`() {
            let input = "Zm9v\nYmFy"
            let decoded = [Byte](base64URLEncoded: input)
            #expect(decoded == "foobar".utf8.map(Byte.init(bitPattern:)))
        }

        @Test(
            arguments: [
                "Zg+A",
                "Zg/A",
                "Zm9v!!!!",
                "Z",
            ]
        )
        func `Base64URL decoding rejects invalid input`(input: String) {
            let decoded = [Byte](base64URLEncoded: input)
            #expect(decoded == nil, "\(input) should be rejected")
        }

        @Test
        func `Base64URL JWT header example`() {

            let headerJSON = "{\"alg\":\"HS256\",\"typ\":\"JWT\"}".utf8.map(Byte.init(bitPattern:))
            let encoded = String.base64.url(headerJSON, padding: .omitted)

            #expect(!encoded.contains("+"))
            #expect(!encoded.contains("/"))
            #expect(!encoded.contains("="))

            let decoded = [Byte](base64URLEncoded: encoded)
            #expect(decoded == headerJSON)
        }

        @Test
        func `Base64URL binary data`() {
            let input: [Byte] = ([0x00, 0xFF, 0x80, 0x7F, 0x3E, 0x3F] as [UInt8]).map(Byte.init(bitPattern:))
            let encoded = String.base64.url(input)
            let decoded = [Byte](base64URLEncoded: encoded)
            #expect(decoded == input)
        }

        @Test
        func `Base64URL all special characters`() {

            let input: [Byte] = ([0xFF, 0xEF, 0xFF, 0xEF] as [UInt8]).map(Byte.init(bitPattern:))
            let encoded = String.base64.url(input)

            if encoded.contains("_") {
                #expect(!encoded.contains("/"))
            }
            if encoded.contains("-") {
                #expect(!encoded.contains("+"))
            }

            let decoded = [Byte](base64URLEncoded: encoded)
            #expect(decoded == input)
        }

        @Test
        func `Base64URL round-trip long string`() {
            let longString = String(repeating: "Hello, World! ", count: 100)
            let input = longString.utf8.map(Byte.init(bitPattern:))
            let encoded = String.base64.url(input, padding: .omitted)
            let decoded = [Byte](base64URLEncoded: encoded)
            #expect(decoded == input)
        }

        @Test
        func `Base64URL produces different output than Base64 for special chars`() {
            let input: [Byte] = ([0xFF, 0xFF] as [UInt8]).map(Byte.init(bitPattern:))

            let base64 = String.base64(input, padding: .included)
            let base64url = String.base64.url(input, padding: .omitted)

            #expect(base64 != base64url)

            #expect([Byte](base64Encoded: base64) == input)
            #expect([Byte](base64URLEncoded: base64url) == input)
        }
    }
}

extension `IETF.RFC.4648.Base64.URL Tests`.Test {
    @Suite
    struct `Edge Case` {
        @Test
        func `decode(as:) matches octet semantics of the FixedWidthInteger init family`() throws {
            let value = UInt32(123_456)
            let encoded = String.base64.url(value)
            let codes = try encoded.utf8.map { try ASCII.Code(Byte(bitPattern: $0)) }

            #expect(IETF.RFC.`4648`.Base64.URL.decode(codes, as: UInt32.self) == value)
            #expect(
                IETF.RFC.`4648`.Base64.URL.decode(codes, as: UInt32.self)
                    == UInt32(base64URLEncoded: encoded)
            )
        }

        @Test
        func `decode(as:) rejects a byte count that does not match the target width`() throws {
            let encoded = String.base64.url(UInt32(123_456))
            let codes = try encoded.utf8.map { try ASCII.Code(Byte(bitPattern: $0)) }
            #expect(IETF.RFC.`4648`.Base64.URL.decode(codes, as: UInt8.self) == nil)
            #expect(IETF.RFC.`4648`.Base64.URL.decode(codes, as: UInt64.self) == nil)
        }

        @Test
        func `decode(as:) on empty input returns nil like the FixedWidthInteger init family`() {
            let value: UInt32? = IETF.RFC.`4648`.Base64.URL.decode([ASCII.Code]())
            #expect(value == nil)
            #expect(value == UInt32(base64URLEncoded: ""))
        }
    }
}

extension `IETF.RFC.4648.Base64.URL Tests`.Test {
    @Suite
    struct `String Round Trip` {
        @Test(
            arguments: [
                ("", "", ""),
                ("f", "Zg", "Zg=="),
                ("fo", "Zm8", "Zm8="),
                ("foo", "Zm9v", "Zm9v"),
                ("foob", "Zm9vYg", "Zm9vYg=="),
                ("fooba", "Zm9vYmE", "Zm9vYmE="),
                ("foobar", "Zm9vYmFy", "Zm9vYmFy"),
            ]
        )
        func `RFC 4648 Section 10 test vectors, with and without padding`(
            input: String,
            unpadded: String,
            padded: String
        ) {
            let bytes = input.utf8.map(Byte.init(bitPattern:))

            #expect(String.base64URL(bytes) == unpadded)
            #expect(String.base64URL(bytes, padding: .included) == padded)
            #expect(bytes.base64URL() == unpadded)
            #expect(bytes.base64URL(padding: .included) == padded)

            #expect([Byte](base64URLEncoded: unpadded) == bytes)
            #expect([Byte](base64URLEncoded: padded) == bytes)
            #expect(unpadded.base64URL.decoded() == bytes)
            #expect(padded.base64URL.decoded() == bytes)
            #expect([Byte](base64URLEncoded: unpadded, strictness: .strict) == bytes)
            #expect([Byte](base64URLEncoded: padded, strictness: .strict) == bytes)
        }

        @Test
        func `Section 5 alphabet uses hyphen and underscore`() {
            let bytes: [Byte] = ([0xFB, 0xEF, 0xFF] as [UInt8]).map(Byte.init(bitPattern:))
            #expect(String.base64URL(bytes) == "--__")
            #expect([Byte](base64URLEncoded: "--__") == bytes)
        }

        @Test(
            arguments: [
                "Zg=",
                "Zg===",
                "Zm8==",
                "Zm9v=",
                "Zm9vYg=",
                "=",
                "Z",
                "Zm9vY",
                "++__",
                "//__",
                "Zm9v!",
                "Zm9vé",
            ]
        )
        func `invalid input is refused`(input: String) {
            #expect([Byte](base64URLEncoded: input) == nil, "'\(input)' should be refused")
            #expect(input.base64URL.decoded() == nil, "'\(input)' should be refused")
        }
    }
}

extension `IETF.RFC.4648.Base64.URL Tests` {
    @Suite
    struct `Entry Points` {
        static let bytes: [Byte] = "foob".utf8.map(Byte.init(bitPattern:))
        static let text = "Zm9vYg=="
        static let codes: [ASCII.Code] = IETF.RFC.`4648`.Base64.URL.encode(bytes, padding: .included)

        @Test
        func `every way to encode gives the same text`() {
            var buffer: [ASCII.Code] = []
            IETF.RFC.`4648`.Base64.URL.encode(Self.bytes, into: &buffer, padding: .included)
            var wrapped: [ASCII.Code] = []
            Self.bytes.base64URL.encode(into: &wrapped, padding: .included)

            #expect(String(decoding: Self.codes.map(\.underlying), as: UTF8.self) == Self.text)
            #expect(buffer == Self.codes)
            #expect(wrapped == Self.codes)
            #expect(Self.bytes.base64URL(padding: .included) == Self.text)
            #expect(Self.bytes.base64URL.encoded(padding: .included) == Self.text)
        }

        @Test
        func `every way to decode the codes gives the bytes back`() {
            var buffer: [Byte] = []
            var wrapped: [Byte] = []

            #expect(IETF.RFC.`4648`.Base64.URL.decode(Self.codes) == Self.bytes)
            #expect(IETF.RFC.`4648`.Base64.URL.decode(Self.codes, into: &buffer))
            #expect(IETF.RFC.`4648`.Base64.URL.decode(Self.codes, as: UInt32.self) == 0x666F_6F62)
            #expect(Self.codes.base64URL.decoded() == Self.bytes)
            #expect(Self.codes.base64URL.decode(into: &wrapped))
            #expect(Self.codes.base64URL.decoded(as: UInt32.self) == 0x666F_6F62)
            #expect(buffer == Self.bytes)
            #expect(wrapped == Self.bytes)
        }

        @Test
        func `every way to decode the text gives the bytes back`() {
            var wrapped: [Byte] = []

            #expect(IETF.RFC.`4648`.Base64.URL.decode(Self.text) == Self.bytes)
            #expect(Self.text.base64URL.decoded() == Self.bytes)
            #expect(Self.text.base64URL.decode(into: &wrapped))
            #expect(Self.text.base64URL.decoded(as: UInt32.self) == 0x666F_6F62)
            #expect(Self.text.base64URL.isValid)
            #expect(IETF.RFC.`4648`.Base64.URL.isValid(Self.text))
            #expect(wrapped == Self.bytes)
        }

        @Test
        func `one code stands for its value`() {
            #expect(IETF.RFC.`4648`.Base64.URL.decode(sextet: .Z) == 25)
        }
    }
}
