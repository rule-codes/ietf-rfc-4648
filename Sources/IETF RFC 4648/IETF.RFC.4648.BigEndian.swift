public import Binary

extension IETF.RFC.`4648` {
    @frozen
    @usableFromInline
    package struct BigEndian<T: FixedWidthInteger> {
        @usableFromInline
        let value: T

        @inlinable
        package init(_ value: T) {
            self.value = value
        }
    }
}

extension IETF.RFC.`4648`.BigEndian: RandomAccessCollection {
    @inlinable
    package var startIndex: Int { 0 }

    @inlinable
    package var endIndex: Int { MemoryLayout<T>.size }

    @inlinable
    package subscript(position: Int) -> Byte {
        let shift = (MemoryLayout<T>.size - 1 - position) * 8
        return Byte(bitPattern: UInt8(truncatingIfNeeded: value >> shift))
    }
}
