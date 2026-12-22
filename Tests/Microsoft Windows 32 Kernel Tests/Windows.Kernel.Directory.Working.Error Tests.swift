#if Kernel
    import Microsoft_Windows_32_Kernel
    import Error
    import Path
    import Testing

    @Suite struct `Windows.Kernel.Directory.Working.Error Tests` {
        @Test
        func `equal when the case and its value match`() {
            let platform = Error::Error(code: .win32(5))
            #expect(Microsoft.Windows32.Kernel.Directory.Working.Error.path(.notFound) == .path(.notFound))
            #expect(Microsoft.Windows32.Kernel.Directory.Working.Error.path(.notFound) != .path(.exists))
            #expect(Microsoft.Windows32.Kernel.Directory.Working.Error.platform(platform) == .platform(platform))
            #expect(Microsoft.Windows32.Kernel.Directory.Working.Error.platform(platform) != .platform(Error::Error(code: .win32(6))))
            #expect(Microsoft.Windows32.Kernel.Directory.Working.Error.path(.notFound) != .platform(platform))
        }

        @Test
        func `describes each wrapped error`() {
            let platform = Error::Error(code: .win32(5))
            #expect(Microsoft.Windows32.Kernel.Directory.Working.Error.path(.notFound).description == "working directory: not found")
            #expect(Microsoft.Windows32.Kernel.Directory.Working.Error.platform(platform).description == "working directory: \(platform)")
        }

    }
#endif
