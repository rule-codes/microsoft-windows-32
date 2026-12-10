#if StandardLibraryExtensions && os(Windows)
    internal import Error
    internal import WinSDK

    extension Microsoft.Windows.`32`.Kernel.Socket {

        public static func listen(
            _ socket: borrowing Microsoft.Windows.`32`.Kernel.Socket.Descriptor,
            backlog: Microsoft.Windows.`32`.Kernel.Socket.Backlog
        ) throws(Error) {
            try listen(socket._rawValue, backlog: backlog)
        }

        package static func listen(
            _ socket: UInt,
            backlog: Microsoft.Windows.`32`.Kernel.Socket.Backlog
        ) throws(Error) {
            let result = WinSDK.listen(SOCKET(socket), backlog.rawValue)
            guard result == 0 else {
                throw .platform(Error::Error(code: captureLastSocketError()))
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Socket.Backlog {

        public static var max: Microsoft.Windows.`32`.Kernel.Socket.Backlog {
            Microsoft.Windows.`32`.Kernel.Socket.Backlog(rawValue: SOMAXCONN)
        }
    }

#endif
