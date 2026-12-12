extension IETF.RFC.`4648` {
    @usableFromInline
    package struct Group {
        @usableFromInline
        var storage: InlineArray<8, UInt8>

        @usableFromInline
        package var count: Int

        @inlinable
        package init() {
            storage = InlineArray(repeating: 0)
            count = 0
        }
    }
}

extension IETF.RFC.`4648`.Group {
    @inlinable
    package var isEmpty: Bool { count == 0 }

    @inlinable
    package mutating func append(_ value: UInt8) {
        storage[count] = value
        count += 1
    }

    @inlinable
    package mutating func removeAll() {
        count = 0
    }

    @inlinable
    package subscript(index: Int) -> UInt8 {
        storage[index]
    }
}
