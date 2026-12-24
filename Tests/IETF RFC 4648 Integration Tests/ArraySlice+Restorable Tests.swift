import IETF_RFC_4648
import Testing

private protocol Restorable {
    associatedtype Checkpoint

    func mark() -> Checkpoint
}

extension ArraySlice<UInt8>: Restorable {
    fileprivate func mark() -> Int { startIndex }
}

@Suite
struct `ArraySlice+Restorable Tests` {

    @Test
    func `a user's own Checkpoint is the one a slice takes`() {
        let slice: ArraySlice<UInt8> = [0x66, 0x6F]
        #expect(slice.mark() == 0)
    }
}
