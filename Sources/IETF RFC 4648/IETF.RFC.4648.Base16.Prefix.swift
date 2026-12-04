extension IETF.RFC.`4648`.Base16 {

    /// Whether base 16 decoding accepts a leading `0x` or `0X`.
    public enum Prefix: Sendable, Hashable {

        /// A leading `0x` or `0X` is skipped; the digits after it are decoded.
        case accepted

        /// A leading `0x` or `0X` is an error, because `x` is not a base 16 digit.
        case rejected
    }
}
