import ASCII_Code

extension IETF.RFC.`4648`.EncodingTable {

    @usableFromInline
    func count(encoding count: Int, padding: IETF.RFC.`4648`.Padding) -> Int {
        let width = width
        let (groups, rest) = count.quotientAndRemainder(dividingBy: width.bytes)
        return switch padding {
        case .included: (groups + (rest == 0 ? 0 : 1)) * width.characters
        case .omitted: groups * width.characters + (rest * 8 + width.bits - 1) / width.bits
        }
    }

    @usableFromInline
    func capacity(decoding count: Int) -> Int {
        let (words, rest) = count.quotientAndRemainder(dividingBy: 8)
        return words * width.bits + rest * width.bits / 8
    }

    @usableFromInline
    func write(
        _ input: UnsafeRawBufferPointer,
        into output: UnsafeMutableRawBufferPointer,
        padding: IETF.RFC.`4648`.Padding
    ) -> Int {
        let count = count(encoding: input.count, padding: padding)
        precondition(count <= output.count)
        guard count > 0, let source = input.baseAddress, let target = output.baseAddress else { return 0 }
        var written = encode.withUnsafeBufferPointer { codes in
            guard let codes = codes.baseAddress else { return 0 }
            let symbols = unsafe UnsafeRawPointer(codes)
            return switch width {
            case .sextet:
                unsafe IETF.RFC.`4648`.Group<6>.write(source, input.count, into: target, symbols: symbols)

            case .quintet:
                unsafe IETF.RFC.`4648`.Group<5>.write(source, input.count, into: target, symbols: symbols)
            }
        }
        while written < count {
            unsafe output[written] = IETF.RFC.`4648`.padding.underlying
            written += 1
        }
        return count
    }
}
