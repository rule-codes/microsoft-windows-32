#if Terminal && os(Windows)
    import WinSDK
    import Testing

    import Microsoft_Windows_32_Kernel
    import Microsoft_Windows_32_Kernel_File

    enum Unattended: CaseIterable {
        case pipe
        case file
        case missing
        case notOpen
        case invalid

        func withHandle(_ body: (HANDLE?) throws -> Void) throws {
            switch self {
            case .pipe:
                let pipe = try Microsoft.Windows32.Kernel.Pipe.pipe()
                try unsafe body(HANDLE(bitPattern: pipe.write._rawValue))

            case .file:
                let path = "test_terminal_\(GetCurrentProcessId())_\(GetCurrentThreadId()).tmp"
                let file = path.withCString(encodedAs: UTF16.self) { name in
                    unsafe CreateFileW(
                        name,
                        DWORD(GENERIC_READ) | DWORD(GENERIC_WRITE),
                        0,
                        nil,
                        DWORD(CREATE_ALWAYS),
                        DWORD(FILE_ATTRIBUTE_TEMPORARY) | DWORD(FILE_FLAG_DELETE_ON_CLOSE),
                        nil
                    )
                }
                try #require(unsafe file != INVALID_HANDLE_VALUE)
                defer { _ = unsafe CloseHandle(file) }
                try unsafe body(file)

            case .missing: try body(nil)

            case .notOpen: try unsafe body(HANDLE(bitPattern: 0x7FFF_FFFC))

            case .invalid: try unsafe body(INVALID_HANDLE_VALUE)
            }
        }
    }

#endif
