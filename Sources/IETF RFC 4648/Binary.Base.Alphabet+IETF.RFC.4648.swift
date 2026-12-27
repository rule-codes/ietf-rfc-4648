public import ASCII
public import Binary

extension Binary.Base.Alphabet {

    init(constant symbols: String, `case`: Binary.Base.Sensitivity = .matched) {
        guard let alphabet = Self(symbols, case: `case`) else {
            preconditionFailure("an alphabet of RFC 4648 has distinct symbols, one for each value")
        }
        self = alphabet
    }
}

extension Binary.Base.Alphabet {

    @inlinable
    package func text(of bytes: some Swift::Collection<Byte>, padding: IETF.RFC.`4648`.Padding) -> String {
        encode(bytes, padding: padding.rule)
    }

    @inlinable
    package func codes(of bytes: some Swift::Collection<Byte>, padding: IETF.RFC.`4648`.Padding) -> [ASCII.Code] {
        var codes: [ASCII.Code] = []
        if let length = length(encoding: Cardinal(UInt(bytes.count)), padding: padding.rule) {
            codes.reserveCapacity(Int(clamping: length))
        }
        append(bytes, to: &codes, padding: padding)
        return codes
    }

    @inlinable
    package func append(
        _ bytes: some Swift::Collection<Byte>,
        to buffer: inout some RangeReplaceableCollection<ASCII.Code>,
        padding: IETF.RFC.`4648`.Padding,
        dropping zeros: Int = 0
    ) {
        var zeros = zeros
        encode(bytes, padding: padding.rule) { octets in
            octets.withUnsafeBufferPointer { octets in
                let rest = unsafe UnsafeBufferPointer(rebasing: octets.dropFirst(max(zeros, 0)))
                zeros &-= min(zeros, octets.count)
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
    ) throws(Binary.Base.Encode.Error) {
        try IETF.RFC.`4648`.octets(of: &output) { output throws(Binary.Base.Encode.Error) in
            try encode(bytes, into: &output, padding: padding.rule)
        }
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
        var free = MemoryLayout<T>.size
        let failure = read(codes, strictness: .strict, padding: padding) { bytes in
            guard bytes.count <= free else {
                free = -1
                return
            }
            for place in bytes.indices { value = (value &<< 8) | T(truncatingIfNeeded: bytes[place].bitPattern) }
            free -= bytes.count
        }
        guard failure == nil, free == 0 else { return nil }
        return value
    }
}
