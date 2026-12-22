#if Kernel
    import Microsoft_Windows_32_Kernel
    import Error
    import Testing

    @Suite struct `Windows.Kernel.File.Direct.Requirements.Reason Tests` {
        @Test
        func `describes each case`() {
            #expect(Microsoft.Windows32.Kernel.File.Direct.Requirements.Reason.platformUnsupported.description == "Platform does not support strict Direct I/O")
            #expect(Microsoft.Windows32.Kernel.File.Direct.Requirements.Reason.sectorSizeUndetermined.description == "Could not determine sector size")
            #expect(Microsoft.Windows32.Kernel.File.Direct.Requirements.Reason.filesystemUnsupported.description == "Filesystem does not support Direct I/O")
            #expect(Microsoft.Windows32.Kernel.File.Direct.Requirements.Reason.invalidHandle.description == "Invalid file handle")
        }

    }
#endif
