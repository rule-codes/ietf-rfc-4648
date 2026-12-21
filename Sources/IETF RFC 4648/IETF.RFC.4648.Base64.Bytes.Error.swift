extension IETF.RFC.`4648`.Base64.Bytes {

    @frozen public enum Error: Swift.Error, Hashable, Sendable {
        case invalid
    }
}
