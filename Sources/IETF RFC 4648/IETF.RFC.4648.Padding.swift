extension IETF.RFC.`4648` {

    /// Whether an encoding ends with the pad character `=` (RFC 4648, Section 3.2).
    ///
    /// With `.included`, the encoded length is a multiple of the quantum (4 for base 64, 8 for base 32). With
    /// `.omitted`, the pad characters are left out, as the specification that refers to RFC 4648 may say.
    public enum Padding: Sendable, Hashable {

        /// The encoding ends with `=` characters to a full quantum.
        case included

        /// The encoding has no `=` characters.
        case omitted
    }
}
