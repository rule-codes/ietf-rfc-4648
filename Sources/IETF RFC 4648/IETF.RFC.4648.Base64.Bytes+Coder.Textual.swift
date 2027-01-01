#if Coder
    public import Coder

    extension IETF.RFC.`4648`.Base64.Bytes: Coder::Coder.Textual {

        public init(coded text: Swift::String) throws(Coder::Coder.Refusal) {
            do throws(IETF.RFC.`4648`.Base64.Bytes.Error) {
                try self.init(text)
            } catch {
                throw Coder::Coder.Refusal(expected: "padded Base64 text", text: text)
            }
        }

        public var coded: Swift::String { text }
    }
#endif
