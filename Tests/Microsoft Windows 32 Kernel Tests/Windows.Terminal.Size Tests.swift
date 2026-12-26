#if Terminal && os(Windows)
    import WinSDK
    import Testing

    import Microsoft_Windows_32_Kernel_Terminal
    import Terminal
    import Terminal_Error

    @Suite struct `Windows.Terminal.Size Tests` {

        @Test(arguments: Unattended.allCases)
        func `what is no console has no size`(_ unattended: Unattended) throws {
            try unsafe unattended.withHandle { handle in
                let error = #expect(throws: Terminal.Error.self) {
                    try unsafe Terminal.Size.query(handle: handle)
                }
                #expect(error?.operation == .querySize)
                #expect(error?.underlying != .unsupported)
            }
        }

        @Test(.enabled(if: Screen.isAvailable, "the process has no console"))
        func `a console has a size`() throws {
            try unsafe Screen.withHandle { screen in
                let size = try unsafe Terminal.Size.query(handle: screen)
                #expect(size.rows > 0)
                #expect(size.columns > 0)
            }
        }
    }

#endif
