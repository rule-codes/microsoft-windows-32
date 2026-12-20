#if Kernel && os(Windows)
    import Testing
    import Microsoft_Windows_32_Kernel
    import Microsoft_Windows_32_Kernel_Clock
    import Microsoft_Windows_32_Kernel_Lock
    import Microsoft_Windows_32_Kernel_Console
    import Microsoft_Windows_32_Kernel_Directory
    import Microsoft_Windows_32_Kernel_Environment
    import Microsoft_Windows_32_Kernel_File
    import Microsoft_Windows_32_Kernel_IO
    import Microsoft_Windows_32_Kernel_Terminal
    import Microsoft_Windows_32_Kernel_Memory_Map
    import Microsoft_Windows_32_Kernel_Process
    import Microsoft_Windows_32_Kernel_Socket
    import Microsoft_Windows_32_Kernel_System
    import Microsoft_Windows_32_Kernel_Thread
    import Microsoft_Windows_32_Kernel_Time

    extension Microsoft.Windows.`32`.Kernel.Event {
        @Suite struct Test {
            @Suite struct Unit {}
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Event.Test.Unit {
        @Test(.timeLimit(.minutes(1)))
        func `a fresh event times out and a signaled event stays signaled`() throws(Microsoft.Windows.`32`
            .Kernel
            .Event.Error)
        {
            let event = try Microsoft.Windows.`32`.Kernel.Event()
            let waiting = try event.wait(timeout: 0)
            #expect(!waiting)
            try event.signal()
            let signaled = try event.wait(timeout: 0)
            let retained = try event.wait(timeout: 0)
            #expect(signaled)
            #expect(retained)
        }

        @Test(.timeLimit(.minutes(1)))
        func `signaling one event leaves another event waiting`() throws(Microsoft.Windows.`32`.Kernel.Event
            .Error)
        {
            let first = try Microsoft.Windows.`32`.Kernel.Event()
            let second = try Microsoft.Windows.`32`.Kernel.Event()
            try first.signal()
            let signaled = try first.wait(timeout: 0)
            let unrelated = try second.wait(timeout: 0)
            #expect(signaled)
            #expect(!unrelated)
        }
    }
#endif
