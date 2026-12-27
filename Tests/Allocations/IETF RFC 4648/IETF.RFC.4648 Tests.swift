#if (os(macOS) || os(Linux)) && !DEBUG
    import ASCII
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
            Self.record(
                "IETF.RFC.`4648`.Base64.encode(_: Bytes, into: inout Buffer, padding: IETF.RFC.`4648`.Padding) where Buffer.Element == ASCII.Code, Buffer: RangeReplaceableCollection, Bytes.Element == Byte, Bytes: Collection",
                expected: 0
            ) {
                Benchmark.consume(IETF.RFC.`4648`.Base64.encode(Self.bytes, into: &buffer))
            }
        }

        @Test
        func `IETF.RFC.4648.Base64.encode(_:into:padding:) appends bytes in place`() {
            var buffer: [Byte] = []
            buffer.reserveCapacity(256)
            Self.record(
                "IETF.RFC.`4648`.Base64.encode(_: Bytes, into: inout Buffer, padding: IETF.RFC.`4648`.Padding) where Buffer.Element == Byte, Buffer: RangeReplaceableCollection, Bytes.Element == Byte, Bytes: Collection",
                expected: 0
            ) {
                Benchmark.consume(IETF.RFC.`4648`.Base64.encode(Self.bytes, into: &buffer))
            }
        }

        @Test
        func `IETF.RFC.4648.Base64.encode(_:into:padding:) appends to a string in place`() {
            var string = ""
            string.reserveCapacity(256)
            Self.record("IETF.RFC.`4648`.Base64.encode(_: Bytes, into: inout String, padding: IETF.RFC.`4648`.Padding)", expected: 0) {
                Benchmark.consume(IETF.RFC.`4648`.Base64.encode(Self.bytes, into: &string))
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
        func `IETF.RFC.4648.Base64.encode(_:into:padding:) writes a span in place`() {
            Self.record("IETF.RFC.`4648`.Base64.encode(_: Swift::Span<Byte>, into: inout Swift::OutputSpan<ASCII.Code>, padding: IETF.RFC.`4648`.Padding)", expected: 1) {
                do throws(Binary.Base.Encode.Error) {
                    Benchmark.consume(
                        try [ASCII.Code](capacity: 8) { output throws(Binary.Base.Encode.Error) in
                            try IETF.RFC.`4648`.Base64.encode(Self.bytes.span, into: &output)
                        }
                    )
                } catch {
                    Issue.record(error)
                }
            }
        }

        @Test
        func `IETF.RFC.4648.Base64.decode(_:into:strictness:padding:) reads a span in place`() {
            let codes = "Zm8=".utf8.map { ASCII.Code($0) }
            Self.record(
                "IETF.RFC.`4648`.Base64.decode(_: Swift::Span<ASCII.Code>, into: inout Swift::OutputSpan<Byte>, strictness: IETF.RFC.`4648`.Strictness, padding: IETF.RFC.`4648`.Padding.Requirement)",
                expected: 1
            ) {
                do throws(IETF.RFC.`4648`.Error) {
                    Benchmark.consume(
                        try [Byte](capacity: 8) { output throws(IETF.RFC.`4648`.Error) in
                            try IETF.RFC.`4648`.Base64.decode(codes.span, into: &output)
                        }
                    )
                } catch {
                    Issue.record(error)
                }
            }
        }

        @Test
        func `IETF.RFC.4648.Base64.URL.encode(_:into:padding:) writes a span in place`() {
            Self.record("IETF.RFC.`4648`.Base64.URL.encode(_: Swift::Span<Byte>, into: inout Swift::OutputSpan<ASCII.Code>, padding: IETF.RFC.`4648`.Padding)", expected: 1) {
                do throws(Binary.Base.Encode.Error) {
                    Benchmark.consume(
                        try [ASCII.Code](capacity: 8) { output throws(Binary.Base.Encode.Error) in
                            try IETF.RFC.`4648`.Base64.URL.encode(Self.bytes.span, into: &output)
                        }
                    )
                } catch {
                    Issue.record(error)
                }
            }
        }

        @Test
        func `IETF.RFC.4648.Base64.URL.decode(_:into:strictness:padding:) reads a span in place`() {
            let codes = "Zm8=".utf8.map { ASCII.Code($0) }
            Self.record(
                "IETF.RFC.`4648`.Base64.URL.decode(_: Swift::Span<ASCII.Code>, into: inout Swift::OutputSpan<Byte>, strictness: IETF.RFC.`4648`.Strictness, padding: IETF.RFC.`4648`.Padding.Requirement)",
                expected: 1
            ) {
                do throws(IETF.RFC.`4648`.Error) {
                    Benchmark.consume(
                        try [Byte](capacity: 8) { output throws(IETF.RFC.`4648`.Error) in
                            try IETF.RFC.`4648`.Base64.URL.decode(codes.span, into: &output)
                        }
                    )
                } catch {
                    Issue.record(error)
                }
            }
        }

        @Test
        func `IETF.RFC.4648.Base32.encode(_:into:padding:) writes a span in place`() {
            Self.record("IETF.RFC.`4648`.Base32.encode(_: Swift::Span<Byte>, into: inout Swift::OutputSpan<ASCII.Code>, padding: IETF.RFC.`4648`.Padding)", expected: 1) {
                do throws(Binary.Base.Encode.Error) {
                    Benchmark.consume(
                        try [ASCII.Code](capacity: 8) { output throws(Binary.Base.Encode.Error) in
                            try IETF.RFC.`4648`.Base32.encode(Self.bytes.span, into: &output)
                        }
                    )
                } catch {
                    Issue.record(error)
                }
            }
        }

        @Test
        func `IETF.RFC.4648.Base32.decode(_:into:strictness:padding:) reads a span in place`() {
            let codes = "MZXQ====".utf8.map { ASCII.Code($0) }
            Self.record(
                "IETF.RFC.`4648`.Base32.decode(_: Swift::Span<ASCII.Code>, into: inout Swift::OutputSpan<Byte>, strictness: IETF.RFC.`4648`.Strictness, padding: IETF.RFC.`4648`.Padding.Requirement)",
                expected: 1
            ) {
                do throws(IETF.RFC.`4648`.Error) {
                    Benchmark.consume(
                        try [Byte](capacity: 8) { output throws(IETF.RFC.`4648`.Error) in
                            try IETF.RFC.`4648`.Base32.decode(codes.span, into: &output)
                        }
                    )
                } catch {
                    Issue.record(error)
                }
            }
        }

        @Test
        func `IETF.RFC.4648.Base32.Hex.encode(_:into:padding:) writes a span in place`() {
            Self.record("IETF.RFC.`4648`.Base32.Hex.encode(_: Swift::Span<Byte>, into: inout Swift::OutputSpan<ASCII.Code>, padding: IETF.RFC.`4648`.Padding)", expected: 1) {
                do throws(Binary.Base.Encode.Error) {
                    Benchmark.consume(
                        try [ASCII.Code](capacity: 8) { output throws(Binary.Base.Encode.Error) in
                            try IETF.RFC.`4648`.Base32.Hex.encode(Self.bytes.span, into: &output)
                        }
                    )
                } catch {
                    Issue.record(error)
                }
            }
        }

        @Test
        func `IETF.RFC.4648.Base32.Hex.decode(_:into:strictness:padding:) reads a span in place`() {
            let codes = "CPNG====".utf8.map { ASCII.Code($0) }
            Self.record(
                "IETF.RFC.`4648`.Base32.Hex.decode(_: Swift::Span<ASCII.Code>, into: inout Swift::OutputSpan<Byte>, strictness: IETF.RFC.`4648`.Strictness, padding: IETF.RFC.`4648`.Padding.Requirement)",
                expected: 1
            ) {
                do throws(IETF.RFC.`4648`.Error) {
                    Benchmark.consume(
                        try [Byte](capacity: 8) { output throws(IETF.RFC.`4648`.Error) in
                            try IETF.RFC.`4648`.Base32.Hex.decode(codes.span, into: &output)
                        }
                    )
                } catch {
                    Issue.record(error)
                }
            }
        }

        @Test
        func `IETF.RFC.4648.Base64.URL.encode(_:into:padding:) appends in place`() {
            var buffer: [ASCII.Code] = []
            buffer.reserveCapacity(256)
            Self.record("IETF.RFC.`4648`.Base64.URL.encode(_: Bytes, into: inout Buffer, padding: IETF.RFC.`4648`.Padding)", expected: 0) {
                Benchmark.consume(IETF.RFC.`4648`.Base64.URL.encode(Self.bytes, into: &buffer))
            }
        }

        @Test
        func `IETF.RFC.4648.Base64.URL.Wrapper.encode(into:padding:) appends in place`() {
            var buffer: [ASCII.Code] = []
            buffer.reserveCapacity(256)
            let wrapper = IETF.RFC.`4648`.Base64.URL.Wrapper(Self.bytes)
            Self.record("IETF.RFC.`4648`.Base64.URL.Wrapper.encode(into:padding:)", expected: 0) {
                Benchmark.consume(wrapper.encode(into: &buffer))
            }
        }
    }
#endif
