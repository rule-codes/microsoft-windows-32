#if Kernel
    import Microsoft_Windows_32_Kernel
    import Error
    import Testing

    @Suite struct `Windows.Kernel.IO.Error Tests` {
        @Test
        func `describes each case`() {
            #expect(Microsoft.Windows32.Kernel.IO.Error.broken.description == "broken pipe")
            #expect(Microsoft.Windows32.Kernel.IO.Error.reset.description == "connection reset")
            #expect(Microsoft.Windows32.Kernel.IO.Error.hardware.description == "I/O error")
            #expect(Microsoft.Windows32.Kernel.IO.Error.illegalSeek.description == "illegal seek")
            #expect(Microsoft.Windows32.Kernel.IO.Error.deviceUnsupported.description == "operation not supported by device")
            #expect(Microsoft.Windows32.Kernel.IO.Error.deviceUnavailable.description == "device unavailable")
            #expect(Microsoft.Windows32.Kernel.IO.Error.unsupported.description == "operation not supported")
        }

    }
#endif
