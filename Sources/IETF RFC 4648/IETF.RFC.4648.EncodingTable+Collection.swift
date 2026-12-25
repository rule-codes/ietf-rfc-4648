public import ASCII_Code
import Binary

extension IETF.RFC.`4648`.EncodingTable {

    @inlinable
    package func text(of bytes: some Swift::Collection<Byte>, padding: IETF.RFC.`4648`.Padding) -> String {
        String(unsafeUninitializedCapacity: count(encoding: bytes.count, padding: padding)) { buffer in
            unsafe write(bytes, into: UnsafeMutableRawBufferPointer(buffer), padding: padding)
        }
    }

    @inlinable
    package func codes(
        of bytes: some Swift::Collection<Byte>,
        padding: IETF.RFC.`4648`.Padding
    ) -> [ASCII.Code] {
        unsafe [ASCII.Code](unsafeUninitializedCapacity: count(encoding: bytes.count, padding: padding)) { buffer, count in
            count = unsafe write(bytes, into: UnsafeMutableRawBufferPointer(buffer), padding: padding)
        }
    }

    @inlinable
    package func write(
        _ bytes: some Swift::Collection<Byte>,
        by size: Int = 240,
        padding: IETF.RFC.`4648`.Padding,
        each body: (UnsafeRawBufferPointer) -> Void
    ) {
        withUnsafeTemporaryAllocation(byteCount: 384, alignment: 1) { output in
            unsafe Self.pieces(of: bytes) { piece in
                var start = 0
                while start < piece.count {
                    let end = min(start + size, piece.count)
                    let part = unsafe UnsafeRawBufferPointer(rebasing: piece[start..<end])
                    let count = unsafe write(part, into: output, padding: padding)
                    unsafe body(UnsafeRawBufferPointer(rebasing: output[..<count]))
                    start = end
                }
            }
        }
    }

    @inlinable
    func write(
        _ bytes: some Swift::Collection<Byte>,
        into output: UnsafeMutableRawBufferPointer,
        padding: IETF.RFC.`4648`.Padding
    ) -> Int {
        var count = 0
        unsafe Self.pieces(of: bytes) { piece in
            count += unsafe write(
                piece,
                into: UnsafeMutableRawBufferPointer(rebasing: output[count...]),
                padding: padding
            )
        }
        return count
    }
}

extension IETF.RFC.`4648`.EncodingTable {

    @inlinable
    package func bytes(
        of codes: some Swift::Collection,
        strictness: IETF.RFC.`4648`.Strictness,
        padding: IETF.RFC.`4648`.Padding.Requirement
    ) throws(IETF.RFC.`4648`.Error) -> [Byte] {
        var decoder = IETF.RFC.`4648`.Decoder(width: width, strictness: strictness, padding: padding)
        let bytes = unsafe [Byte](unsafeUninitializedCapacity: capacity(decoding: codes.count)) { buffer, count in
            let output = UnsafeMutableRawBufferPointer(buffer)
            unsafe Self.pieces(of: codes) { piece in
                unsafe decoder.read(piece, into: output, table: self)
            }
            unsafe decoder.finish(into: output)
            count = decoder.filled
        }
        if let failure = decoder.failure { throw failure }
        return bytes
    }

    @inlinable
    package func read(
        _ codes: some Swift::Collection,
        strictness: IETF.RFC.`4648`.Strictness,
        padding: IETF.RFC.`4648`.Padding.Requirement,
        each body: (UnsafeRawBufferPointer) -> Void
    ) -> IETF.RFC.`4648`.Error? {
        var decoder = IETF.RFC.`4648`.Decoder(width: width, strictness: strictness, padding: padding)
        withUnsafeTemporaryAllocation(byteCount: 256, alignment: 1) { output in
            unsafe Self.pieces(of: codes) { piece in
                var start = 0
                while start < piece.count, decoder.failure == nil {
                    let end = min(start + 240, piece.count)
                    unsafe decoder.read(UnsafeRawBufferPointer(rebasing: piece[start..<end]), into: output, table: self)
                    unsafe body(UnsafeRawBufferPointer(rebasing: output[..<decoder.filled]))
                    decoder.filled = 0
                    start = end
                }
            }
            unsafe decoder.finish(into: output)
            unsafe body(UnsafeRawBufferPointer(rebasing: output[..<decoder.filled]))
        }
        return decoder.failure
    }

    @inlinable
    package func integer<T: FixedWidthInteger>(
        of codes: some Swift::Collection<ASCII.Code>,
        strictness: IETF.RFC.`4648`.Strictness,
        padding: IETF.RFC.`4648`.Padding.Requirement
    ) -> T? {
        IETF.RFC.`4648`.integer(T.self) { emit in
            unsafe read(codes, strictness: strictness, padding: padding) { bytes in
                for unsafe byte in unsafe bytes { emit(Byte(bitPattern: byte)) }
            } == nil
        }
    }

    @inlinable
    static func pieces<Elements: Swift::Collection>(
        of elements: Elements,
        _ body: (UnsafeRawBufferPointer) -> Void
    ) {
        let whole: Void? = elements.withContiguousStorageIfAvailable { unsafe body(UnsafeRawBufferPointer($0)) }
        guard whole == nil else { return }
        withUnsafeTemporaryAllocation(of: Elements.Element.self, capacity: 240) { buffer in
            var count = 0
            for element in elements {
                unsafe buffer.initializeElement(at: count, to: element)
                count += 1
                if count == buffer.count {
                    unsafe body(UnsafeRawBufferPointer(buffer))
                    count = 0
                }
            }
            unsafe body(UnsafeRawBufferPointer(rebasing: UnsafeRawBufferPointer(buffer)[..<count]))
        }
    }
}
