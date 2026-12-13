#if StandardLibraryExtensions && IO && os(Windows)
    internal import Error
    public import Microsoft_Windows_32_Kernel_IO
    internal import WinSDK

    extension Microsoft.Windows.`32`.Kernel.Socket.Overlapped {

        @unsafe
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the pointer is the Win32 call's own argument or result; this target is the system-call layer, and the layer above gives the safe forms.
        public static func receive(
            _ socket: borrowing Microsoft.Windows.`32`.Kernel.Socket.Descriptor,
            into buffer: UnsafeMutableRawBufferPointer,
            overlapped: UnsafeMutablePointer<Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Overlapped>,
            flags: Microsoft.Windows.`32`.Kernel.Socket.ReceiveOptions = .none
        ) throws(Microsoft.Windows.`32`.Kernel.Socket.Error) -> Result {
            var slice = unsafe WSABUF(
                len: ULONG(buffer.count),
                buf: buffer.baseAddress?.assumingMemoryBound(to: CHAR.self)
            )
            var bytes: DWORD = 0
            var options = DWORD(flags)
            let status = unsafe WSARecv(
                SOCKET(socket._rawValue),
                &slice,
                1,
                &bytes,
                &options,
                raw(overlapped),
                nil
            )
            return try result(success: status == 0, bytes: bytes)
        }

        @unsafe
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the pointer is the Win32 call's own argument or result; this target is the system-call layer, and the layer above gives the safe forms.
        public static func receive(
            _ socket: borrowing Microsoft.Windows.`32`.Kernel.Socket.Descriptor,
            into buffer: UnsafeMutableRawBufferPointer,
            from address: UnsafeMutablePointer<Microsoft.Windows.`32`.Kernel.Socket.Address.Storage>,
            overlapped: UnsafeMutablePointer<Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Overlapped>,
            flags: Microsoft.Windows.`32`.Kernel.Socket.ReceiveOptions = .none
        ) throws(Microsoft.Windows.`32`.Kernel.Socket.Error) -> Result {
            typealias Storage = Microsoft.Windows.`32`.Kernel.Socket.Address.Storage
            unsafe address.pointee = Storage()
            let base = UnsafeMutableRawPointer(address)
            guard
                let value = MemoryLayout<Storage>.offset(of: \Storage.value),
                let size = MemoryLayout<Storage>.offset(of: \Storage.length)
            else {
                preconditionFailure("a stored property of Address.Storage has an offset")
            }
            let from = unsafe (base + value).assumingMemoryBound(to: sockaddr.self)
            let length = unsafe (base + size).assumingMemoryBound(to: Int32.self)
            var slice = unsafe WSABUF(
                len: ULONG(buffer.count),
                buf: buffer.baseAddress?.assumingMemoryBound(to: CHAR.self)
            )
            var bytes: DWORD = 0
            var options = DWORD(flags)
            let status = unsafe WSARecvFrom(
                SOCKET(socket._rawValue),
                &slice,
                1,
                &bytes,
                &options,
                from,
                length,
                raw(overlapped),
                nil
            )
            return try result(success: status == 0, bytes: bytes)
        }
    }

#endif
