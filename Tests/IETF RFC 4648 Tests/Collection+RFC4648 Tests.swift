import ASCII_Code
import IETF_RFC_4648
import Testing

private func octets(_ text: String) -> [Byte] { text.utf8.map(Byte.init(bitPattern:)) }
private func codes(_ text: String) throws -> [ASCII.Code] { try text.utf8.map { try ASCII.Code(Byte(bitPattern: $0)) } }

@Suite struct `Collection+RFC4648 Tests` {
    static let bytes = octets("foob")

    @Test func `an array is read from each encoding`() {
        #expect([Byte](base64Encoded: "Zm9vYg==") == Self.bytes)
        #expect([Byte](base64URLEncoded: "Zm9vYg") == Self.bytes)
        #expect([Byte](base32Encoded: "MZXW6YQ=") == Self.bytes)
        #expect([Byte](base32HexEncoded: "CPNMUOG=") == Self.bytes)
        #expect([Byte](hexEncoded: "666f6f62") == Self.bytes)
    }

    @Test func `text that is not the encoding gives no array`() {
        #expect([Byte](base64Encoded: "Zm9") == nil)
        #expect([Byte](base64URLEncoded: "Zg+A") == nil)
        #expect([Byte](base32Encoded: "189") == nil)
        #expect([Byte](base32HexEncoded: "CPNMW===") == nil)
        #expect([Byte](hexEncoded: "xyz") == nil)
    }

    @Test func `strictness and padding are chosen when reading`() {
        #expect([Byte](base64Encoded: "Zm9v YmFy", strictness: .strict) == nil)
        #expect([Byte](base64Encoded: "Zm9vYg", padding: .omitted) == Self.bytes)
        #expect([Byte](base64Encoded: "Zm9vYg") == nil)
        #expect([Byte](base64URLEncoded: "Zm9v YmFy", strictness: .strict) == nil)
        #expect([Byte](base32Encoded: "MZXW6YTB OI======", strictness: .strict) == nil)
        #expect([Byte](base32HexEncoded: "CPNMUOJ1 E8======", strictness: .strict) == nil)
    }

    @Test func `a collection of bytes is offered to each encoder`() {
        #expect(Self.bytes.base64.encoded() == "Zm9vYg==")
        #expect(Self.bytes.base64URL.encoded() == "Zm9vYg==")
        #expect(Self.bytes.base32.encoded() == "MZXW6YQ=")
        #expect(Self.bytes.hex.encoded() == "666F6F62")
    }

    @Test func `a collection of codes is offered to each decoder`() throws {
        #expect(try codes("Zm9vYg==").base64.decoded() == Self.bytes)
        #expect(try codes("Zm9vYg").base64URL.decoded() == Self.bytes)
        #expect(try codes("MZXW6YQ=").base32.decoded() == Self.bytes)
        #expect(try codes("666f6f62").hex.decoded() == Self.bytes)
    }
}
