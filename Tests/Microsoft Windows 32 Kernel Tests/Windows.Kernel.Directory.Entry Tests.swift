#if Kernel
    import Microsoft_Windows_32_Kernel
    import Testing
    #if os(Windows)
        import String
    #endif

    @Suite struct `Windows.Kernel.Directory.Entry Tests` {
        @Test
        func `only the dot and dot-dot names are skipped entries`() {
            #expect(Microsoft.Windows32.Kernel.Directory.Entry(rawName: [0x2E, 0]).isDotOrDotDot)
            #expect(Microsoft.Windows32.Kernel.Directory.Entry(rawName: [0x2E, 0x2E, 0]).isDotOrDotDot)
            #expect(!Microsoft.Windows32.Kernel.Directory.Entry(rawName: [0x61, 0]).isDotOrDotDot)
        }

        @Test
        func `a name without its terminator gets one`() {
            #expect(Microsoft.Windows32.Kernel.Directory.Entry(rawName: [0x61]).rawName == [0x61, 0])
            #expect(Microsoft.Windows32.Kernel.Directory.Entry(rawName: [0x61, 0]).rawName == [0x61, 0])
            #expect(Microsoft.Windows32.Kernel.Directory.Entry(rawName: []).rawName == [0])
        }

        #if os(Windows)
            @Test
            func `the name is read without its terminator`() {
                let entry = Microsoft.Windows32.Kernel.Directory.Entry(rawName: [0x61, 0x62])
                #expect(entry.withName { $0.span.count } == 2)
                #expect(Microsoft.Windows32.Kernel.Directory.Entry(rawName: []).withName { $0.span.count } == 0)
            }
        #endif
    }
#endif
