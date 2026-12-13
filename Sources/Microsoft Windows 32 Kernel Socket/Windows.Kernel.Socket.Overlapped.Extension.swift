#if StandardLibraryExtensions && IO && os(Windows)
    internal import Error
    public import Microsoft_Windows_32_Kernel_IO
    internal import WinSDK

    extension Microsoft.Windows.`32`.Kernel.Socket.Overlapped {

        @safe
        // swift-linter:disable:next unchecked sendable without reason
        // REASON: it holds only C function pointers into the provider's library, which stay valid and do not change while Winsock is started.
        public struct Extension: @unchecked Sendable {

            internal let acceptEx: AcceptEx

            internal let sockaddrs: Addresses

            internal let connectEx: ConnectEx
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Socket.Overlapped.Extension {

        internal typealias AcceptEx =
            @convention(c) (
                SOCKET,
                SOCKET,
                UnsafeMutableRawPointer?,
                DWORD,
                DWORD,
                DWORD,
                UnsafeMutableRawPointer?,
                UnsafeMutableRawPointer?
            ) -> Int32

        internal typealias Addresses =
            @convention(c) (
                UnsafeMutableRawPointer?,
                DWORD,
                DWORD,
                DWORD,
                UnsafeMutableRawPointer?,
                UnsafeMutableRawPointer?,
                UnsafeMutableRawPointer?,
                UnsafeMutableRawPointer?
            ) -> Void

        internal typealias ConnectEx =
            @convention(c) (
                SOCKET,
                UnsafeRawPointer?,
                Int32,
                UnsafeMutableRawPointer?,
                DWORD,
                UnsafeMutableRawPointer?,
                UnsafeMutableRawPointer?
            ) -> Int32
    }

    extension Microsoft.Windows.`32`.Kernel.Socket.Overlapped.Extension {

        public static func load(
            _ socket: borrowing Microsoft.Windows.`32`.Kernel.Socket.Descriptor
        ) throws(Microsoft.Windows.`32`.Kernel.Socket.Error) -> Self {
            let raw = socket._rawValue
            let accept = try unsafe function(
                raw,
                guid: GUID(
                    Data1: 0xB536_7DF1,
                    Data2: 0xCBAC,
                    Data3: 0x11CF,
                    Data4: (0x95, 0xCA, 0x00, 0x80, 0x5F, 0x48, 0xA1, 0x92)
                )
            )
            let addresses = try unsafe function(
                raw,
                guid: GUID(
                    Data1: 0xB536_7DF2,
                    Data2: 0xCBAC,
                    Data3: 0x11CF,
                    Data4: (0x95, 0xCA, 0x00, 0x80, 0x5F, 0x48, 0xA1, 0x92)
                )
            )
            let connect = try unsafe function(
                raw,
                guid: GUID(
                    Data1: 0x25A2_07B9,
                    Data2: 0xDDF3,
                    Data3: 0x4660,
                    Data4: (0x8E, 0xE9, 0x76, 0xE5, 0x8C, 0x74, 0x06, 0x3E)
                )
            )
            return unsafe Self(
                acceptEx: unsafeBitCast(accept, to: AcceptEx.self),
                sockaddrs: unsafeBitCast(addresses, to: Addresses.self),
                connectEx: unsafeBitCast(connect, to: ConnectEx.self)
            )
        }

        private static func function(
            _ socket: UInt,
            guid: GUID
        ) throws(Microsoft.Windows.`32`.Kernel.Socket.Error) -> UnsafeMutableRawPointer {
            var identifier = guid
            var pointer: UnsafeMutableRawPointer? = nil
            var bytes: DWORD = 0
            let result = unsafe WSAIoctl(
                SOCKET(socket),
                0xC800_0006,
                &identifier,
                DWORD(MemoryLayout<GUID>.size),
                &pointer,
                DWORD(MemoryLayout<UnsafeMutableRawPointer?>.size),
                &bytes,
                nil,
                nil
            )
            guard result == 0 else {
                throw .platform(Error::Error(code: captureLastSocketError()))
            }
            guard let pointer = unsafe pointer else {
                throw .platform(Error::Error(code: .win32(DWORD(WSAEOPNOTSUPP))))
            }
            return unsafe pointer
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Socket.Overlapped.Extension {

        @unsafe
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the pointer is the Win32 call's own argument or result; this target is the system-call layer, and the layer above gives the safe forms.
        public func accept(
            _ listener: borrowing Microsoft.Windows.`32`.Kernel.Socket.Descriptor,
            _ socket: borrowing Microsoft.Windows.`32`.Kernel.Socket.Descriptor,
            into buffer: UnsafeMutableRawBufferPointer,
            overlapped: UnsafeMutablePointer<Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Overlapped>
        ) throws(Microsoft.Windows.`32`.Kernel.Socket.Error) -> Microsoft.Windows.`32`.Kernel.Socket.Overlapped.Result {
            let address = Microsoft.Windows.`32`.Kernel.Socket.Overlapped.Accept.address
            precondition(
                buffer.count >= Microsoft.Windows.`32`.Kernel.Socket.Overlapped.Accept.reserved,
                "an accept buffer holds at least Accept.reserved bytes"
            )
            var bytes: DWORD = 0
            let success = unsafe acceptEx(
                SOCKET(listener._rawValue),
                SOCKET(socket._rawValue),
                buffer.baseAddress,
                DWORD(buffer.count - Microsoft.Windows.`32`.Kernel.Socket.Overlapped.Accept.reserved),
                address,
                address,
                &bytes,
                UnsafeMutableRawPointer(overlapped)
            )
            return try Microsoft.Windows.`32`.Kernel.Socket.Overlapped.result(success: success != 0, bytes: bytes)
        }

        @unsafe
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the pointer is the Win32 call's own argument or result; this target is the system-call layer, and the layer above gives the safe forms.
        public func addresses(
            in buffer: UnsafeMutableRawBufferPointer
        ) -> (
            local: Microsoft.Windows.`32`.Kernel.Socket.Address.Storage,
            remote: Microsoft.Windows.`32`.Kernel.Socket.Address.Storage
        ) {
            let address = Microsoft.Windows.`32`.Kernel.Socket.Overlapped.Accept.address
            var local: UnsafeMutablePointer<sockaddr>? = nil
            var localLength: Int32 = 0
            var remote: UnsafeMutablePointer<sockaddr>? = nil
            var remoteLength: Int32 = 0
            unsafe sockaddrs(
                buffer.baseAddress,
                DWORD(max(0, buffer.count - Microsoft.Windows.`32`.Kernel.Socket.Overlapped.Accept.reserved)),
                address,
                address,
                &local,
                &localLength,
                &remote,
                &remoteLength
            )
            return unsafe (
                local: Microsoft.Windows.`32`.Kernel.Socket.Address.Storage(copying: local, length: localLength),
                remote: Microsoft.Windows.`32`.Kernel.Socket.Address.Storage(copying: remote, length: remoteLength)
            )
        }

        @unsafe
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the pointer is the Win32 call's own argument or result; this target is the system-call layer, and the layer above gives the safe forms.
        public func connect(
            _ socket: borrowing Microsoft.Windows.`32`.Kernel.Socket.Descriptor,
            to address: Microsoft.Windows.`32`.Kernel.Socket.Address.Storage,
            overlapped: UnsafeMutablePointer<Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Overlapped>
        ) throws(Microsoft.Windows.`32`.Kernel.Socket.Error) -> Microsoft.Windows.`32`.Kernel.Socket.Overlapped.Result {
            let raw = SOCKET(socket._rawValue)
            let connectEx = unsafe self.connectEx
            var bytes: DWORD = 0
            let success = unsafe address.withUnsafeAddress { pointer, length in
                unsafe connectEx(
                    raw,
                    UnsafeRawPointer(pointer),
                    length,
                    nil,
                    0,
                    &bytes,
                    UnsafeMutableRawPointer(overlapped)
                )
            }
            return try Microsoft.Windows.`32`.Kernel.Socket.Overlapped.result(success: success != 0, bytes: bytes)
        }
    }

#endif
