import ASCII
import IETF_RFC_4648
import Testing

private func octets(_ text: String) -> [Byte] { text.utf8.map(Byte.init(bitPattern:)) }
private func text(_ codes: [ASCII.Code]) -> String { String(decoding: codes.map(\.underlying), as: UTF8.self) }

@Suite struct `IETF.RFC.4648.Base64.URL.Encoder Tests` {
    @Test func `bytes are written with the form's own padding unless asked otherwise`() {
        #expect(String.base64URL(octets("f")) == "Zg==")
        #expect(String.base64URL(octets("f"), padding: .omitted) == "Zg")
        #expect(String.base64URL(octets("f"), padding: .included) == "Zg==")
        #expect(String.base64URL(octets("")).isEmpty)
    }

    @Test(
        arguments: [
            (String.base64URL(UInt8(0)), "AA=="),
            (String.base64URL(UInt8(255)), "_w=="),
            (String.base64URL(UInt16(258)), "AQI="),
            (String.base64URL(UInt32(0)), "AAAAAA=="),
            (String.base64URL(UInt32(123456)), "AAHiQA=="),
            (String.base64URL(UInt64(1)), "AAAAAAAAAAE="),
            (String.base64URL(UInt32(4_294_967_295)), "_____w=="),
            (String.base64URL(UInt32(123_456), padding: .omitted), "AAHiQA"),
        ] as [(String, String)]
    )
    func `an integer is written big-endian at its full width`(written: String, expected: String) {
        #expect(written == expected)
    }

    @Test(.tags(.`section 3.2`)) func `every way to write base64url pads unless asked otherwise`() {
        let bytes = octets("f")
        let codes: [ASCII.Code] = IETF.RFC.`4648`.Base64.URL.encode(bytes)
        var appended: [ASCII.Code] = []
        IETF.RFC.`4648`.Base64.URL.encode(bytes, into: &appended)
        var wrapped: [ASCII.Code] = []
        bytes.base64URL.encode(into: &wrapped)
        let written = [
            text(codes), text(appended), text(wrapped), String.base64URL(bytes), String.base64URL(UInt8(ascii: "f")),
            String.base64.url(bytes), bytes.base64URL.encoded(), bytes.base64URL(), bytes.span.base64.url.encoded(),
        ]

        #expect(written.allSatisfy { $0 == "Zg==" })

        let bareCodes: [ASCII.Code] = IETF.RFC.`4648`.Base64.URL.encode(bytes, padding: .omitted)
        var bareAppended: [ASCII.Code] = []
        IETF.RFC.`4648`.Base64.URL.encode(bytes, into: &bareAppended, padding: .omitted)
        var bareWrapped: [ASCII.Code] = []
        bytes.base64URL.encode(into: &bareWrapped, padding: .omitted)
        let bare = [
            text(bareCodes), text(bareAppended), text(bareWrapped), String.base64URL(bytes, padding: .omitted),
            String.base64URL(UInt8(ascii: "f"), padding: .omitted), String.base64.url(bytes, padding: .omitted),
            bytes.base64URL.encoded(padding: .omitted), bytes.base64URL(padding: .omitted),
            bytes.span.base64.url.encoded(padding: .omitted),
        ]

        #expect(bare.allSatisfy { $0 == "Zg" })
    }
}
