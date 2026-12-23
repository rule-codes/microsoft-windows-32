#if Terminal && os(Windows)
    import WinSDK
    import Testing

    import Microsoft_Windows_32_Kernel_Console
    import Microsoft_Windows_32_Kernel_Terminal
    import Terminal

    @Suite struct `Windows.Terminal.Stream.Interactive Tests` {

        @Test(arguments: Terminal.Stream.allCases)
        func `a standard stream is interactive only as a character device`(_ stream: Terminal.Stream) {
            let isCharacterDevice = unsafe GetFileType(stream.handle) == DWORD(FILE_TYPE_CHAR)
            #expect(!stream.interactive() || isCharacterDevice)
        }

        @Test(arguments: Unattended.allCases)
        func `what is no console is not interactive`(_ unattended: Unattended) throws {
            try unsafe unattended.withHandle { handle in
                #expect(unsafe !Microsoft.Windows32.Kernel.Console.isConsole(handle))
            }
        }

        @Test(.enabled(if: Screen.isAvailable, "the process has no console"))
        func `a console is interactive`() throws {
            try unsafe Screen.withHandle { screen in
                #expect(unsafe Microsoft.Windows32.Kernel.Console.isConsole(screen))
            }
        }
    }

#endif
