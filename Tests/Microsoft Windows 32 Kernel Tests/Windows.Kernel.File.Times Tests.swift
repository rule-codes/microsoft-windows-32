#if Kernel && os(Windows)
    import WinSDK
    import Testing

    @testable import Microsoft_Windows_32_Kernel
    import Microsoft_Windows_32_Kernel_Clock
    import Microsoft_Windows_32_Kernel_Lock
    import Microsoft_Windows_32_Kernel_Console
    import Microsoft_Windows_32_Kernel_Directory
    import Microsoft_Windows_32_Kernel_Environment
    @testable import Microsoft_Windows_32_Kernel_File
    import Microsoft_Windows_32_Kernel_IO
    import Microsoft_Windows_32_Kernel_Terminal
    import Microsoft_Windows_32_Kernel_Memory_Map
    import Microsoft_Windows_32_Kernel_Process
    import Microsoft_Windows_32_Kernel_Socket
    import Microsoft_Windows_32_Kernel_System
    import Microsoft_Windows_32_Kernel_Thread
    import Microsoft_Windows_32_Kernel_Time
    import Error
    import Time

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

    extension Microsoft.Windows32.Kernel.File.Times.Test.Unit {

        private static func withFile(
            _ label: Swift.String,
            _ body: (borrowing Kernel.Descriptor) throws -> Void
        ) throws {
            let name = "test_times_\(label)_\(GetCurrentProcessId()).tmp"
            let handle = name.withCString(encodedAs: UTF16.self) {
                unsafe CreateFileW(
                    $0,
                    DWORD(GENERIC_READ) | DWORD(GENERIC_WRITE),
                    0,
                    nil,
                    DWORD(CREATE_ALWAYS),
                    DWORD(FILE_FLAG_DELETE_ON_CLOSE),
                    nil
                )
            }
            try #require(unsafe handle != INVALID_HANDLE_VALUE)
            try body(Kernel.Descriptor(_raw: UInt(bitPattern: handle)))
        }

        @Test(.timeLimit(.minutes(2)))
        func `a time before 1970 is written and read back`() throws {
            let access = try Time::Time.Instant(secondsSinceUnixEpoch: -1, nanosecondFraction: 500_000_000)
            let modification = try Time::Time.Instant(secondsSinceUnixEpoch: -11_644_473_600, nanosecondFraction: 100)
            try Self.withFile("early") { descriptor in
                try Kernel.File.Times.set(access: access, modification: modification, on: descriptor)
                let stats = try Kernel.File.Stats.get(descriptor: descriptor)
                #expect(stats.accessTime == access)
                #expect(stats.modificationTime == modification)
            }
        }

        @Test(.timeLimit(.minutes(2)), arguments: [Int64.min, -11_644_473_601, 910_692_730_086, Int64.max])
        func `a time that Windows cannot hold throws`(seconds: Int64) throws {
            let instant = Time::Time.Instant(secondsSinceUnixEpoch: seconds)
            let refused = Kernel.File.Times.Error.platform(Error::Error(code: .win32(UInt32(ERROR_INVALID_PARAMETER))))
            try Self.withFile("refused_\(seconds)") { descriptor in
                do throws(Kernel.File.Times.Error) {
                    try Kernel.File.Times.set(access: instant, modification: instant, on: descriptor)
                    Issue.record("The time was written")
                } catch {
                    #expect(error == refused)
                }
            }
        }

        @Test
        func `every file time has an instant`() {
            let first = Time::Time.Instant(_from: FILETIME(dwLowDateTime: 0, dwHighDateTime: 0))
            #expect(first.seconds == -11_644_473_600)
            #expect(first.nanoseconds == 0)
            let last = Time::Time.Instant(_from: FILETIME(dwLowDateTime: .max, dwHighDateTime: .max))
            #expect(last.seconds == 1_833_029_933_770)
            #expect(last.nanoseconds == 955_161_500)
            let middle = Time::Time.Instant(_from: FILETIME(dwLowDateTime: 0, dwHighDateTime: 0x8000_0000))
            #expect(middle.seconds == 910_692_730_085)
            #expect(middle.nanoseconds == 477_580_800)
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
