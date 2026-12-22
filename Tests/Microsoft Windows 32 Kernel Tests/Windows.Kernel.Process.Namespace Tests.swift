#if File
    import Microsoft_Windows_32_Kernel
    import Microsoft_Windows_32_Kernel_Process
    import Error
    import Testing

    @Suite struct `Windows.Kernel.Process.Namespace Tests` {
        @Test
        func `describes each process error`() {
            let platform = Error::Error(code: .win32(5))
            let code = Error::Error.Code.win32(5)
            #expect(Microsoft.Windows32.Kernel.Process.Error.create(code).description == "create: \(code)")
            #expect(Microsoft.Windows32.Kernel.Process.Error.wait(code).description == "wait: \(code)")
            #expect(Microsoft.Windows32.Kernel.Process.Error.platform(platform).description == "\(platform)")
        }

    }
#endif
