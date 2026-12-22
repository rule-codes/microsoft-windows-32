#if Kernel
    import Microsoft_Windows_32_Kernel
    import Tagged
    import Testing

    @Suite struct `Windows.Kernel.Group Tests` {
        @Test
        func `the root group is zero`() {
            #expect(Microsoft.Windows32.Kernel.Group.ID.root.underlying == 0)
        }

    }
#endif
