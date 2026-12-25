public import ASCII_Code
import Binary
public import Cardinal

extension IETF.RFC.`4648`.EncodingTable {

    @usableFromInline
    func length(encoding count: Cardinal, padding: IETF.RFC.`4648`.Padding) -> Cardinal {
        guard let count = Int(exactly: count) else { preconditionFailure("more bytes than memory holds") }
        return Cardinal(UInt(self.count(encoding: count, padding: padding)))
    }

    @usableFromInline
    func capacity(decoding count: Cardinal) -> Cardinal {
        guard let count = Int(exactly: count) else { preconditionFailure("more characters than memory holds") }
        return Cardinal(UInt(capacity(decoding: count)))
    }

    @usableFromInline
    @_lifetime(output: copy output)
    func write(
        _ bytes: Swift::Span<Byte>,
        into output: inout Swift::OutputSpan<ASCII.Code>,
        padding: IETF.RFC.`4648`.Padding
    ) {
        unsafe output.withUnsafeMutableBufferPointer { buffer, count in
            bytes.withUnsafeBufferPointer { bytes in
                count += unsafe write(
                    UnsafeRawBufferPointer(bytes),
                    into: UnsafeMutableRawBufferPointer(rebasing: UnsafeMutableRawBufferPointer(buffer)[count...]),
                    padding: padding
                )
            }
        }
    }

    @usableFromInline
    @_lifetime(output: copy output)
    func read(
        _ codes: Swift::Span<ASCII.Code>,
        into output: inout Swift::OutputSpan<Byte>,
        strictness: IETF.RFC.`4648`.Strictness,
        padding: IETF.RFC.`4648`.Padding.Requirement
    ) throws(IETF.RFC.`4648`.Error) {
        var decoder = IETF.RFC.`4648`.Decoder(width: width, strictness: strictness, padding: padding)
        unsafe output.withUnsafeMutableBufferPointer { buffer, count in
            codes.withUnsafeBufferPointer { codes in
                let free = unsafe UnsafeMutableRawBufferPointer(
                    rebasing: UnsafeMutableRawBufferPointer(buffer)[count...]
                )
                unsafe decoder.read(UnsafeRawBufferPointer(codes), into: free, table: self)
                unsafe decoder.finish(into: free)
                if decoder.failure == nil { count += decoder.filled }
            }
        }
        if let failure = decoder.failure { throw failure }
    }
}
