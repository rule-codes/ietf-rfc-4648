import IETF_RFC_4648
import Testing

private protocol Fallible {
    associatedtype Failure

    func failure() -> Failure
}

extension ArraySlice<UInt8>: Fallible {
    fileprivate func failure() -> Int { count }
}

@Suite
struct `ArraySlice+Fallible Tests` {

    @Test
    func `a user's own Failure is the one a slice takes`() {
        let slice: ArraySlice<UInt8> = [0x66, 0x6F]
        #expect(slice.failure() == 2)
    }
}
