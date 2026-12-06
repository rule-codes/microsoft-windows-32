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

    extension Microsoft.Windows.`32`.Kernel.Process.Job {
        @Suite struct Test {
            @Suite struct Unit {}
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Process.Job.Test.Unit {
        @Test
        func `assigning an invalid process reports its typed error`() throws(Microsoft.Windows.`32`.Kernel
            .Process
            .Error)
        {
            let job = try Microsoft.Windows.`32`.Kernel.Process.Job()
            let invalid = Microsoft.Windows.`32`.Kernel.Descriptor.invalid
            do throws(Microsoft.Windows.`32`.Kernel.Process.Error) {
                try job.assign(invalid)
                Issue.record("expected an invalid process handle error")
            } catch {
                #expect(error == .create(.win32(6)))
            }
        }
    }
#endif
