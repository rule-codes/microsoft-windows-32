#if File
    import Microsoft_Windows_32_Kernel
    import Microsoft_Windows_32_Kernel_File
    import Testing

    @Suite struct `Windows.Kernel.File.Open.Mode Tests` {
        @Test
        func `the named modes set read and write`() {
            let mode = Microsoft.Windows32.Kernel.File.Open.Mode(read: true, write: true)
            #expect(mode == .readWrite)
            #expect(Microsoft.Windows32.Kernel.File.Open.Mode.read != .write)
        }

    }
#endif
