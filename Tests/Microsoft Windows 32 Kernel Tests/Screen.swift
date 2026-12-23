#if Terminal && os(Windows)
    import WinSDK
    import Testing

    enum Screen {

        static var isAvailable: Bool { GetConsoleCP() != 0 }

        static func withHandle(_ body: (HANDLE?) throws -> Void) throws {
            let screen = unsafe CreateConsoleScreenBuffer(
                DWORD(GENERIC_READ) | DWORD(GENERIC_WRITE),
                0,
                nil,
                DWORD(CONSOLE_TEXTMODE_BUFFER),
                nil
            )
            try #require(unsafe screen != INVALID_HANDLE_VALUE)
            defer { _ = unsafe CloseHandle(screen) }
            try unsafe body(screen)
        }
    }

#endif
