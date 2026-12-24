extension IETF.RFC.`4648`.Padding {

    @frozen public enum Requirement: Hashable {

        case included

        case omitted

        case optional
    }
}
