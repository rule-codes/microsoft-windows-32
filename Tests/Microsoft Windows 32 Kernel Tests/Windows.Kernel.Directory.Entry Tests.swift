#if Kernel
    import Microsoft_Windows_32_Kernel
    import Testing

    @Suite struct `Windows.Kernel.Directory.Entry Tests` {
        @Test
        func `only the dot and dot-dot names are skipped entries`() {
            #expect(Microsoft.Windows32.Kernel.Directory.Entry(rawName: [0x2E, 0]).isDotOrDotDot)
            #expect(Microsoft.Windows32.Kernel.Directory.Entry(rawName: [0x2E, 0x2E, 0]).isDotOrDotDot)
            #expect(!Microsoft.Windows32.Kernel.Directory.Entry(rawName: [0x61, 0]).isDotOrDotDot)
        }

    }
#endif
