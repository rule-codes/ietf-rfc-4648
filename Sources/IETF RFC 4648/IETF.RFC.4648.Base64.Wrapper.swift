import ASCII_Code
import Binary

extension IETF.RFC.`4648`.Base64 {
    @frozen public struct Wrapper<Wrapped> {
        public let wrapped: Wrapped

        @inlinable
        public init(_ wrapped: Wrapped) {
            self.wrapped = wrapped
        }
    }
}

extension IETF.RFC.`4648`.Base64.Wrapper: Swift.Sendable where Wrapped: Swift.Sendable {}
extension IETF.RFC.`4648`.Base64.Wrapper: Swift.Equatable where Wrapped: Swift.Equatable {}
extension IETF.RFC.`4648`.Base64.Wrapper: Swift.Hashable where Wrapped: Swift.Hashable {}
