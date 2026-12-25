public import ASCII_Code

extension IETF.RFC.`4648` {

    @frozen public struct EncodingTable {

        public let encode: [ASCII.Code]

        @usableFromInline
        let values: [UInt32]

        public init(encode: [ASCII.Code], `case`: Sensitivity = .matched) {
            self.encode = encode
            let bits = encode.count == 64 ? 6 : 5
            var values = [UInt32](repeating: .max, count: 4 * 256)
            for (index, char) in encode.enumerated() {
                let raw = char.underlying
                guard let value = UInt8(exactly: index) else { break }
                let other: UInt8? =
                    switch (`case`, raw) {
                    case (.ignored, 0x41...0x5A): raw + 32
                    case (.ignored, 0x61...0x7A): raw - 32
                    default: nil
                    }
                for place in 0..<4 {
                    let shifted = UInt32(value) << UInt32(bits * place)
                    values[place * 256 + Int(raw)] = shifted
                    if let other { values[place * 256 + Int(other)] = shifted }
                }
            }
            self.values = values
        }
    }
}

extension IETF.RFC.`4648`.EncodingTable {

    public var decode: [UInt8?] { values.prefix(256).map(UInt8.init(exactly:)) }

    @inlinable
    func value(of code: ASCII.Code) -> UInt8? {
        UInt8(exactly: values[Int(code.underlying)])
    }

    @usableFromInline
    var width: Width {
        switch encode.count {
        case 64: .sextet
        case 32: .quintet
        default: preconditionFailure("an alphabet of 32 or 64 characters")
        }
    }
}

extension IETF.RFC.`4648`.EncodingTable: Swift.Equatable {}
extension IETF.RFC.`4648`.EncodingTable: Swift.Hashable {}
