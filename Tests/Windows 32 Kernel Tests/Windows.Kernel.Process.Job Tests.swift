#if Kernel && os(Windows)
    import Testing
    import Windows_32_Kernel
    import Windows_32_Kernel_Clock
    import Windows_32_Kernel_Lock
    import Windows_32_Kernel_Console
    import Windows_32_Kernel_Directory
    import Windows_32_Kernel_Environment
    import Windows_32_Kernel_File
    import Windows_32_Kernel_IO
    import Windows_32_Kernel_Terminal
    import Windows_32_Kernel_Memory_Map
    import Windows_32_Kernel_Process
    import Windows_32_Kernel_Socket
    import Windows_32_Kernel_System
    import Windows_32_Kernel_Thread
    import Windows_32_Kernel_Time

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
