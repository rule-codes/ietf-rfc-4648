public import ASCII_Code

extension IETF.RFC.`4648` {

    @frozen
    @usableFromInline
    struct Octets<Codes: Swift::Collection<ASCII.Code>> {

        @usableFromInline
        let codes: Codes

        @inlinable
        init(_ codes: Codes) {
            self.codes = codes
        }
    }
}

extension IETF.RFC.`4648`.Octets: Swift::Collection {

    @inlinable
    var startIndex: Codes.Index { codes.startIndex }

    @inlinable
    var endIndex: Codes.Index { codes.endIndex }

    @inlinable
    var count: Int { codes.count }

    @inlinable
    func index(after index: Codes.Index) -> Codes.Index { codes.index(after: index) }

    @inlinable
    subscript(position: Codes.Index) -> Byte { codes[position].byte }

    @inlinable
    func withContiguousStorageIfAvailable<Result>(
        _ body: (UnsafeBufferPointer<Byte>) throws -> Result
    ) rethrows -> Result? {
        try codes.withContiguousStorageIfAvailable { codes in
            try unsafe codes.withMemoryRebound(to: Byte.self) { try unsafe body($0) }
        }
    }
}
