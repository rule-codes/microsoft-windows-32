#if Kernel && os(Windows)
    import WinSDK
    import Testing

    @safe
    struct Reserved: ~Copyable {
        let bytes: UnsafeMutableRawBufferPointer

        init(count: Int) throws {
            let base = unsafe VirtualAlloc(nil, SIZE_T(count), DWORD(MEM_RESERVE), DWORD(PAGE_NOACCESS))
            unsafe bytes = UnsafeMutableRawBufferPointer(start: try #require(unsafe base), count: count)
        }

        deinit {
            _ = unsafe VirtualFree(bytes.baseAddress, 0, DWORD(MEM_RELEASE))
        }
    }
#endif
