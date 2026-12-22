#if Kernel
    import Microsoft_Windows_32_Kernel
    import Error
    import Testing

    @Suite struct `Windows.Kernel.Storage.Error Tests` {
        @Test
        func `describes each case`() {
            #expect(Microsoft.Windows32.Kernel.Storage.Error.exhausted.description == "no space left on device")
            #expect(Microsoft.Windows32.Kernel.Storage.Error.quota.description == "disk quota exceeded")
        }

    }
#endif
