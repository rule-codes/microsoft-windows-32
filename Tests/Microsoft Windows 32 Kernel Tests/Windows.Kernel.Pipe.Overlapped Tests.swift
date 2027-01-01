#if File && os(Windows)
    import Microsoft_Windows_32_Kernel
    import Microsoft_Windows_32_Kernel_File
    import Microsoft_Windows_32_Kernel_Process
    import Standard_Library_Extensions_Test_Support
    import Testing
    import WinSDK

    @Suite struct `Windows.Kernel.Pipe.Overlapped Tests` {
        private static func inherited(_ descriptor: borrowing Microsoft.Windows32.Kernel.Descriptor) throws -> Bool {
            var flags: DWORD = 0
            try #require(
                unsafe GetHandleInformation(HANDLE(bitPattern: descriptor._rawValue), &flags)
            )
            return flags & DWORD(HANDLE_FLAG_INHERIT) != 0
        }

        @Test(arguments: [Microsoft.Windows32.Kernel.Pipe.End.read, .write])
        func `only the child's end is inherited`(_ end: Microsoft.Windows32.Kernel.Pipe.End) throws {
            let pipe = try Microsoft.Windows32.Kernel.Pipe.overlapped(end)
            let read = try Self.inherited(pipe.read)
            let write = try Self.inherited(pipe.write)
            #expect(read == (end == .write))
            #expect(write == (end == .read))
        }

        @Test
        func `a standard handle is duplicated, or there is none`() throws {
            if let copy = try Microsoft.Windows32.Kernel.Descriptor.Duplicate.standard(.output) {
                let valid = copy.isValid
                #expect(valid)
            }
        }

        @Test(.hang)
        func `waiting for an exit answers once the process has exited, and not when cancelled first`() async throws {
            let units = Array(#"C:\Windows\System32\cmd.exe /D /C exit 0"#.utf16) + [0]
            let command = UnsafeMutableBufferPointer<UInt16>.allocate(capacity: units.count)
            defer { unsafe command.deallocate() }
            _ = unsafe command.initialize(from: units)
            let actions = try Microsoft.Windows32.Kernel.Process.Spawn.Actions()
            var options = Microsoft.Windows32.Kernel.Process.Spawn.Options()
            options.suspended = true
            let result = unsafe try Microsoft.Windows32.Kernel.Process.Spawn.spawn(
                executable: nil,
                commandLine: command.baseAddress!,
                environment: nil,
                workingDirectory: nil,
                actions: actions,
                options: options
            )
            let handle = result.processHandle._rawValue
            let waiting = Task {
                let process = try Microsoft.Windows32.Kernel.Descriptor.Duplicate.duplicate(rawValue: handle)
                return try await Microsoft.Windows32.Kernel.Process.exited(process)
            }
            waiting.cancel()
            #expect(try await waiting.value == false)
            try Microsoft.Windows32.Kernel.Process.resume(result.threadHandle)
            let exited = try await Microsoft.Windows32.Kernel.Process.exited(result.processHandle)
            #expect(exited)
        }
    }
#endif
