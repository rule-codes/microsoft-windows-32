#if File
    import Microsoft_Windows_32_Kernel
    import Microsoft_Windows_32_Kernel_File
    import Testing

    @Suite struct `Windows.Kernel.Pipe.Descriptors Tests` {
        #if !os(Windows)
            @Test
            func `keeps the read and write ends apart`() {
                let ends = Microsoft.Windows32.Kernel.Pipe.Descriptors(
                    read: Microsoft.Windows32.Kernel.Descriptor(_rawValue: 4),
                    write: Microsoft.Windows32.Kernel.Descriptor(_rawValue: 8)
                )
                let read = ends.read._rawValue
                let write = ends.write._rawValue
                #expect(read == 4)
                #expect(write == 8)
            }
        #endif

    }
#endif
