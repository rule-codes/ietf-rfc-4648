import IETF_RFC_4648
import Testing

@Suite struct `IETF.RFC.4648.Base32.SpanWrapper Tests` {
    @Test(arguments: [
        ("", "", ""),
        ("f", "MY======", "MY"),
        ("foo", "MZXW6===", "MZXW6"),
        ("foobar", "MZXW6YTBOI======", "MZXW6YTBOI"),
    ])
    func `a span is written with the form's padding unless asked otherwise`(input: String, padded: String, unpadded: String) {
        let bytes = input.utf8.map(Byte.init(bitPattern:))
        let plain = bytes.span.base32.encoded()
        let included = bytes.span.base32.encoded(padding: .included)
        let omitted = bytes.span.base32.encoded(padding: .omitted)

        #expect(plain == padded)
        #expect(included == padded)
        #expect(omitted == unpadded)
    }

    @Test func `the extended hex form is reached through the span wrapper`() {
        let bytes = "f".utf8.map(Byte.init(bitPattern:))
        let text = bytes.span.base32.hex.encoded()

        #expect(text == "CO======")
    }
}
