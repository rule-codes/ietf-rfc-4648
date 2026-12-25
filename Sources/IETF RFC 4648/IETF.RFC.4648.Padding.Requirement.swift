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
        case .included: .required(IETF.RFC.`4648`.padding.byte)
        case .omitted: .absent
        case .optional: .optional(IETF.RFC.`4648`.padding.byte)
        }
    }
}
