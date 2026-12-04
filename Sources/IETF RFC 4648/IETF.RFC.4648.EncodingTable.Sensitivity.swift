extension IETF.RFC.`4648`.EncodingTable {

    /// Whether decoding tells an uppercase letter from its lowercase letter.
    public enum Sensitivity: Sendable, Hashable {

        /// The case of a letter is matched: only the letters of the alphabet decode.
        case matched

        /// The case of a letter is ignored: a letter of the alphabet and the same letter in the other case decode
        /// to the same value.
        case ignored
    }
}
