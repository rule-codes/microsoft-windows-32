#if File && os(Windows)
    import WinSDK
    import Error
    import Path
    import Testing

    import Microsoft_Windows_32_Kernel
    import Microsoft_Windows_32_Kernel_File

    @Suite(.serialized) struct `Windows.Kernel.File.Attributes.Extended Tests` {

        private static func withFile(
            _ label: Swift.String,
            stream size: Int64? = nil,
            _ body: (Path) throws -> Void
        ) throws {
            let name = "test_extended_\(label)_\(GetCurrentProcessId()).tmp"
            for path in size == nil ? [name] : [name, name + ":large"] {
                let handle = path.withCString(encodedAs: UTF16.self) {
                    unsafe CreateFileW($0, DWORD(GENERIC_WRITE), 0, nil, DWORD(CREATE_ALWAYS), DWORD(FILE_ATTRIBUTE_NORMAL), nil)
                }
                try #require(unsafe handle != INVALID_HANDLE_VALUE)
                defer { _ = unsafe CloseHandle(handle) }
                guard let size, path != name else { continue }
                var returned: DWORD = 0
                let sparse: DWORD = 0x0009_00C4
                let isSparse = unsafe DeviceIoControl(handle, sparse, nil, 0, nil, 0, &returned, nil)
                try #require(isSparse)
                var end = LARGE_INTEGER()
                unsafe end.QuadPart = size
                let isMoved = unsafe SetFilePointerEx(handle, end, nil, DWORD(FILE_BEGIN))
                try #require(isMoved)
                let isSized = unsafe SetEndOfFile(handle)
                try #require(isSized)
            }
            defer { _ = name.withCString(encodedAs: UTF16.self) { unsafe DeleteFileW($0) } }
            try body(try Path(validating: name))
        }

        @Test(.timeLimit(.minutes(2)))
        func `a value is read back as it was written`() throws {
            try Self.withFile("small") { path in
                let value: [UInt8] = [1, 2, 3]
                try Microsoft.Windows32.Kernel.File.Attributes.Extended.set(name: "small", value: value.span.bytes, path: path.view)
                #expect(try Microsoft.Windows32.Kernel.File.Attributes.Extended.get(name: "small", path: path.view) == value)
            }
        }

        @Test(.timeLimit(.minutes(2)))
        func `a value of more than 4 GiB is read whole`() throws {
            try Self.withFile("whole", stream: Int64(Room.count)) { path in
                let value = try Microsoft.Windows32.Kernel.File.Attributes.Extended.get(name: "large", path: path.view)
                #expect(value.count == Room.count)
            }
        }

        @Test(.timeLimit(.minutes(2)))
        func `a value larger than memory throws`() throws {
            try Self.withFile("memory", stream: 1 << 43) { path in
                do throws(Microsoft.Windows32.Kernel.File.Attributes.Extended.Error) {
                    _ = try Microsoft.Windows32.Kernel.File.Attributes.Extended.get(name: "large", path: path.view)
                    Issue.record("A value of 8 TiB was read")
                } catch {
                    #expect(error.code == .win32(UInt32(ERROR_NOT_ENOUGH_MEMORY)))
                }
            }
        }

        @Test(.timeLimit(.minutes(2)))
        func `a value of more than 4 GiB that cannot be read throws`() throws {
            let made = Room(committed: false)
            guard let room = made else {
                Issue.record("Could not reserve memory: \(GetLastError())")
                return
            }
            let value = unsafe RawSpan(_unsafeBytes: UnsafeRawBufferPointer(room.bytes))
            try Self.withFile("unreadable") { path in
                #expect(throws: Microsoft.Windows32.Kernel.File.Attributes.Extended.Error.self) {
                    try Microsoft.Windows32.Kernel.File.Attributes.Extended.set(name: "large", value: value, path: path.view)
                }
            }
        }
    }

#endif
