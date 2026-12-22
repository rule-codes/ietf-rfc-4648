import IETF_RFC_4648
import Testing

@Suite struct `Span+IETF.RFC.4648 Tests` {
    @Test func `a span of bytes is offered as hex, Base64 and Base32`() {
        let bytes = "foob".utf8.map(Byte.init(bitPattern:))
        let hex = bytes.span.hex.encoded()
        let base64 = bytes.span.base64.encoded()
        let base32 = bytes.span.base32.encoded()

        #expect(hex == "666f6f62")
        #expect(base64 == "Zm9vYg==")
        #expect(base32 == "MZXW6YQ=")
    }
}
