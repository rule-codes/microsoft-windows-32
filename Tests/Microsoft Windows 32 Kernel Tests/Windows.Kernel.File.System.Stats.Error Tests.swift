#if Kernel
    import Microsoft_Windows_32_Kernel
    import Error
    import Path
    import Testing

    @Suite struct `Windows.Kernel.File.System.Stats.Error Tests` {
        @Test
        func `describes each wrapped error`() {
            let platform = Error::Error(code: .win32(5))
            #expect(Microsoft.Windows32.Kernel.File.System.Stats.Error.path(.notFound).description == "path: not found")
            #expect(Microsoft.Windows32.Kernel.File.System.Stats.Error.handle(.invalid).description == "handle: invalid handle")
            #expect(Microsoft.Windows32.Kernel.File.System.Stats.Error.platform(platform).description == "\(platform)")
        }

    }
#endif
