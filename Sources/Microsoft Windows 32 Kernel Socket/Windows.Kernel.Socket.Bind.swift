#if StandardLibraryExtensions && os(Windows)
    internal import Error
    internal import WinSDK

    extension Microsoft.Windows.`32`.Kernel.Socket {

        package static func bind(
            _ socket: borrowing Microsoft.Windows.`32`.Kernel.Socket.Descriptor,
            address: UnsafePointer<sockaddr>,
            addressLength: Int32
        ) throws(Error) {
            unsafe try bind(socket._rawValue, address: address, addressLength: addressLength)
        }

        public static func bind(
            _ socket: borrowing Microsoft.Windows.`32`.Kernel.Socket.Descriptor,
            address: Microsoft.Windows.`32`.Kernel.Socket.Address.Storage
        ) throws(Error) {
            unsafe try address.withUnsafeAddress { pointer, length throws(Error) in
                unsafe try bind(socket._rawValue, address: pointer, addressLength: length)
            }
        }

        package static func bind(
            _ socket: UInt,
            address: UnsafePointer<sockaddr>,
            addressLength: Int32
        ) throws(Error) {
            let result = unsafe WinSDK.bind(SOCKET(socket), address, addressLength)
            guard result == 0 else {
                throw .platform(Error::Error(code: captureLastSocketError()))
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Socket {

        @inlinable
        // swift-linter:disable:next raw concept
        // REASON: A port number being byte-swapped for a sockaddr, a plain 16-bit value at the system-call boundary; looked at RFC_3986.URI.Port, a URI component from a package this one doesn't depend on.
        public static func htons(_ port: UInt16) -> UInt16 {
            port.bigEndian
        }

        @inlinable
        // swift-linter:disable:next raw concept
        // REASON: A port number being byte-swapped for a sockaddr, a plain 16-bit value at the system-call boundary; looked at RFC_3986.URI.Port, a URI component from a package this one doesn't depend on.
        public static func ntohs(_ port: UInt16) -> UInt16 {
            UInt16(bigEndian: port)
        }

        @inlinable
        public static func htonl(_ value: UInt32) -> UInt32 {
            value.bigEndian
        }

        @inlinable
        public static func ntohl(_ value: UInt32) -> UInt32 {
            UInt32(bigEndian: value)
        }
    }

#endif
