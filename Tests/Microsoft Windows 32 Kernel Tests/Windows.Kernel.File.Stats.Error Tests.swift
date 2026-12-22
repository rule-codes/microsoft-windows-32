#if Kernel
    import Microsoft_Windows_32_Kernel
    import Error
    import Testing

    @Suite struct `Windows.Kernel.File.Stats.Error Tests` {
        @Test
        func `describes each wrapped error`() {
            let platform = Error::Error(code: .win32(5))
            #expect(Microsoft.Windows32.Kernel.File.Stats.Error.handle(.invalid).description == "handle: invalid handle")
            #expect(Microsoft.Windows32.Kernel.File.Stats.Error.platform(platform).description == "\(platform)")
        }

    }
#endif
