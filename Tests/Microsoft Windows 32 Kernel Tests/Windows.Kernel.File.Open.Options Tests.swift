#if Kernel
    import Microsoft_Windows_32_Kernel
    import Testing

    @Suite struct `Windows.Kernel.File.Open.Options Tests` {
        @Test
        func `keeps its raw value`() {
            #expect(Microsoft.Windows32.Kernel.File.Open.Options(rawValue: 3).rawValue == 3)
        }

    }
#endif
