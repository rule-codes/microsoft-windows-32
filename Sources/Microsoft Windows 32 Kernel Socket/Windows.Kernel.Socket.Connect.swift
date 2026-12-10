#if StandardLibraryExtensions && os(Windows)
    internal import Error
    internal import WinSDK

    extension Microsoft.Windows.`32`.Kernel.Socket {

        @frozen public enum Connect: Sendable {}

        package static func connect(
            _ socket: borrowing Microsoft.Windows.`32`.Kernel.Socket.Descriptor,
            address: UnsafePointer<sockaddr>,
            addressLength: Int32
        ) throws(Error) {
            unsafe try connect(socket._rawValue, address: address, addressLength: addressLength)
        }

        package static func connect(
            _ socket: UInt,
            address: UnsafePointer<sockaddr>,
            addressLength: Int32
        ) throws(Error) {
            let result = unsafe WinSDK.connect(SOCKET(socket), address, addressLength)
            guard result == 0 else {
                throw .platform(Error::Error(code: captureLastSocketError()))
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Socket.Connect {

        public static func start(
            _ socket: borrowing Microsoft.Windows.`32`.Kernel.Socket.Descriptor,
            address: Microsoft.Windows.`32`.Kernel.Socket.Address.Storage
        ) throws(Microsoft.Windows.`32`.Kernel.Socket.Error) -> Start {
            do throws(Microsoft.Windows.`32`.Kernel.Socket.Error) {
                unsafe try address.withUnsafeAddress { pointer, length throws(Microsoft.Windows.`32`.Kernel.Socket.Error) in
                    unsafe try Microsoft.Windows.`32`.Kernel.Socket.connect(
                        socket._rawValue,
                        address: pointer,
                        addressLength: length
                    )
                }
                return .connected
            } catch  where error.disposition == .wouldBlock || error.disposition == .pending {
                return .pending
            }
        }

        public static func finish(
            _ socket: borrowing Microsoft.Windows.`32`.Kernel.Socket.Descriptor
        ) throws(Microsoft.Windows.`32`.Kernel.Socket.Error) {
            let error = try Microsoft.Windows.`32`.Kernel.Socket.getError(socket)
            guard error == 0 else {
                throw Microsoft.Windows.`32`.Kernel.Socket.Error(
                    code: .win32(DWORD(UInt32(bitPattern: error)))
                )
            }
        }
    }

#endif
