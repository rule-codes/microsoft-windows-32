#if Kernel
    import Microsoft_Windows_32_Kernel
    import Error
    import Testing

    @Suite struct `Windows.Kernel.Socket.Shutdown.Error Tests` {
        @Test
        func `equal when the case and its value match`() {
            let platform = Error::Error(code: .win32(5))
            #expect(Microsoft.Windows32.Kernel.Socket.Shutdown.Error.platform(platform) == .platform(platform))
            #expect(Microsoft.Windows32.Kernel.Socket.Shutdown.Error.platform(platform) != .platform(Error::Error(code: .win32(6))))
        }

        @Test
        func `describes each wrapped error`() {
            let platform = Error::Error(code: .win32(5))
            #expect(Microsoft.Windows32.Kernel.Socket.Shutdown.Error.platform(platform).description == "\(platform)")
        }

    }
#endif
