import IETF_RFC_4648
import Testing

@Suite struct `IETF.RFC.4648.Base32.Hex.SpanWrapper Tests` {
    @Test(arguments: [
        ("", "", ""),
        ("f", "CO======", "CO"),
        ("foo", "CPNMU===", "CPNMU"),
        ("foobar", "CPNMUOJ1E8======", "CPNMUOJ1E8"),
    ])
    func `a span is written with the form's padding unless asked otherwise`(input: String, padded: String, unpadded: String) {
        let bytes = input.utf8.map(Byte.init(bitPattern:))
        let plain = bytes.span.base32.hex.encoded()
        let included = bytes.span.base32.hex.encoded(padding: .included)
        let omitted = bytes.span.base32.hex.encoded(padding: .omitted)

        #expect(plain == padded)
        #expect(included == padded)
        #expect(omitted == unpadded)
    }
}
