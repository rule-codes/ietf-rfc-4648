public import ASCII_Code
public import Binary

extension Binary.Base.Alphabet {

    @inlinable
    package func text(of bytes: some Swift::Collection<Byte>, padding: IETF.RFC.`4648`.Padding) -> String {
        encode(bytes, pad: padding.pad)
    }

    @inlinable
    package func codes(of bytes: some Swift::Collection<Byte>, padding: IETF.RFC.`4648`.Padding) -> [ASCII.Code] {
        let count = Int(clamping: length(encoding: Cardinal(UInt(bytes.count)), pad: padding.pad))
        return unsafe [ASCII.Code](unsafeUninitializedCapacity: count) { buffer, count in
            count = unsafe buffer.withMemoryRebound(to: Byte.self) { buffer in
                var octets = unsafe Swift::OutputSpan(buffer: buffer, initializedCount: 0)
                encode(bytes, into: &octets, pad: padding.pad)
                return unsafe octets.finalize(for: buffer)
            }
        }
    }

    @inlinable
    package func append(
        _ bytes: some Swift::Collection<Byte>,
        to buffer: inout some RangeReplaceableCollection<ASCII.Code>,
        padding: IETF.RFC.`4648`.Padding,
        dropping zeros: Int = 0
    ) {
        var zeros = zeros
        encode(bytes, pad: padding.pad) { octets in
            octets.withUnsafeBufferPointer { octets in
                let dropped = min(zeros, octets.count)
                zeros -= dropped
                let rest = unsafe UnsafeBufferPointer(rebasing: octets[dropped...])
                unsafe rest.withMemoryRebound(to: ASCII.Code.self) { unsafe buffer.append(contentsOf: $0) }
            }
        }
    }

    @inlinable
    @_lifetime(output: copy output)
    package func write(
        _ bytes: Swift::Span<Byte>,
        into output: inout Swift::OutputSpan<ASCII.Code>,
        padding: IETF.RFC.`4648`.Padding
    ) {
        IETF.RFC.`4648`.octets(of: &output) { encode(bytes, into: &$0, pad: padding.pad) }
    }
}

extension Binary.Base.Alphabet {

    @inlinable
    package func bytes(
        of codes: some Swift::Collection<ASCII.Code>,
        strictness: IETF.RFC.`4648`.Strictness,
        padding: Binary.Base.Padding
    ) throws(IETF.RFC.`4648`.Error) -> [Byte] {
        try decode(
            IETF.RFC.`4648`.Octets(codes),
            padding: padding,
            trailing: strictness.trailing,
            skipping: { strictness.skips($0) }
        )
    }

    @inlinable
    package func bytes(
        of text: some StringProtocol,
        strictness: IETF.RFC.`4648`.Strictness,
        padding: Binary.Base.Padding
    ) throws(IETF.RFC.`4648`.Error) -> [Byte] {
        try decode(text, padding: padding, trailing: strictness.trailing, skipping: { strictness.skips($0) })
    }

    @inlinable
    package func read(
        _ codes: some Swift::Collection<ASCII.Code>,
        strictness: IETF.RFC.`4648`.Strictness,
        padding: Binary.Base.Padding,
        each body: (Swift::Span<Byte>) -> Void
    ) -> IETF.RFC.`4648`.Error? {
        do throws(IETF.RFC.`4648`.Error) {
            try decode(
                IETF.RFC.`4648`.Octets(codes),
                padding: padding,
                trailing: strictness.trailing,
                skipping: { strictness.skips($0) },
                each: body
            )
            return nil
        } catch {
            return error
        }
    }

    @inlinable
    package func read(
        _ text: some StringProtocol,
        strictness: IETF.RFC.`4648`.Strictness,
        padding: Binary.Base.Padding,
        each body: (Swift::Span<Byte>) -> Void
    ) -> IETF.RFC.`4648`.Error? {
        do throws(IETF.RFC.`4648`.Error) {
            try decode(text, padding: padding, trailing: strictness.trailing, skipping: { strictness.skips($0) }, each: body)
            return nil
        } catch {
            return error
        }
    }

    @inlinable
    @_lifetime(output: copy output)
    package func read(
        _ codes: Swift::Span<ASCII.Code>,
        into output: inout Swift::OutputSpan<Byte>,
        strictness: IETF.RFC.`4648`.Strictness,
        padding: Binary.Base.Padding
    ) throws(IETF.RFC.`4648`.Error) {
        try codes.withUnsafeBufferPointer { codes throws(IETF.RFC.`4648`.Error) in
            try unsafe codes.withMemoryRebound(to: Byte.self) { octets throws(IETF.RFC.`4648`.Error) in
                try unsafe decode(
                    octets.span,
                    into: &output,
                    padding: padding,
                    trailing: strictness.trailing,
                    skipping: { strictness.skips($0) }
                )
            }
        }
    }

    @inlinable
    package func integer<T: FixedWidthInteger>(
        of codes: some Swift::Collection<ASCII.Code>,
        padding: Binary.Base.Padding
    ) -> T? {
        var value: T = 0
        var count = 0
        let failure = read(codes, strictness: .strict, padding: padding) { bytes in
            for place in bytes.indices { value = (value &<< 8) | T(truncatingIfNeeded: bytes[place].bitPattern) }
            count += bytes.count
        }
        guard failure == nil, count == MemoryLayout<T>.size else { return nil }
        return value
    }
}
