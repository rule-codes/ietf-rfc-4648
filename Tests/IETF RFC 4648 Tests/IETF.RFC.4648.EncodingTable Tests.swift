import ASCII_Code
import IETF_RFC_4648
import Testing

@Suite struct `IETF.RFC.4648.EncodingTable Tests` {
    @Test(arguments: [(IETF.RFC.`4648`.EncodingTable.Sensitivity.matched, [UInt8?](arrayLiteral: 0, 1, nil, nil)), (.ignored, [0, 1, 0, 1])])
    func `the decoding table inverts the alphabet, in both cases only when case is ignored`(
        sensitivity: IETF.RFC.`4648`.EncodingTable.Sensitivity,
        expected: [UInt8?]
    ) {
        let table = IETF.RFC.`4648`.EncodingTable(encode: [.A, .b], case: sensitivity)
        let found = [ASCII.Code.A, .b, .a, .B].map { table.decode[Int($0.underlying)] }

        #expect(table.encode == [.A, .b])
        #expect(table.decode.count == 256)
        #expect(found == expected)
    }

    @Test func `the case is matched unless asked otherwise`() {
        let table = IETF.RFC.`4648`.EncodingTable(encode: [.A])

        #expect(table.decode[Int(ASCII.Code.a.underlying)] == nil)
    }
}
