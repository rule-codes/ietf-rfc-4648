#if (os(macOS) || os(Linux)) && !DEBUG
    import ASCII_Code
    import Benchmark
    import Binary
    import IETF_RFC_4648
    import Testing

    extension Allocations {
        static let bytes: [Byte] = [Byte(bitPattern: 0x66), Byte(bitPattern: 0x6F)]

        @Test
        func `IETF.RFC.4648.Base16.encode(_:into:case:width:) appends in place`() {
            var buffer: [ASCII.Code] = []
            buffer.reserveCapacity(256)
            Self.record("IETF.RFC.`4648`.Base16.encode(_:into:`case`:width:)", expected: 0) {
                Benchmark.consume(IETF.RFC.`4648`.Base16.encode(1, into: &buffer))
            }
        }

        @Test
        func `IETF.RFC.4648.Base64.encode(_:into:padding:) appends in place`() {
            var buffer: [ASCII.Code] = []
            buffer.reserveCapacity(256)
            Self.record("IETF.RFC.`4648`.Base64.encode(_: Bytes, into: inout Buffer, padding: IETF.RFC.`4648`.Padding) where Buffer.Element == ASCII.Code, Buffer: RangeReplaceableCollection, Bytes.Element == Byte, Bytes: Collection", expected: 0) {
                Benchmark.consume(IETF.RFC.`4648`.Base64.encode(Self.bytes, into: &buffer))
            }
        }

        @Test
        func `IETF.RFC.4648.Base64.encode(_:into:padding:) appends bytes in place`() {
            var buffer: [Byte] = []
            buffer.reserveCapacity(256)
            Self.record("IETF.RFC.`4648`.Base64.encode(_: Bytes, into: inout Buffer, padding: IETF.RFC.`4648`.Padding) where Buffer.Element == Byte, Buffer: RangeReplaceableCollection, Bytes.Element == Byte, Bytes: Collection", expected: 0) {
                Benchmark.consume(IETF.RFC.`4648`.Base64.encode(Self.bytes, into: &buffer))
            }
        }

        @Test
        func `IETF.RFC.4648.Base64.encode(_:into:padding:) appends scalars in place`() {
            var string = ""
            string.reserveCapacity(256)
            Self.record("IETF.RFC.`4648`.Base64.encode(_: Bytes, into: inout Buffer, padding: IETF.RFC.`4648`.Padding) where Buffer.Element == Unicode.Scalar, Buffer: RangeReplaceableCollection, Bytes.Element == Byte, Bytes: Collection", expected: 0) {
                Benchmark.consume(IETF.RFC.`4648`.Base64.encode(Self.bytes, into: &string.unicodeScalars))
            }
        }

        @Test
        func `IETF.RFC.4648.Base64.Wrapper.encode(into:padding:) appends in place`() {
            var buffer: [ASCII.Code] = []
            buffer.reserveCapacity(256)
            let wrapper = IETF.RFC.`4648`.Base64.Wrapper(Self.bytes)
            Self.record("IETF.RFC.`4648`.Base64.Wrapper.encode(into:padding:)", expected: 0) {
                Benchmark.consume(wrapper.encode(into: &buffer))
            }
        }

        @Test
        func `IETF.RFC.4648.EncodingTable.init(encode:case:) builds its decoding table`() {
            let codes: [ASCII.Code] = [.A, .B]
            Self.record("IETF.RFC.`4648`.EncodingTable.init(encode:`case`:)", expected: 1) {
                Benchmark.consume(IETF.RFC.`4648`.EncodingTable(encode: codes))
            }
        }
    }
#endif
