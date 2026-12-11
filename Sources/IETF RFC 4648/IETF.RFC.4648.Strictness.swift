extension IETF.RFC.`4648` {

    @frozen public struct Strictness: Sendable, Hashable {

        public var rejectWhitespace: Bool

        public var rejectNonzeroTrailingBits: Bool

        @inlinable
        public init(rejectWhitespace: Bool, rejectNonzeroTrailingBits: Bool) {
            self.rejectWhitespace = rejectWhitespace
            self.rejectNonzeroTrailingBits = rejectNonzeroTrailingBits
        }
    }
}

extension IETF.RFC.`4648`.Strictness {

    public static let lenient = Self(
        rejectWhitespace: false,
        rejectNonzeroTrailingBits: false
    )

    public static let strict = Self(
        rejectWhitespace: true,
        rejectNonzeroTrailingBits: true
    )
}
