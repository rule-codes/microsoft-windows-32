#if File
    import Microsoft_Windows_32_Kernel
    import Microsoft_Windows_32_Kernel_Process
    import Testing

    @Suite struct `Windows.Kernel.Process.Spawn.Result Tests` {
        @Test
        func `keeps the identifiers of the new process`() {
            let result = Microsoft.Windows32.Kernel.Process.Spawn.Result(
                processHandle: Microsoft.Windows32.Kernel.Descriptor.invalid,
                threadHandle: Microsoft.Windows32.Kernel.Descriptor.invalid,
                processID: 1,
                threadID: 2
            )
            let process = result.processID
            let thread = result.threadID
            #expect(process == 1)
            #expect(thread == 2)
        }

    }
#endif
