#if StandardLibraryExtensions && IO && os(Windows)
    internal import Error
    package import WinSDK

    extension Microsoft.Windows.`32`.Kernel.Socket.Overlapped {

        public enum Accept {}
    }

    extension Microsoft.Windows.`32`.Kernel.Socket.Overlapped.Accept {

        package static let address = DWORD(MemoryLayout<sockaddr_storage>.size + 16)

        public static let reserved = 2 * Int(address)

        public static func finish(
            _ socket: borrowing Microsoft.Windows.`32`.Kernel.Socket.Descriptor,
            listener: borrowing Microsoft.Windows.`32`.Kernel.Socket.Descriptor
        ) throws(Microsoft.Windows.`32`.Kernel.Socket.Error) {
            try finish(socket, listener: Microsoft.Windows.`32`.Kernel.Socket.Overlapped.Handle(listener))
        }

        public static func finish(
            _ socket: borrowing Microsoft.Windows.`32`.Kernel.Socket.Descriptor,
            listener: Microsoft.Windows.`32`.Kernel.Socket.Overlapped.Handle
        ) throws(Microsoft.Windows.`32`.Kernel.Socket.Error) {
            var listening = SOCKET(listener._rawValue)
            unsafe try Microsoft.Windows.`32`.Kernel.Socket.setOption(
                socket._rawValue,
                level: .socket,
                name: .updateAcceptContext,
                value: &listening,
                length: Int32(MemoryLayout<SOCKET>.size)
            )
        }
    }

#endif
