extension IETF.RFC.`4648` {

    @frozen public enum Padding: Sendable, Hashable {

        case included

        case omitted
    }
}
