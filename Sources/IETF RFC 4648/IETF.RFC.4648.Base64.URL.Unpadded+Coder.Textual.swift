#if Coder
    public import Coder

    extension IETF.RFC.`4648`.Base64.URL.Unpadded: Coder::Coder.Textual {

        public init(coded text: Swift::String) throws(Coder::Coder.Refusal) {
            do throws(IETF.RFC.`4648`.Base64.URL.Unpadded.Error) {
                try self.init(text)
            } catch {
                throw Coder::Coder.Refusal(expected: "base64url text", text: text)
            }
        }

        public var coded: Swift::String { text }
    }
#endif
