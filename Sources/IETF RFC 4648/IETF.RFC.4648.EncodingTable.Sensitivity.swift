extension IETF.RFC.`4648`.EncodingTable {

    @frozen public enum Sensitivity: Sendable, Hashable {

        case matched

        case ignored
    }
}
