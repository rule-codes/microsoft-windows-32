#if Terminal && os(Windows)
    import WinSDK
    import Testing

    import Microsoft_Windows_32_Kernel_Console
    import Microsoft_Windows_32_Kernel_Terminal
    import Terminal
    import Terminal_Error

    @Suite struct `Windows.Terminal.Mode.Sequences Tests` {

        @Test(arguments: Unattended.allCases)
        func `what is no console takes no control sequences`(_ unattended: Unattended) throws {
            try unsafe unattended.withHandle { handle in
                let error = #expect(throws: Terminal.Error.self) {
                    try unsafe Terminal.Mode.Sequences.enable(handle: handle)
                }
                #expect(error?.operation == .enableVT)
                #expect(error?.underlying != .unsupported)
            }
        }

        @Test
        func `control sequences are not switched on for the input`() {
            let error = #expect(throws: Terminal.Error.self) {
                try Terminal.Stream.stdin.mode.sequences.enable()
            }
            #expect(error?.operation == .enableVT)
            #expect(error?.underlying == .unsupported)
        }

        @Test(.enabled(if: Screen.isAvailable, "the process has no console"))
        func `a console takes control sequences and keeps its other modes`() throws {
            try unsafe Screen.withHandle { screen in
                #expect(unsafe Microsoft.Windows32.Kernel.Console.setOutputMode(screen, mode: .default))
                try unsafe Terminal.Mode.Sequences.enable(handle: screen)
                let mode = unsafe Microsoft.Windows32.Kernel.Console.getOutputMode(screen)
                #expect(mode?.isSuperset(of: .ansi) == true)
            }
        }
    }

#endif
