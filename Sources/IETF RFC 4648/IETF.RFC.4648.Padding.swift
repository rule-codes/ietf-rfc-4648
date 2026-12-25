public import Binary

extension IETF.RFC.`4648` {

    @frozen public enum Padding: Hashable {

        case included

        case omitted
    }
}

extension IETF.RFC.`4648`.Padding {

    @inlinable
    package var pad: Byte? {
        switch self {
        case .included: IETF.RFC.`4648`.padding.byte
        case .omitted: nil
        }
    }
}
