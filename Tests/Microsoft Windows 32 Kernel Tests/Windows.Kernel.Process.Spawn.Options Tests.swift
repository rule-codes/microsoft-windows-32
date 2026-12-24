#if Kernel && os(Windows)
    import Testing
    import Microsoft_Windows_32_Kernel
    import Microsoft_Windows_32_Kernel_Process

    extension Microsoft.Windows32.Kernel.Process.Spawn.Options {
        @Suite struct Test {
            @Suite struct Unit {}
        }
    }

    extension Microsoft.Windows32.Kernel.Process.Spawn.Options.Test.Unit {
        @Test
        func `the default options change nothing about the child`() {
            let options = Microsoft.Windows32.Kernel.Process.Spawn.Options()
            #expect(options.console == .inherited)
            #expect(options.window == .init())
            #expect(!options.newGroup && !options.suspended && options.credentials == nil)
        }

        @Test
        func `a password never appears in a description of the options`() {
            let options = Microsoft.Windows32.Kernel.Process.Spawn.Options(
                credentials: .init(user: "nobody", password: .init("s3cret-word"))
            )
            var dumped = ""
            dump(options, to: &dumped)
            #expect(!"\(options)".contains("s3cret-word"))
            #expect(!Swift.String(reflecting: options).contains("s3cret-word"))
            #expect(!dumped.contains("s3cret-word"))
        }
    }
#endif
