#if Kernel && os(Windows)
    import Error
    import WinSDK

    @safe
    struct Reserved: ~Copyable {
        let bytes: UnsafeMutableRawBufferPointer

        init(count: Int) throws {
            guard let base = unsafe VirtualAlloc(nil, SIZE_T(count), DWORD(MEM_RESERVE), DWORD(PAGE_NOACCESS)) else {
                throw Error::Error(code: .win32(GetLastError()))
            }
            unsafe bytes = UnsafeMutableRawBufferPointer(start: base, count: count)
        }

        deinit {
            _ = unsafe VirtualFree(bytes.baseAddress, 0, DWORD(MEM_RELEASE))
        }
    }
#endif
