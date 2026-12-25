#if StandardLibraryExtensions && os(Windows)
    public import IETF_RFC_768
    public import IETF_RFC_791
    internal import WinSDK

    extension Microsoft.Windows32.Kernel.Socket.Address {

        public struct IPv4: Sendable, Equatable {

            public var address: IETF.RFC.`791`.IPv4.Address

            public var port: IETF.RFC.`768`.Port

            public init(address: IETF.RFC.`791`.IPv4.Address = .any, port: IETF.RFC.`768`.Port = 0) {
                self.address = address
                self.port = port
            }
        }
    }

    extension Microsoft.Windows32.Kernel.Socket.Address.IPv4 {

        public static func any(port: IETF.RFC.`768`.Port) -> Self {
            Self(address: .any, port: port)
        }

        public static func loopback(port: IETF.RFC.`768`.Port) -> Self {
            Self(address: .loopback, port: port)
        }
    }

    // SOURCE: Microsoft Win32 API, ws2def.h, SOCKADDR_IN: the family, then the port and the address in network order, in 16 bytes.
    extension Microsoft.Windows32.Kernel.Socket.Address.IPv4 {

        public var storage: Microsoft.Windows32.Kernel.Socket.Address.Storage {
            var storage = Microsoft.Windows32.Kernel.Socket.Address.Storage()
            Swift.withUnsafeMutableBytes(of: &storage.value) { bytes in
                unsafe bytes.storeBytes(of: UInt16(truncatingIfNeeded: AF_INET), toByteOffset: 0, as: UInt16.self)
                unsafe bytes.storeBytes(of: port.bigEndian, toByteOffset: 2, as: UInt16.self)
                unsafe bytes.storeBytes(of: address.bigEndian, toByteOffset: 4, as: UInt32.self)
            }
            storage.length = 16
            return storage
        }
    }

    extension Microsoft.Windows32.Kernel.Socket.Address.Storage {

        public var ipv4: Microsoft.Windows32.Kernel.Socket.Address.IPv4? {
            guard family == .inet, length >= 16 else { return nil }
            return Swift.withUnsafeBytes(of: value) { bytes in
                unsafe Microsoft.Windows32.Kernel.Socket.Address.IPv4(
                    address: IETF.RFC.`791`.IPv4.Address(bigEndian: bytes.load(fromByteOffset: 4, as: UInt32.self)),
                    port: IETF.RFC.`768`.Port(bigEndian: bytes.load(fromByteOffset: 2, as: UInt16.self))
                )
            }
        }
    }
#endif
