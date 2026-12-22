#if Kernel
    import Microsoft_Windows_32_Memory
    import Microsoft_Windows_32
    import Testing

    @Suite struct `Windows.Memory.Allocation.Statistics Tests` {
        @Test
        func `statistics with the same counts are equal`() {
            let none = Microsoft.Windows32.Memory.Allocation.Statistics()
            #expect(Set([none, none]).count == 1)
            #if !os(Windows)
                #expect(Microsoft.Windows32.Memory.Allocation.Statistics.capture() == none)
            #endif
        }

    }
#endif
