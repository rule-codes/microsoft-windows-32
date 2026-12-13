#if StandardLibraryExtensions && IO && os(Windows)
    internal import Error
    public import Microsoft_Windows_32_Kernel_IO
    package import WinSDK

    extension Microsoft.Windows.`32`.Kernel.Socket {

        public enum Overlapped {}
    }

    extension Microsoft.Windows.`32`.Kernel.Socket.Overlapped {

        public static func create(
            family: Microsoft.Windows.`32`.Kernel.Socket.Family,
            type: Microsoft.Windows.`32`.Kernel.Socket.Kind,
            protocol: Microsoft.Windows.`32`.Kernel.Socket.`Protocol` = .default
        ) throws(Microsoft.Windows.`32`.Kernel.Socket.Error) -> Microsoft.Windows.`32`.Kernel.Socket.Descriptor {
            let socket = WinSDK.WSASocketW(
                family.rawValue,
                type.rawValue,
                `protocol`.rawValue,
                nil,
                0,
                DWORD(WSA_FLAG_OVERLAPPED)
            )
            guard socket != INVALID_SOCKET else {
                throw .platform(Error::Error(code: captureLastSocketError()))
            }
            return Microsoft.Windows.`32`.Kernel.Socket.Descriptor(_rawValue: UInt(socket))
        }

        public static func associate(
            _ socket: borrowing Microsoft.Windows.`32`.Kernel.Socket.Descriptor,
            port: borrowing Microsoft.Windows.`32`.Kernel.Descriptor,
            key: Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Key
        ) throws(Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Error) {
            try Microsoft.Windows.`32`.Kernel.IO.Completion.Port.associate(
                port._rawValue,
                handle: socket._rawValue,
                key: key
            )
        }

        public static func notify(
            _ socket: borrowing Microsoft.Windows.`32`.Kernel.Socket.Descriptor,
            skip modes: Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Notification
        ) throws(Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Error) {
            try Microsoft.Windows.`32`.Kernel.IO.Completion.Port.notify(socket._rawValue, skip: modes)
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Socket.Overlapped {

        @unsafe
        package static func raw(
            _ overlapped: UnsafeMutablePointer<Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Overlapped>
        ) -> UnsafeMutablePointer<OVERLAPPED> {
            unsafe UnsafeMutableRawPointer(overlapped).assumingMemoryBound(to: OVERLAPPED.self)
        }

        package static func result(
            success: Bool,
            bytes: DWORD
        ) throws(Microsoft.Windows.`32`.Kernel.Socket.Error) -> Result {
            if success {
                return .completed(bytes: bytes)
            }
            let code = WSAGetLastError()
            if code == Int32(ERROR_IO_PENDING) {
                return .pending
            }
            throw .platform(Error::Error(code: .win32(DWORD(code))))
        }
    }

#endif
