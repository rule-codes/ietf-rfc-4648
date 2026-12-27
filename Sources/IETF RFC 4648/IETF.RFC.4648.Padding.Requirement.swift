public import Binary

extension IETF.RFC.`4648`.Padding {

    @frozen public enum Requirement: Hashable {

        case included

        case omitted

        case optional
    }
}

extension IETF.RFC.`4648`.Padding.Requirement {

    @inlinable
    package var rule: Binary.Base.Padding {
        switch self {
        case .included: .required
        case .omitted: .absent
        case .optional: .optional
        }
    }
}
