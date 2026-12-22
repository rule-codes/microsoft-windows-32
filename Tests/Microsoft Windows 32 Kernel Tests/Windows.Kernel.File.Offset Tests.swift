#if Kernel
    import Microsoft_Windows_32_Kernel
    import Testing

    @Suite struct `Windows.Kernel.File.Offset Tests` {
        @Test
        func `converts from any integer`() {
            #expect(Microsoft.Windows32.Kernel.File.Offset(UInt8(7)) == Microsoft.Windows32.Kernel.File.Offset(Int64(7)))
        }

    }
#endif
