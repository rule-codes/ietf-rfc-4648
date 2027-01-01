import IETF_RFC_4648
import Testing

@Suite struct `IETF.RFC.4648 Tests` {
    @Test(.tags(.`section 3.2`)) func `the padding character is the equals sign`() {
        #expect(IETF.RFC.`4648`.padding == .equalsSign)
        #expect(IETF.RFC.`4648`.padding.underlying == 0x3D)
    }
}
