import Binary
import IETF_RFC_4648
import Testing

@Suite struct `IETF.RFC.4648.BigEndian Tests` {
    @Test func `positions read the bytes of an integer from the most significant`() {
        let bytes = IETF.RFC.`4648`.BigEndian(UInt32(0x0102_03FF))

        #expect(bytes.indices.map { bytes[$0] } == [0x01, 0x02, 0x03, 0xFF].map(Byte.init(bitPattern:)))
    }
}
