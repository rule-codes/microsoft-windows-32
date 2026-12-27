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

    extension Microsoft.Windows32.Kernel.File.Times {
        enum Test {
            @Suite struct Unit {}
        }
    }

    extension Microsoft.Windows32.Kernel.File.Times.Test.Unit {
        @Test(.timeLimit(.minutes(1)))
        func `set modification writes the given time and keeps the others`() throws {
            let tempPath = "test_times_set_\(GetCurrentProcessId()).tmp"
            defer { _ = tempPath.withCString(encodedAs: UTF16.self) { unsafe DeleteFileW($0) } }

            let handle = tempPath.withCString(encodedAs: UTF16.self) { pathPointer in
                unsafe CreateFileW(
                    pathPointer,
                    DWORD(GENERIC_READ) | DWORD(GENERIC_WRITE),
                    0,
                    nil,
                    DWORD(CREATE_ALWAYS),
                    DWORD(FILE_ATTRIBUTE_NORMAL),
                    nil
                )
            }
            guard let handle = unsafe handle, unsafe handle != INVALID_HANDLE_VALUE else {
                Issue.record("CreateFileW failed")
                return
            }

            let descriptor = Kernel.Descriptor(_raw: UInt(bitPattern: handle))
            let timesBefore = Kernel.File.Times.getTimes(descriptor)
            let before = try #require(timesBefore)

            let modification = FILETIME(dwLowDateTime: 0x1234_5600, dwHighDateTime: 0x01D0_0000)
            try Kernel.File.Times.set(modification: modification, on: descriptor)

            let timesAfter = Kernel.File.Times.getTimes(descriptor)
            let after = try #require(timesAfter)
            #expect(after.write.dwLowDateTime == modification.dwLowDateTime)
            #expect(after.write.dwHighDateTime == modification.dwHighDateTime)
            #expect(after.creation.dwLowDateTime == before.creation.dwLowDateTime)
            #expect(after.creation.dwHighDateTime == before.creation.dwHighDateTime)
        }
    }

#endif

#if Kernel
    import Microsoft_Windows_32_Kernel
    import Error
    import Testing

    @Suite struct `Windows.Kernel.File.Times Tests` {
        @Test
        func `describes a platform failure`() {
            let platform = Error::Error(code: .win32(5))
            #expect(Microsoft.Windows32.Kernel.File.Times.Error.platform(platform).description == "file times error: \(platform)")
        }

        @Test
        func `describes which step failed`() {
            #expect(Microsoft.Windows32.Kernel.File.Times.Error.path(.notFound).description == "file times path error: notFound")
            #expect(Microsoft.Windows32.Kernel.File.Times.Error.permission(.forbidden).description == "file times permission error: forbidden")
            #expect(Microsoft.Windows32.Kernel.File.Times.Error.io(.hardware).description == "file times I/O error: hardware")
        }

    }
#endif
