#if File && os(Windows)
    import WinSDK
    import Error
    import Path
    import Standard_Library_Extensions_Test_Support
    import Testing

    import Microsoft_Windows_32_Kernel
    import Microsoft_Windows_32_Kernel_File

    @Suite struct `Windows.Kernel.File.Rename Tests` {

        @Test(.hang)
        func `a move replaces a destination that is held open`() throws {
            let names = ["held_source", "held_destination"].map { "test_\($0)_\(GetCurrentProcessId()).tmp" }
            defer {
                for name in names {
                    _ = name.withCString(encodedAs: UTF16.self) { unsafe DeleteFileW($0) }
                }
            }
            for name in names {
                let created = name.withCString(encodedAs: UTF16.self) {
                    unsafe CreateFileW($0, DWORD(GENERIC_WRITE), 0, nil, DWORD(CREATE_ALWAYS), DWORD(FILE_ATTRIBUTE_NORMAL), nil)
                }
                try #require(unsafe created != INVALID_HANDLE_VALUE)
                _ = unsafe CloseHandle(created)
            }
            let held = names[1].withCString(encodedAs: UTF16.self) {
                unsafe CreateFileW(
                    $0,
                    DWORD(GENERIC_READ),
                    DWORD(FILE_SHARE_READ) | DWORD(FILE_SHARE_WRITE) | DWORD(FILE_SHARE_DELETE),
                    nil,
                    DWORD(OPEN_EXISTING),
                    DWORD(FILE_ATTRIBUTE_NORMAL),
                    nil
                )
            }
            try #require(unsafe held != INVALID_HANDLE_VALUE)
            defer { _ = unsafe CloseHandle(held) }

            let source = try Path(validating: names[0])
            let destination = try Path(validating: names[1])
            try Microsoft.Windows32.Kernel.File.Move.move(from: source.view, to: destination.view)

            let left = names[0].withCString(encodedAs: UTF16.self) { unsafe GetFileAttributesW($0) }
            #expect(left == INVALID_FILE_ATTRIBUTES)
        }

        @Test(.hang)
        func `a destination longer than a Windows path throws`() throws {
            let name = "test_rename_long_\(GetCurrentProcessId()).tmp"
            let handle = name.withCString(encodedAs: UTF16.self) {
                unsafe CreateFileW($0, DWORD(GENERIC_WRITE), 0, nil, DWORD(CREATE_ALWAYS), DWORD(FILE_ATTRIBUTE_NORMAL), nil)
            }
            try #require(unsafe handle != INVALID_HANDLE_VALUE)
            _ = unsafe CloseHandle(handle)
            defer { _ = name.withCString(encodedAs: UTF16.self) { unsafe DeleteFileW($0) } }

            let source = try Path(validating: name)
            let destination = try Path(validating: Swift.String(repeating: "a", count: 32_768))
            do throws(Microsoft.Windows32.Kernel.File.Rename.Error) {
                try Microsoft.Windows32.Kernel.File.Rename.atomic(from: source, to: destination, existing: .kept)
                Issue.record("The file was renamed")
            } catch {
                #expect(error.code == .win32(UInt32(ERROR_FILENAME_EXCED_RANGE)))
            }
        }
    }

#endif
