#if Kernel && os(Windows)
    import WinSDK
    import Testing

    @testable import Microsoft_Windows_32_Kernel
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
    import Error
    import Path
    import Clock
    import Random
    import CPU
    import Memory

    extension Microsoft.Windows.`32`.Kernel.Process {
        enum Test {
            @Suite struct Unit {}
            @Suite struct EdgeCase {}
            @Suite struct Integration {}
            @Suite(.serialized) struct Performance {}
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Process.Test.Unit {
        @Test
        func `Process namespace exists`() {
            _ = Microsoft.Windows.`32`.Kernel.Process.self
        }

        @Test
        func `Process.Error type exists`() {
            _ = Microsoft.Windows.`32`.Kernel.Process.Error.self
        }

        @Test
        func `Process.Info type exists`() {
            _ = Microsoft.Windows.`32`.Kernel.Process.Info.self
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Process.Test.Unit {
        @Test
        func `getCurrentId returns non-zero`() {
            let pid = Microsoft.Windows.`32`.Kernel.Process.getCurrentId()
            #expect(pid > 0)
        }

        @Test
        func `getCurrentId matches GetCurrentProcessId`() {
            let pid = Microsoft.Windows.`32`.Kernel.Process.getCurrentId()
            let win32Pid = GetCurrentProcessId()
            #expect(pid == win32Pid)
        }

        @Test
        func `getCurrentHandle returns the pseudo handle`() {
            let handle = unsafe Microsoft.Windows.`32`.Kernel.Process.getCurrentHandle()
            #expect(Int(bitPattern: handle) == -1)
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Process.Test.Unit {
        @Test
        func `Error.create exists`() {
            let error = Microsoft.Windows.`32`.Kernel.Process.Error.create(.win32(0))
            if case .create = error {

            } else {
                Issue.record("Expected .create, got \(error)")
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `Error.wait exists`() {
            let error = Microsoft.Windows.`32`.Kernel.Process.Error.wait(.win32(0))
            if case .wait = error {

            } else {
                Issue.record("Expected .wait, got \(error)")
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Process.Test.Integration {

        @Test
        func `spawn succeeds with two inheritable stdio handles`() throws {
            var actions = try Microsoft.Windows.`32`.Kernel.Process.Spawn.Actions()
            let stdoutPipe = try Microsoft.Windows.`32`.Kernel.Pipe.pipe()
            let stderrPipe = try Microsoft.Windows.`32`.Kernel.Pipe.pipe()

            try actions.markHandleInheritable(stdoutPipe.write)
            try actions.markHandleInheritable(stderrPipe.write)
            actions.setStdout(stdoutPipe.write)
            actions.setStderr(stderrPipe.write)

            var commandLine: [WCHAR] = Array("cmd.exe /C exit 0".utf16)
            commandLine.append(0)
            let executable: [WCHAR] = Array(#"C:\Windows\System32\cmd.exe"#.utf16) + [0]

            var spawned: Microsoft.Windows.`32`.Kernel.Process.Spawn.Result?
            try executable.withUnsafeBufferPointer { exePtr in
                try commandLine.withUnsafeMutableBufferPointer { cmdPtr in
                    spawned = try unsafe Microsoft.Windows.`32`.Kernel.Process.Spawn.spawn(
                        executable: exePtr.baseAddress,
                        commandLine: cmdPtr.baseAddress!,
                        environment: nil,
                        workingDirectory: nil,
                        actions: actions
                    )
                }
            }

            guard let result = consume spawned else {
                Issue.record("spawn produced no result")
                return
            }

            let processHandle = unsafe UnsafeMutableRawPointer(
                bitPattern: result.processHandle._rawValue
            )
            unsafe #expect(processHandle != nil)
            if let processHandle = unsafe processHandle {
                let waited = unsafe WaitForSingleObject(processHandle, 10_000)
                #expect(waited == WAIT_OBJECT_0)
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Process.Test.Integration {

        @Test
        func `getExitCode reports exit code 259 of an exited process`() throws {
            let actions = try Microsoft.Windows.`32`.Kernel.Process.Spawn.Actions()

            var commandLine: [WCHAR] = Array("cmd.exe /C exit 259".utf16)
            commandLine.append(0)
            let executable: [WCHAR] = Array(#"C:\Windows\System32\cmd.exe"#.utf16) + [0]

            var spawned: Microsoft.Windows.`32`.Kernel.Process.Spawn.Result?
            try executable.withUnsafeBufferPointer { exePtr in
                try commandLine.withUnsafeMutableBufferPointer { cmdPtr in
                    spawned = try unsafe Microsoft.Windows.`32`.Kernel.Process.Spawn.spawn(
                        executable: exePtr.baseAddress,
                        commandLine: cmdPtr.baseAddress!,
                        environment: nil,
                        workingDirectory: nil,
                        actions: actions
                    )
                }
            }

            guard let result = consume spawned else {
                Issue.record("spawn produced no result")
                return
            }

            let processHandle = unsafe try #require(
                unsafe UnsafeMutableRawPointer(bitPattern: result.processHandle._rawValue)
            )
            let waited = unsafe WaitForSingleObject(processHandle, 10_000)
            #expect(waited == WAIT_OBJECT_0)
            unsafe #expect(Microsoft.Windows.`32`.Kernel.Process.getExitCode(handle: processHandle) == 259)
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Process.Test.EdgeCase {
        @Test
        func `getCurrentId is consistent`() {
            let pid1 = Microsoft.Windows.`32`.Kernel.Process.getCurrentId()
            let pid2 = Microsoft.Windows.`32`.Kernel.Process.getCurrentId()
            #expect(pid1 == pid2)
        }

        @Test
        func `Info has expected properties`() {

            _ = unsafe \Microsoft.Windows.`32`.Kernel.Process.Info.processHandle
            _ = unsafe \Microsoft.Windows.`32`.Kernel.Process.Info.threadHandle
            _ = \Microsoft.Windows.`32`.Kernel.Process.Info.processId
            _ = \Microsoft.Windows.`32`.Kernel.Process.Info.threadId
        }
    }

#endif
