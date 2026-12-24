import ASCII_Code

extension IETF.RFC.`4648`.Base32 {

    @frozen public struct SpanWrapper: ~Copyable, ~Escapable {
        @usableFromInline
        let span: Swift::Span<Byte>

        @inlinable
        @_lifetime(copy span)
        package init(_ span: Swift::Span<Byte>) {
            self.span = span
        }
    }
}

extension IETF.RFC.`4648`.Base32.SpanWrapper {

    @inlinable
    public func encoded(padding: IETF.RFC.`4648`.Padding = .included) -> String {
        span.withUnsafeBufferPointer { buffer in
            unsafe IETF.RFC.`4648`.Base32.string(buffer, padding: padding)
        }
    }

    @inlinable
    public var hex: IETF.RFC.`4648`.Base32.Hex.SpanWrapper {
        @_lifetime(copy self)
        get {
            IETF.RFC.`4648`.Base32.Hex.SpanWrapper(span)
        }
    }
}
