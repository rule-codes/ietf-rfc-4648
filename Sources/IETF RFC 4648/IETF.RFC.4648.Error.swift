public import Binary
public import Cardinal
public import Ordinal

extension IETF.RFC.`4648` {

    @frozen public enum Error: Swift.Error, Hashable {

        case length(Cardinal)

        case character(Byte, at: Ordinal)
    }
}
