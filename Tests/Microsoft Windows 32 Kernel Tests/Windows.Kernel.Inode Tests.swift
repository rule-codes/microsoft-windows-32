#if Kernel
    import Microsoft_Windows_32_Kernel
    import Testing

    @Suite struct `Windows.Kernel.Inode Tests` {
        @Test
        func `every initializer keeps the value and describes it`() {
            #expect(Microsoft.Windows32.Kernel.Inode(rawValue: 7).rawValue == 7)
            #expect(Microsoft.Windows32.Kernel.Inode(UInt64(7)) == 7)
            #expect(Microsoft.Windows32.Kernel.Inode(7).description == "7")
        }

    }
#endif
