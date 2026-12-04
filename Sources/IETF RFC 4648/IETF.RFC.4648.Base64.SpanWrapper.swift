import ASCII

extension IETF.RFC.`4648`.Base64 {

    public struct SpanWrapper: ~Copyable, ~Escapable {
        @usableFromInline
        let span: Swift::Span<Byte>

        @inlinable
        @_lifetime(copy span)
        package init(_ span: Swift::Span<Byte>) {
            self.span = span
        }
    }
}

extension IETF.RFC.`4648`.Base64.SpanWrapper {

    @inlinable
    public func encoded(padding: IETF.RFC.`4648`.Padding = .included) -> String {
        span.withUnsafeBufferPointer { buffer in
            unsafe String(
                decoding: (IETF.RFC.`4648`.Base64.encode(buffer, padding: padding) as [ASCII.Code])
                    .map({ $0.underlying }),
                as: UTF8.self
            )
        }
    }

    @available(*, deprecated, message: "rewrite: encoded(padding: $0 ? .included : .omitted)")
    @inlinable
    public func encoded(padding: Bool) -> String {
        encoded(padding: padding ? .included : .omitted)
    }

    @inlinable
    public var url: IETF.RFC.`4648`.Base64.URL.SpanWrapper {
        @_lifetime(copy self)
        get {
            IETF.RFC.`4648`.Base64.URL.SpanWrapper(span)
        }
    }
}
