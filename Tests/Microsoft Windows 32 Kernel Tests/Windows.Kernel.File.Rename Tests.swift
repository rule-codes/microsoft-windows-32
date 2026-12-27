#if File && os(Windows)
    import WinSDK
    import Error
    import Path
    import Testing

    import Microsoft_Windows_32_Kernel
    import Microsoft_Windows_32_Kernel_File

    @Suite struct `Windows.Kernel.File.Rename Tests` {

        @Test(.timeLimit(.minutes(2)))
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
