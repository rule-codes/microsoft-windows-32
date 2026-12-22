#if File
    import Microsoft_Windows_32_Kernel
    import Microsoft_Windows_32_Kernel_File
    import Testing

    @Suite struct `Windows.Kernel.Pipe.Availability Tests` {
        @Test
        func `off Windows it throws and hands out no descriptor`() throws {
            #if !os(Windows)
                #expect(throws: Microsoft.Windows32.Kernel.Pipe.Error.self) { _ = try Microsoft.Windows32.Kernel.Pipe.pipe() }
            #endif
        }

    }
#endif
