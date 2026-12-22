#if Kernel
    import Microsoft_Windows_32_Kernel
    import Testing

    @Suite struct `Windows.Kernel.Socket.Backlog Tests` {
        @Test
        func `every initializer keeps the value and describes it`() {
            #expect(Microsoft.Windows32.Kernel.Socket.Backlog(rawValue: 7).rawValue == 7)
            #expect(Microsoft.Windows32.Kernel.Socket.Backlog(Int32(7)) == 7)
            #expect(Microsoft.Windows32.Kernel.Socket.Backlog.small.description == "16")
        }

    }
#endif
