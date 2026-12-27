public import Binary

extension IETF.RFC.`4648` {

    @frozen public enum Padding: Hashable {

        case included

        case omitted
    }
}

extension IETF.RFC.`4648`.Padding {

    @inlinable
    package var rule: Binary.Base.Padding {
        switch self {
        case .included: .required
        case .omitted: .absent
        }
    }
}
