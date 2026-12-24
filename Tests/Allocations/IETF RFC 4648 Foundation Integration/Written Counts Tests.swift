#if (os(macOS) || os(Linux)) && !DEBUG
    import ASCII_Code
    import Benchmark
    import Foundation
    import IETF_RFC_4648
    import IETF_RFC_4648_Foundation_Integration
    import Testing

    extension Allocations {
        static let data = Data([0x66, 0x6F, 0x6F])

        @Test
        func `Data.base64URLEncodedString(padding:) makes at most 1 allocation`() {
            Self.record("Data.base64URLEncodedString(padding:)", expected: 1) {
                Benchmark.consume(Self.data.base64URLEncodedString())
            }
        }

        @Test
        func `Data.base32EncodedString(padding:) makes at most 1 allocation`() {
            Self.record("Data.base32EncodedString(padding:)", expected: 1) {
                Benchmark.consume(Self.data.base32EncodedString())
            }
        }

        @Test
        func `Data.base32HexEncodedString(padding:) makes at most 1 allocation`() {
            Self.record("Data.base32HexEncodedString(padding:)", expected: 1) {
                Benchmark.consume(Self.data.base32HexEncodedString())
            }
        }

        @Test
        func `Data.hexEncodedString(case:) makes at most 1 allocation`() {
            Self.record("Data.hexEncodedString(`case`:)", expected: 1) {
                Benchmark.consume(Self.data.hexEncodedString())
            }
        }
    }
#endif
