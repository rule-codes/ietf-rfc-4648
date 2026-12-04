extension IETF.RFC.`4648`.EncodingTable {

    /// Whether decoding tells an uppercase letter from its lowercase letter.
    public enum Sensitivity: Sendable, Hashable {

        /// Only the letters of the alphabet decode.
        case sensitive

        /// A letter of the alphabet and the same letter in the other case decode to the same value.
        case insensitive
    }
}
