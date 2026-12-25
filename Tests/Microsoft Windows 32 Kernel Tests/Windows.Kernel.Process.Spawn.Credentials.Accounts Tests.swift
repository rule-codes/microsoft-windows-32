#if File
    import Microsoft_Windows_32_Kernel
    import Microsoft_Windows_32_Kernel_Process
    import Testing

    @Suite struct `Windows.Kernel.Process.Spawn.Credentials.Accounts Tests` {
        @Test
        func `local accounts are named by a dot and others by their own name`() {
            #expect(Microsoft.Windows32.Kernel.Process.Spawn.Credentials.Accounts.local.name == ".")
            #expect(Microsoft.Windows32.Kernel.Process.Spawn.Credentials.Accounts.named("EXAMPLE").name == "EXAMPLE")
        }
    }
#endif
