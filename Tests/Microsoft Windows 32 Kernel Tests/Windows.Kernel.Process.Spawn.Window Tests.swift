#if File
    import Microsoft_Windows_32_Kernel
    import Microsoft_Windows_32_Kernel_Process
    import Testing

    @Suite struct `Windows.Kernel.Process.Spawn.Window Tests` {
        @Test
        func `a window keeps the show state and the title it is given`() {
            let window = Microsoft.Windows32.Kernel.Process.Spawn.Window(show: .minimized, title: "child")
            #expect(window.show == .minimized)
            #expect(window.title == "child")
        }

        @Test
        func `a window asks for nothing by default`() {
            let window = Microsoft.Windows32.Kernel.Process.Spawn.Window()
            #expect(window.show == nil)
            #expect(window.title == nil)
        }
    }
#endif
