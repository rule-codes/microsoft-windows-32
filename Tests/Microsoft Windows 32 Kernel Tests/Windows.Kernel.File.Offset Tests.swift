#if Kernel
    import Microsoft_Windows_32_Kernel
    import Testing

    @Suite struct `Windows.Kernel.File.Offset Tests` {
        @Test
        func `converts from any integer that fits`() {
            #expect(Microsoft.Windows32.Kernel.File.Offset(7 as Int) == Microsoft.Windows32.Kernel.File.Offset(Int64(7)))
            #expect(Microsoft.Windows32.Kernel.File.Offset(exactly: UInt8(7)) == Microsoft.Windows32.Kernel.File.Offset(Int64(7)))
            #expect(Microsoft.Windows32.Kernel.File.Offset(exactly: UInt64(Int64.max)) == .max)
            #expect(Microsoft.Windows32.Kernel.File.Offset(exactly: UInt64(Int64.max) + 1) == nil)
        }

    }
#endif
