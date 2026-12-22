import IETF_RFC_4648
import Testing

@Suite struct `IETF.RFC.4648.Base64.SpanWrapper Tests` {
    @Test(arguments: [
        ("", "", ""),
        ("f", "Zg==", "Zg"),
        ("foo", "Zm9v", "Zm9v"),
        ("foobar", "Zm9vYmFy", "Zm9vYmFy"),
    ])
    func `a span is written with the form's padding unless asked otherwise`(input: String, padded: String, unpadded: String) {
        let bytes = input.utf8.map(Byte.init(bitPattern:))
        let plain = bytes.span.base64.encoded()
        let included = bytes.span.base64.encoded(padding: .included)
        let omitted = bytes.span.base64.encoded(padding: .omitted)

        #expect(plain == padded)
        #expect(included == padded)
        #expect(omitted == unpadded)
    }

    @Test func `the URL-safe form is reached through the span wrapper`() {
        let bytes = [UInt8(0xFB), 0xFF, 0xBF].map(Byte.init(bitPattern:))
        let text = bytes.span.base64.url.encoded()

        #expect(text == "-_-_")
    }
}
