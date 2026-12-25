#if File
    import Microsoft_Windows_32_Kernel
    import Microsoft_Windows_32_Kernel_Process
    import Testing

    @Suite struct `Windows.Kernel.Process.Spawn.Password Tests` {
        @Test
        func `every description of a password withholds its text`() {
            let password = Microsoft.Windows32.Kernel.Process.Spawn.Password("s3cret-word")
            #expect(password.description == "<redacted>")
            #expect(password.debugDescription == "<redacted>")
            #expect(password.customMirror.children.isEmpty)
        }

        @Test
        func `passwords are equal when their text is`() {
            let password = Microsoft.Windows32.Kernel.Process.Spawn.Password("s3cret-word")
            #expect(password == .init("s3cret-word"))
            #expect(password != .init("other-word"))
        }
    }
#endif
