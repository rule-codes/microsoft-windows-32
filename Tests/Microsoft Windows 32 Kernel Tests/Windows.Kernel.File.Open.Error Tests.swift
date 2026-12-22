#if Kernel
    import Microsoft_Windows_32_Kernel
    import Error
    import Path
    import Testing

    @Suite struct `Windows.Kernel.File.Open.Error Tests` {
        @Test
        func `equal when the case and its value match`() {
            let platform = Error::Error(code: .win32(5))
            #expect(Microsoft.Windows32.Kernel.File.Open.Error.path(.notFound) == .path(.notFound))
            #expect(Microsoft.Windows32.Kernel.File.Open.Error.path(.notFound) != .path(.exists))
            #expect(Microsoft.Windows32.Kernel.File.Open.Error.handle(.invalid) == .handle(.invalid))
            #expect(Microsoft.Windows32.Kernel.File.Open.Error.handle(.invalid) != .handle(.limit(.system)))
            #expect(Microsoft.Windows32.Kernel.File.Open.Error.platform(platform) == .platform(platform))
            #expect(Microsoft.Windows32.Kernel.File.Open.Error.platform(platform) != .platform(Error::Error(code: .win32(6))))
            #expect(Microsoft.Windows32.Kernel.File.Open.Error.path(.notFound) != .handle(.invalid))
        }

        @Test
        func `describes each wrapped error`() {
            let platform = Error::Error(code: .win32(5))
            #expect(Microsoft.Windows32.Kernel.File.Open.Error.path(.notFound).description == "path: not found")
            #expect(Microsoft.Windows32.Kernel.File.Open.Error.handle(.invalid).description == "handle: invalid handle")
            #expect(Microsoft.Windows32.Kernel.File.Open.Error.platform(platform).description == "\(platform)")
        }

    }
#endif
