#if StandardLibraryExtensions && IO && os(Windows)
    internal import Error
    public import Microsoft_Windows_32_Kernel_IO
    internal import WinSDK

    extension Microsoft.Windows.`32`.Kernel.Socket.Overlapped {

        @unsafe
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the pointer is the Win32 call's own argument or result; this target is the system-call layer, and the layer above gives the safe forms.
        public static func send(
            _ socket: borrowing Microsoft.Windows.`32`.Kernel.Socket.Descriptor,
            from buffer: UnsafeRawBufferPointer,
            overlapped: UnsafeMutablePointer<Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Overlapped>,
            flags: Microsoft.Windows.`32`.Kernel.Socket.SendOptions = .none
        ) throws(Microsoft.Windows.`32`.Kernel.Socket.Error) -> Result {
            var slice = unsafe WSABUF(
                len: ULONG(buffer.count),
                buf: UnsafeMutableRawPointer(mutating: buffer.baseAddress)?.assumingMemoryBound(to: CHAR.self)
            )
            var bytes: DWORD = 0
            let status = unsafe WSASend(
                SOCKET(socket._rawValue),
                &slice,
                1,
                &bytes,
                DWORD(flags),
                raw(overlapped),
                nil
            )
            return try result(success: status == 0, bytes: bytes)
        }

        @unsafe
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the pointer is the Win32 call's own argument or result; this target is the system-call layer, and the layer above gives the safe forms.
        public static func send(
            _ socket: borrowing Microsoft.Windows.`32`.Kernel.Socket.Descriptor,
            from buffer: UnsafeRawBufferPointer,
            to address: Microsoft.Windows.`32`.Kernel.Socket.Address.Storage,
            overlapped: UnsafeMutablePointer<Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Overlapped>,
            flags: Microsoft.Windows.`32`.Kernel.Socket.SendOptions = .none
        ) throws(Microsoft.Windows.`32`.Kernel.Socket.Error) -> Result {
            let handle = SOCKET(socket._rawValue)
            var slice = unsafe WSABUF(
                len: ULONG(buffer.count),
                buf: UnsafeMutableRawPointer(mutating: buffer.baseAddress)?.assumingMemoryBound(to: CHAR.self)
            )
            var bytes: DWORD = 0
            let status = unsafe address.withUnsafeAddress { pointer, length in
                unsafe WSASendTo(
                    handle,
                    &slice,
                    1,
                    &bytes,
                    DWORD(flags),
                    pointer,
                    length,
                    raw(overlapped),
                    nil
                )
            }
            return try result(success: status == 0, bytes: bytes)
        }
    }

#endif
