#if Coder
    import Coder
    import IETF_RFC_4648
    import Testing

    @Suite struct `IETF.RFC.4648.Base64.Bytes+Coder.Textual Tests` {

        private typealias Base64 = IETF.RFC.`4648`.Base64

        @Test func `bytes are coded as the text of their alphabet and padding`() throws {
            #expect(try Base64.Bytes(coded: "+/8=").coded == "+/8=")
            #expect(try Base64.URL.Bytes(coded: "-_8").coded == "-_8=")
            #expect(try Base64.URL.Unpadded(coded: "-_8=").coded == "-_8")
        }

        @Test func `another text is refused`() {
            #expect(throws: Coder::Coder.Refusal(expected: "padded Base64 text", found: #""+/8""#)) { try Base64.Bytes(coded: "+/8") }
            #expect(throws: Coder::Coder.Refusal(expected: "base64url text", found: #""+/8""#)) { try Base64.URL.Bytes(coded: "+/8") }
            #expect(throws: Coder::Coder.Refusal(expected: "base64url text", found: #""+/8""#)) { try Base64.URL.Unpadded(coded: "+/8") }
        }
    }
#endif
