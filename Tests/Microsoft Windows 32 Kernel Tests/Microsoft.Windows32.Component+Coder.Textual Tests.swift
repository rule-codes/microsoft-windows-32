#if Coder && File && os(Windows)
    import Coder
    import Microsoft_Windows_32
    import Microsoft_Windows_32_Kernel_File
    import Testing

    @Suite struct `Microsoft.Windows32.Component+Coder.Textual Tests` {

        @Test func `a component is coded as its text`() throws {
            #expect(try Microsoft.Windows32.Component(coded: "report.txt").coded == "report.txt")
        }

        @Test func `a text that is no file name is refused with the reason`() throws {
            let text = "a?b"
            let reason = try #require(throws: Microsoft.Windows32.Component.Error.self) { try Microsoft.Windows32.Component(text) }
            #expect(throws: Coder::Coder.Refusal(expected: "file name", text: text, reason: reason)) { try Microsoft.Windows32.Component(coded: text) }
        }
    }
#endif
