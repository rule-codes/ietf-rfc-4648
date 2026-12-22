import IETF_RFC_4648
import Testing

@Suite struct `String+RFC4648 Tests` {
    @Test func `text is offered to each decoder`() {
        let bytes = "foob".utf8.map(Byte.init(bitPattern:))

        #expect("Zm9vYg==".base64.decoded() == bytes)
        #expect("Zm9vYg".base64URL.decoded() == bytes)
        #expect("MZXW6YQ=".base32.decoded() == bytes)
        #expect("CPNMUOG=".base32Hex.decoded() == bytes)
        #expect("666f6f62".hex.decoded() == bytes)
        #expect("666f6f62".base16.decoded() == bytes)
    }
}
