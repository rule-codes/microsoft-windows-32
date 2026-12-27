#if File && os(Windows)
    import WinSDK

    @safe struct Room: ~Copyable {

        static let count = 4_294_967_296 + 1

        let bytes: UnsafeMutableRawBufferPointer

        init?(committed: Bool, count: Int = Self.count) {
            let kind = committed ? DWORD(MEM_RESERVE) | DWORD(MEM_COMMIT) : DWORD(MEM_RESERVE)
            guard let base = unsafe VirtualAlloc(nil, SIZE_T(count), kind, DWORD(PAGE_READWRITE)) else { return nil }
            unsafe self.bytes = UnsafeMutableRawBufferPointer(start: base, count: count)
        }

        deinit {
            _ = unsafe VirtualFree(bytes.baseAddress, 0, DWORD(MEM_RELEASE))
        }
    }

#endif
