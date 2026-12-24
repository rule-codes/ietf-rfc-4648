import ASCII_Code

extension IETF.RFC.`4648`.Base16 {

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

extension IETF.RFC.`4648`.Base16.SpanWrapper {

    @inlinable
    public func encoded(`case`: ASCII.Case = .lower) -> String {
        span.withUnsafeBufferPointer { buffer in
            unsafe IETF.RFC.`4648`.Base16.string(buffer, case: `case`)
        }
    }

    @inlinable
    public func callAsFunction(`case`: ASCII.Case = .lower) -> String {
        encoded(case: `case`)
    }
}
