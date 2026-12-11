import ASCII
import Binary

extension IETF.RFC.`4648`.Base32 {
    @frozen public struct Wrapper<Wrapped> {
        public let wrapped: Wrapped

        @inlinable
        public init(_ wrapped: Wrapped) {
            self.wrapped = wrapped
        }
    }
}
