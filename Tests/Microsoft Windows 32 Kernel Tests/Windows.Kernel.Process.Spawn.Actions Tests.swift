#if File
    import Microsoft_Windows_32_Kernel
    import Microsoft_Windows_32_Kernel_Process
    import Testing

    @Suite struct `Windows.Kernel.Process.Spawn.Actions Tests` {
        @Test
        func `off Windows there is no attribute list to make`() throws {
            #if !os(Windows)
                #expect(throws: Microsoft.Windows32.Kernel.Process.Error.self) { _ = try Microsoft.Windows32.Kernel.Process.Spawn.Actions() }
            #endif
        }

    }
#endif
