#if StandardLibraryExtensions && IO && os(Windows)
    internal import Error
    public import Microsoft_Windows_32_Kernel_IO
    package import WinSDK

    extension Microsoft.Windows32.Kernel.Socket {

        public enum Overlapped {}
    }

    extension Microsoft.Windows32.Kernel.Socket.Overlapped {

        public static func create(
            family: Microsoft.Windows32.Kernel.Socket.Family,
            type: Microsoft.Windows32.Kernel.Socket.Kind,
            protocol: Microsoft.Windows32.Kernel.Socket.`Protocol` = .default
        ) throws(Microsoft.Windows32.Kernel.Socket.Error) -> Microsoft.Windows32.Kernel.Socket.Descriptor {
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
            return Microsoft.Windows32.Kernel.Socket.Descriptor(_rawValue: UInt(socket))
        }

        public static func associate(
            _ socket: borrowing Microsoft.Windows32.Kernel.Socket.Descriptor,
            port: borrowing Microsoft.Windows32.Kernel.Descriptor,
            key: Microsoft.Windows32.Kernel.IO.Completion.Port.Key
        ) throws(Microsoft.Windows32.Kernel.IO.Completion.Port.Error) {
            try Microsoft.Windows32.Kernel.IO.Completion.Port.associate(
                port._rawValue,
                handle: socket._rawValue,
                key: key
            )
        }

        public static func notify(
            _ socket: borrowing Microsoft.Windows32.Kernel.Socket.Descriptor,
            skip modes: Microsoft.Windows32.Kernel.IO.Completion.Port.Notification
        ) throws(Microsoft.Windows32.Kernel.IO.Completion.Port.Error) {
            try Microsoft.Windows32.Kernel.IO.Completion.Port.notify(socket._rawValue, skip: modes)
        }
    }

    extension Microsoft.Windows32.Kernel.Socket.Overlapped {

        @unsafe
        package static func raw(
            _ overlapped: UnsafeMutablePointer<Microsoft.Windows32.Kernel.IO.Completion.Port.Overlapped>
        ) -> UnsafeMutablePointer<OVERLAPPED> {
            unsafe UnsafeMutableRawPointer(overlapped).assumingMemoryBound(to: OVERLAPPED.self)
        }

        package static func result(
            success: Bool,
            bytes: DWORD
        ) throws(Microsoft.Windows32.Kernel.Socket.Error) -> Result {
            if success {
                return .completed(bytes: bytes)
            }
            let code = WSAGetLastError()
            if code == Int32(ERROR_IO_PENDING) {
                return .pending
            }
            throw .platform(Error::Error(code: .win32(DWORD(bitPattern: code))))
        }
    }

#endif
