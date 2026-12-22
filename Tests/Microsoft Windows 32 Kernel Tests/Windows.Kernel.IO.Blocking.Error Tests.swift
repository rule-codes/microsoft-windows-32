#if Kernel
    import Microsoft_Windows_32_Kernel
    import Error
    import Testing

    @Suite struct `Windows.Kernel.IO.Blocking.Error Tests` {
        @Test
        func `describes each case`() {
            #expect(Microsoft.Windows32.Kernel.IO.Blocking.Error.wouldBlock.description == "operation would block")
        }

    }
#endif
