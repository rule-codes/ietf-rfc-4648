import IETF_RFC_4648
import Testing

@Suite struct `IETF.RFC.4648.Strictness Tests` {
    @Test func `lenient refuses nothing extra, strict refuses whitespace and trailing bits`() {
        #expect(IETF.RFC.`4648`.Strictness.lenient == .init(rejectWhitespace: false, rejectNonzeroTrailingBits: false))
        #expect(IETF.RFC.`4648`.Strictness.strict == .init(rejectWhitespace: true, rejectNonzeroTrailingBits: true))
    }
}
