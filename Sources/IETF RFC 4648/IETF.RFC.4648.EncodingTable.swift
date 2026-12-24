public import ASCII_Code

extension IETF.RFC.`4648` {

    @frozen public struct EncodingTable {

        public let encode: [ASCII.Code]

        public let decode: [UInt8?]

        public init(encode: [ASCII.Code], `case`: Sensitivity = .matched) {
            self.encode = encode
            var decodeTable = [UInt8?](repeating: nil, count: 256)
            for (index, char) in encode.enumerated() {
                let raw = char.underlying
                guard let value = UInt8(exactly: index) else { break }
                decodeTable[Int(raw)] = value

                if `case` == .ignored {
                    if raw >= 0x41, raw <= 0x5A {
                        decodeTable[Int(raw + 32)] = value
                    } else if raw >= 0x61, raw <= 0x7A {
                        decodeTable[Int(raw - 32)] = value
                    }
                }
            }
            decode = decodeTable
        }
    }
}

extension IETF.RFC.`4648`.EncodingTable: Swift.Equatable {}
extension IETF.RFC.`4648`.EncodingTable: Swift.Hashable {}
