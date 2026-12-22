#if Kernel
    import Microsoft_Windows_32_Kernel
    import Error
    import Testing

    @Suite struct `Windows.Kernel.File.Flush.Error Tests` {
        @Test
        func `equal when the case and its value match`() {
            let platform = Error::Error(code: .win32(5))
            #expect(Microsoft.Windows32.Kernel.File.Flush.Error.handle(.invalid) == .handle(.invalid))
            #expect(Microsoft.Windows32.Kernel.File.Flush.Error.handle(.invalid) != .handle(.limit(.system)))
            #expect(Microsoft.Windows32.Kernel.File.Flush.Error.platform(platform) == .platform(platform))
            #expect(Microsoft.Windows32.Kernel.File.Flush.Error.platform(platform) != .platform(Error::Error(code: .win32(6))))
            #expect(Microsoft.Windows32.Kernel.File.Flush.Error.handle(.invalid) != .platform(platform))
        }

        @Test
        func `describes each wrapped error`() {
            let platform = Error::Error(code: .win32(5))
            #expect(Microsoft.Windows32.Kernel.File.Flush.Error.handle(.invalid).description == "handle: invalid handle")
            #expect(Microsoft.Windows32.Kernel.File.Flush.Error.platform(platform).description == "\(platform)")
        }

    }
#endif
