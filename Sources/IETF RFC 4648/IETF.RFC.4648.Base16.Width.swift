extension IETF.RFC.`4648`.Base16 {

    /// How many digits the base 16 encoding of an integer has.
    public enum Width: Sendable, Hashable {

        /// Two digits for each byte of the integer's type, leading zeros included: `00ff` for `UInt16(255)`.
        case fixed

        /// The leading zeros are removed, and at least one digit stays: `ff` for `UInt16(255)`, `0` for zero.
        case trimmed
    }
}
