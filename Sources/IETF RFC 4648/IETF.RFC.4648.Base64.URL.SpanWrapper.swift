import ASCII_Code

extension IETF.RFC.`4648`.Base64.URL {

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

extension IETF.RFC.`4648`.Base64.URL.SpanWrapper {

    @inlinable
    public func encoded(padding: IETF.RFC.`4648`.Padding = .included) -> String {
        span.withUnsafeBufferPointer { buffer in
            unsafe IETF.RFC.`4648`.Base64.URL.string(buffer, padding: padding)
        }
    }
}
