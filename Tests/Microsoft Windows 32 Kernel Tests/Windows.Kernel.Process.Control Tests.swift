#if File && os(Windows)
    import Error
    import Microsoft_Windows_32_Kernel
    import Microsoft_Windows_32_Kernel_Process
    import Testing
    import WinSDK

    @Suite
    struct `Windows.Kernel.Process.Control Tests` {
        typealias Process = Microsoft.Windows32.Kernel.Process

        static let refused = Process.Error.wait(.win32(DWORD(ERROR_INVALID_HANDLE)))

        @Test
        func `the invalid descriptor is no process, and never the calling one`() async {
            #expect(throws: Self.refused) { try Process.terminate(.invalid, code: 1) }
            #expect(throws: Self.refused) { try Process.wait(.invalid) }
            #expect(throws: Self.refused) { _ = try Process.wait(.invalid, milliseconds: 0) }
            #expect(throws: Self.refused) { _ = try Process.Exit.code(of: .invalid) }
            await #expect(throws: Self.refused) { _ = try await Process.exited(.invalid) }
        }
    }
#endif
