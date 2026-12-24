#if (os(macOS) || os(Linux)) && !DEBUG
    import ASCII_Code
    import Benchmark
    import Binary
    import IETF_RFC_4648
    import Testing

    extension Allocations {
        static let base64Text = "Zm9v"
        static let base32Text = "MZXW6==="
        static let hexText = "666f6f"

        @Test
        func `Array.init(base64Encoded:strictness:padding:) makes at most 1 allocation`() {
            Self.record("Array.init(base64Encoded:strictness:padding:)", expected: 1) {
                Benchmark.consume([Byte](base64Encoded: Self.base64Text))
            }
        }

        @Test
        func `Array.init(base64URLEncoded:strictness:) makes at most 1 allocation`() {
            Self.record("Array.init(base64URLEncoded:strictness:)", expected: 1) {
                Benchmark.consume([Byte](base64URLEncoded: Self.base64Text))
            }
        }

        @Test
        func `Array.init(base32Encoded:strictness:) makes at most 1 allocation`() {
            Self.record("Array.init(base32Encoded:strictness:)", expected: 1) {
                Benchmark.consume([Byte](base32Encoded: Self.base32Text))
            }
        }

        @Test
        func `Array.init(base32HexEncoded:strictness:) makes at most 1 allocation`() {
            Self.record("Array.init(base32HexEncoded:strictness:)", expected: 1) {
                Benchmark.consume([Byte](base32HexEncoded: Self.base32Text))
            }
        }

        @Test
        func `Array.init(hexEncoded:) makes at most 1 allocation`() {
            Self.record("Array.init(hexEncoded:)", expected: 1) {
                Benchmark.consume([Byte](hexEncoded: Self.hexText))
            }
        }

        @Test
        func `FixedWidthInteger.init(base64Encoded:) makes at most 1 allocation`() {
            Self.record("FixedWidthInteger.init(base64Encoded:)", expected: 1) {
                Benchmark.consume(UInt8(base64Encoded: Self.base64Text))
            }
        }

        @Test
        func `FixedWidthInteger.init(base64URLEncoded:) makes at most 1 allocation`() {
            Self.record("FixedWidthInteger.init(base64URLEncoded:)", expected: 1) {
                Benchmark.consume(UInt8(base64URLEncoded: Self.base64Text))
            }
        }

        @Test
        func `FixedWidthInteger.init(base32Encoded:) makes at most 1 allocation`() {
            Self.record("FixedWidthInteger.init(base32Encoded:)", expected: 1) {
                Benchmark.consume(UInt8(base32Encoded: Self.base32Text))
            }
        }

        @Test
        func `FixedWidthInteger.init(base32HexEncoded:) makes at most 1 allocation`() {
            Self.record("FixedWidthInteger.init(base32HexEncoded:)", expected: 1) {
                Benchmark.consume(UInt8(base32HexEncoded: Self.base32Text))
            }
        }

        @Test
        func `FixedWidthInteger.init(hexEncoded:) makes at most 1 allocation`() {
            Self.record("FixedWidthInteger.init(hexEncoded:)", expected: 1) {
                Benchmark.consume(UInt8(hexEncoded: Self.hexText))
            }
        }

        @Test
        func `IETF.RFC.4648.Base64.isValid(_:) makes at most 0 allocation`() {
            Self.record("IETF.RFC.`4648`.Base64.isValid(_:)", expected: 0) {
                Benchmark.consume(IETF.RFC.`4648`.Base64.isValid(Self.base64Text))
            }
        }

        @Test
        func `IETF.RFC.4648.Base64.URL.isValid(_:) makes at most 0 allocation`() {
            Self.record("IETF.RFC.`4648`.Base64.URL.isValid(_:)", expected: 0) {
                Benchmark.consume(IETF.RFC.`4648`.Base64.URL.isValid(Self.base64Text))
            }
        }

        @Test
        func `IETF.RFC.4648.Base32.isValid(_:) makes at most 0 allocation`() {
            Self.record("IETF.RFC.`4648`.Base32.isValid(_:)", expected: 0) {
                Benchmark.consume(IETF.RFC.`4648`.Base32.isValid(Self.base64Text))
            }
        }

        @Test
        func `IETF.RFC.4648.Base32.Hex.isValid(_:) makes at most 0 allocation`() {
            Self.record("IETF.RFC.`4648`.Base32.Hex.isValid(_:)", expected: 0) {
                Benchmark.consume(IETF.RFC.`4648`.Base32.Hex.isValid(Self.base64Text))
            }
        }

        @Test
        func `IETF.RFC.4648.Base16.isValid(_:) makes at most 0 allocation`() {
            Self.record("IETF.RFC.`4648`.Base16.isValid(_:)", expected: 0) {
                Benchmark.consume(IETF.RFC.`4648`.Base16.isValid(Self.base64Text))
            }
        }

        @Test
        func `IETF.RFC.4648.Base16.decode(_: some StringProtocol, prefix: IETF.RFC.4648.Base16.Prefix) makes at most 1 allocation`() {
            Self.record("IETF.RFC.`4648`.Base16.decode(_: some StringProtocol, prefix: IETF.RFC.`4648`.Base16.Prefix)", expected: 1) {
                Benchmark.consume(IETF.RFC.`4648`.Base16.decode(Self.hexText, prefix: .accepted))
            }
        }

        @Test
        func `IETF.RFC.4648.Base32.Hex.decode(_: some StringProtocol, strictness: IETF.RFC.4648.Strictness) makes at most 1 allocation`() {
            Self.record("IETF.RFC.`4648`.Base32.Hex.decode(_: some StringProtocol, strictness: IETF.RFC.`4648`.Strictness)", expected: 1) {
                Benchmark.consume(IETF.RFC.`4648`.Base32.Hex.decode(Self.base32Text, strictness: .lenient))
            }
        }

        @Test
        func `IETF.RFC.4648.Base32.decode(_: some StringProtocol, strictness: IETF.RFC.4648.Strictness) makes at most 1 allocation`() {
            Self.record("IETF.RFC.`4648`.Base32.decode(_: some StringProtocol, strictness: IETF.RFC.`4648`.Strictness)", expected: 1) {
                Benchmark.consume(IETF.RFC.`4648`.Base32.decode(Self.base32Text, strictness: .lenient))
            }
        }

        @Test
        func `IETF.RFC.4648.Base64.URL.decode(_: some StringProtocol, strictness: IETF.RFC.4648.Strictness) makes at most 1 allocation`() {
            Self.record("IETF.RFC.`4648`.Base64.URL.decode(_: some StringProtocol, strictness: IETF.RFC.`4648`.Strictness)", expected: 1) {
                Benchmark.consume(IETF.RFC.`4648`.Base64.URL.decode(Self.base64Text, strictness: .lenient))
            }
        }

        @Test
        func `IETF.RFC.4648.Base64.decode(_: some StringProtocol, strictness: IETF.RFC.4648.Strictness, padding: IETF.RFC.4648.Padding) makes at most 1 allocation`() {
            Self.record("IETF.RFC.`4648`.Base64.decode(_: some StringProtocol, strictness: IETF.RFC.`4648`.Strictness, padding: IETF.RFC.`4648`.Padding)", expected: 1) {
                Benchmark.consume(IETF.RFC.`4648`.Base64.decode(Self.base64Text, strictness: .lenient, padding: .included))
            }
        }

        @Test
        func `IETF.RFC.4648.Base16.SpanWrapper.encoded(case:) makes at most 1 allocation`() {
            Self.record("IETF.RFC.`4648`.Base16.SpanWrapper.encoded(`case`:)", expected: 1) {
                Benchmark.consume(Self.bytes.span.hex.encoded())
            }
        }

        @Test
        func `IETF.RFC.4648.Base16.SpanWrapper.callAsFunction(case:) makes at most 1 allocation`() {
            Self.record("IETF.RFC.`4648`.Base16.SpanWrapper.callAsFunction(`case`:)", expected: 1) {
                Benchmark.consume(Self.bytes.span.hex())
            }
        }

        @Test
        func `IETF.RFC.4648.Base32.Hex.SpanWrapper.encoded(padding:) makes at most 1 allocation`() {
            Self.record("IETF.RFC.`4648`.Base32.Hex.SpanWrapper.encoded(padding:)", expected: 1) {
                Benchmark.consume(Self.bytes.span.base32.hex.encoded())
            }
        }

        @Test
        func `IETF.RFC.4648.Base32.SpanWrapper.encoded(padding:) makes at most 1 allocation`() {
            Self.record("IETF.RFC.`4648`.Base32.SpanWrapper.encoded(padding:)", expected: 1) {
                Benchmark.consume(Self.bytes.span.base32.encoded())
            }
        }

        @Test
        func `IETF.RFC.4648.Base32.SpanWrapper.hex makes at most 1 allocation`() {
            Self.record("IETF.RFC.`4648`.Base32.SpanWrapper.hex", expected: 1) {
                Benchmark.consume(Self.bytes.span.base32.hex.encoded())
            }
        }

        @Test
        func `IETF.RFC.4648.Base64.SpanWrapper.encoded(padding:) makes at most 1 allocation`() {
            Self.record("IETF.RFC.`4648`.Base64.SpanWrapper.encoded(padding:)", expected: 1) {
                Benchmark.consume(Self.bytes.span.base64.encoded())
            }
        }

        @Test
        func `IETF.RFC.4648.Base64.SpanWrapper.url makes at most 1 allocation`() {
            Self.record("IETF.RFC.`4648`.Base64.SpanWrapper.url", expected: 1) {
                Benchmark.consume(Self.bytes.span.base64.url.encoded())
            }
        }

        @Test
        func `IETF.RFC.4648.Base64.URL.SpanWrapper.encoded(padding:) makes at most 1 allocation`() {
            Self.record("IETF.RFC.`4648`.Base64.URL.SpanWrapper.encoded(padding:)", expected: 1) {
                Benchmark.consume(Self.bytes.span.base64.url.encoded())
            }
        }

        @Test
        func `Span.hex makes at most 1 allocation`() {
            Self.record("Span.hex", expected: 1) {
                Benchmark.consume(Self.bytes.span.hex.encoded())
            }
        }

        @Test
        func `Span.base64 makes at most 1 allocation`() {
            Self.record("Span.base64", expected: 1) {
                Benchmark.consume(Self.bytes.span.base64.encoded())
            }
        }

        @Test
        func `Span.base32 makes at most 1 allocation`() {
            Self.record("Span.base32", expected: 1) {
                Benchmark.consume(Self.bytes.span.base32.encoded())
            }
        }

        @Test
        func `IETF.RFC.4648.Base64.Bytes.init(_:) makes at most 1 allocation`() {
            Self.record("IETF.RFC.`4648`.Base64.Bytes.init(_:)", expected: 1) {
                do throws(IETF.RFC.`4648`.Base64.Bytes.Error) {
                    Benchmark.consume(try IETF.RFC.`4648`.Base64.Bytes(Self.base64Text))
                } catch {
                    Issue.record(error)
                }
            }
        }
    }
#endif
