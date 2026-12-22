#if Kernel
    import Microsoft_Windows_32_Kernel
    import Testing

    @Suite struct `Windows.Kernel.Device Tests` {
        @Test
        func `every initializer keeps the value`() {
            #expect(Microsoft.Windows32.Kernel.Device(rawValue: 7).rawValue == 7)
            #expect(Microsoft.Windows32.Kernel.Device(UInt64(7)) == 7)
        }

    }
#endif
