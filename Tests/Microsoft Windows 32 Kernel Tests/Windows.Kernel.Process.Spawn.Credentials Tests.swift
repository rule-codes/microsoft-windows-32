#if File
    import Microsoft_Windows_32_Kernel
    import Microsoft_Windows_32_Kernel_Process
    import Testing

    @Suite struct `Windows.Kernel.Process.Spawn.Credentials Tests` {
        @Test
        func `an account is local and loads no profile unless asked`() {
            let credentials = Microsoft.Windows32.Kernel.Process.Spawn.Credentials(user: "nobody", password: .init("s3cret-word"))
            #expect(credentials.user == "nobody")
            #expect(credentials.accounts == .local)
            #expect(credentials.password == .init("s3cret-word"))
            #expect(!credentials.loadsProfile)
        }

        @Test
        func `the accounts and the profile are kept as given`() {
            let credentials = Microsoft.Windows32.Kernel.Process.Spawn.Credentials(
                user: "nobody",
                accounts: .named("EXAMPLE"),
                password: .init("s3cret-word"),
                loadsProfile: true
            )
            #expect(credentials.accounts == .named("EXAMPLE"))
            #expect(credentials.loadsProfile)
        }
    }
#endif
