import IETF_RFC_4648
import Testing

@Suite struct `IETF.RFC.4648.Base16.SpanWrapper Tests` {
    @Test(arguments: [([UInt8](), "", ""), ([0xCA, 0xFE], "cafe", "CAFE"), ([0xDE, 0xAD, 0xBE, 0xEF], "deadbeef", "DEADBEEF")])
    func `a span is written as hex, called or encoded`(values: [UInt8], lower: String, upper: String) {
        let bytes = values.map(Byte.init(bitPattern:))
        let called = bytes.span.hex()
        let calledLower = bytes.span.hex(case: .lower)
        let encoded = bytes.span.hex.encoded()
        let encodedLower = bytes.span.hex.encoded(case: .lower)

        #expect(called == upper)
        #expect(calledLower == lower)
        #expect(encoded == upper)
        #expect(encodedLower == lower)
    }
}
