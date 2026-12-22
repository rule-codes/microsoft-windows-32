#if Kernel
    import Microsoft_Windows_32_Kernel
    import Tagged
    import Testing

    @Suite struct `Windows.Kernel.User Tests` {
        @Test
        func `the root user is zero`() {
            #expect(Microsoft.Windows32.Kernel.User.ID.root.underlying == 0)
        }

    }
#endif
