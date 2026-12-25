extension IETF.RFC.`4648`.EncodingTable {

    @usableFromInline
    enum Width {

        case quintet

        case sextet
    }
}

extension IETF.RFC.`4648`.EncodingTable.Width {

    @inline(__always)
    var bits: Int {
        switch self {
        case .quintet: 5
        case .sextet: 6
        }
    }

    @inline(__always)
    var bytes: Int {
        switch self {
        case .quintet: 5
        case .sextet: 3
        }
    }

    @inline(__always)
    var characters: Int {
        switch self {
        case .quintet: 8
        case .sextet: 4
        }
    }
}
