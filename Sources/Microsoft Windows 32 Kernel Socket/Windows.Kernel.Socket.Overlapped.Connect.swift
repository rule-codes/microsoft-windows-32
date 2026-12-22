#if StandardLibraryExtensions && IO && os(Windows)
    internal import Error
    internal import WinSDK

    extension Microsoft.Windows32.Kernel.Socket.Overlapped {

        public enum Connect {}
    }

    extension Microsoft.Windows32.Kernel.Socket.Overlapped.Connect {

        public static func finish(
            _ socket: borrowing Microsoft.Windows32.Kernel.Socket.Descriptor
        ) throws(Microsoft.Windows32.Kernel.Socket.Error) {
            try finish(Microsoft.Windows32.Kernel.Socket.Overlapped.Handle(socket))
        }

        public static func finish(
            _ socket: Microsoft.Windows32.Kernel.Socket.Overlapped.Handle
        ) throws(Microsoft.Windows32.Kernel.Socket.Error) {
            let result = WinSDK.setsockopt(
                SOCKET(socket._rawValue),
                SOL_SOCKET,
                Microsoft.Windows32.Kernel.Socket.OptionName.updateConnectContext.rawValue,
                nil,
                0
            )
            guard result == 0 else {
                throw .platform(Error::Error(code: captureLastSocketError()))
            }
        }
    }

#endif
