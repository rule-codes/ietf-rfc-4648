extension IETF.RFC.`4648`.Base16 {

    @frozen public enum Width: Sendable, Hashable {

        case fixed

        case trimmed
    }
}
