public import ASCII

extension IETF.RFC.`4648` {
    @inlinable
    package static func isWhitespace(_ code: ASCII.Code) -> Bool {
        code.isWhitespace || code == .vtab || code == .ff
    }

    @inlinable
    package static func isASCII(_ text: some StringProtocol) -> Bool {
        text.utf8.allSatisfy { $0 < 0x80 }
    }

    @inlinable
    package static func codes<Text: StringProtocol>(
        of string: Text
    ) -> LazyMapCollection<Text.UTF8View, ASCII.Code>? {
        guard isASCII(string) else { return nil }
        return string.utf8.lazy.map { ASCII.Code(unchecked: Byte(bitPattern: $0)) }
    }

    @inlinable
    @_lifetime(output: copy output)
    package static func octets<Failure: Swift.Error>(
        of output: inout Swift::OutputSpan<ASCII.Code>,
        _ body: (inout Swift::OutputSpan<Byte>) throws(Failure) -> Void
    ) throws(Failure) {
        try unsafe output.withUnsafeMutableBufferPointer { buffer, count throws(Failure) in
            let free = unsafe UnsafeMutableBufferPointer(rebasing: buffer[count...])
            count &+= try unsafe free.withMemoryRebound(to: Byte.self) { free throws(Failure) in
                var octets = unsafe Swift::OutputSpan(buffer: free, initializedCount: 0)
                try body(&octets)
                return unsafe octets.finalize(for: free)
            }
        }
    }
}
