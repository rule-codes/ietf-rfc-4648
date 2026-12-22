import IETF_RFC_4648
import Testing

@Suite struct `IETF.RFC.4648.Base64.URL.SpanWrapper Tests` {
    @Test(arguments: [
        ("", "", ""),
        ("f", "Zg==", "Zg"),
        ("foo", "Zm9v", "Zm9v"),
        ("foobar", "Zm9vYmFy", "Zm9vYmFy"),
    ])
    func `a span is written with the form's padding unless asked otherwise`(input: String, padded: String, unpadded: String) {
        let bytes = input.utf8.map(Byte.init(bitPattern:))
        let plain = bytes.span.base64.url.encoded()
        let included = bytes.span.base64.url.encoded(padding: .included)
        let omitted = bytes.span.base64.url.encoded(padding: .omitted)

        #expect(plain == unpadded)
        #expect(included == padded)
        #expect(omitted == unpadded)
    }
}
