#if Coder && File && os(Windows)
    public import Coder

    extension Microsoft.Windows32.Component: Coder::Coder.Textual {

        public init(coded text: Swift::String) throws(Coder::Coder.Refusal) {
            do throws(Microsoft.Windows32.Component.Error) {
                try self.init(text)
            } catch {
                throw Coder::Coder.Refusal(expected: "file name", text: text, reason: error)
            }
        }

        public var coded: Swift::String { string }
    }
#endif
