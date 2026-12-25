#if Kernel
    import Microsoft_Windows_32_Kernel
    import Testing

    @Suite struct `Windows.Kernel.File.System.Stats Tests` {
        @Test
        func `stats keep the available bytes they are made with`() {
            #expect(Microsoft.Windows32.Kernel.File.System.Stats(available: 4_096).available == 4_096)
        }
    }
#endif
