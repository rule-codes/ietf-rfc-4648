import ASCII_Code
public import Binary

extension IETF.RFC.`4648` {

    @frozen public struct Strictness: Hashable {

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

extension IETF.RFC.`4648`.Strictness {

    @inlinable
    var trailing: Binary.Base.Trailing { rejectNonzeroTrailingBits ? .zero : .any }

    @inlinable
    func skips(_ byte: Byte) -> Bool {
        !rejectWhitespace && byte.bitPattern < 0x80 && IETF.RFC.`4648`.isWhitespace(ASCII.Code(unchecked: byte))
    }
}
