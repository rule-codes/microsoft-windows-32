#if StandardLibraryExtensions && os(Windows)
    public import IETF_RFC_768
    internal import WinSDK

    extension Microsoft.Windows32.Kernel.Socket.Address {

        public struct IPv6: Sendable, Equatable {

            internal var address: UInt128

            public var port: IETF.RFC.`768`.Port

            public var flowInfo: UInt32

            public var scopeId: UInt32

            internal init(address: UInt128, port: IETF.RFC.`768`.Port, flowInfo: UInt32 = 0, scopeId: UInt32 = 0) {
                self.address = address
                self.port = port
                self.flowInfo = flowInfo
                self.scopeId = scopeId
            }
        }
    }

    extension Microsoft.Windows32.Kernel.Socket.Address.IPv6 {

        public init(port: IETF.RFC.`768`.Port = 0) {
            self.init(address: 0, port: port)
        }

        public init(
            segments: (
                UInt16, UInt16, UInt16, UInt16,
                UInt16, UInt16, UInt16, UInt16
            ),
            port: IETF.RFC.`768`.Port = 0,
            flowInfo: UInt32 = 0,
            scopeId: UInt32 = 0
        ) {
            var address = UInt128(segments.0)
            address = address << 16 | UInt128(segments.1)
            address = address << 16 | UInt128(segments.2)
            address = address << 16 | UInt128(segments.3)
            address = address << 16 | UInt128(segments.4)
            address = address << 16 | UInt128(segments.5)
            address = address << 16 | UInt128(segments.6)
            address = address << 16 | UInt128(segments.7)
            self.init(address: address, port: port, flowInfo: flowInfo, scopeId: scopeId)
        }

        public var segments:
            (
                UInt16, UInt16, UInt16, UInt16,
                UInt16, UInt16, UInt16, UInt16
            )
        {
            (
                segment(0), segment(1), segment(2), segment(3),
                segment(4), segment(5), segment(6), segment(7)
            )
        }

        private func segment(_ index: Int) -> UInt16 {
            UInt16(truncatingIfNeeded: address >> (112 - 16 * index))
        }

        public static func any(port: IETF.RFC.`768`.Port) -> Self {
            Self(address: 0, port: port)
        }

        public static func loopback(port: IETF.RFC.`768`.Port) -> Self {
            Self(address: 1, port: port)
        }
    }

    // SOURCE: Microsoft Win32 API, ws2ipdef.h, SOCKADDR_IN6: the family, the port in network order, the flow, the address in network order and the scope, in 28 bytes.
    extension Microsoft.Windows32.Kernel.Socket.Address.IPv6 {

        public var storage: Microsoft.Windows32.Kernel.Socket.Address.Storage {
            var storage = Microsoft.Windows32.Kernel.Socket.Address.Storage()
            Swift.withUnsafeMutableBytes(of: &storage.value) { bytes in
                unsafe bytes.storeBytes(of: UInt16(truncatingIfNeeded: AF_INET6), toByteOffset: 0, as: UInt16.self)
                unsafe bytes.storeBytes(of: port.bigEndian, toByteOffset: 2, as: UInt16.self)
                unsafe bytes.storeBytes(of: flowInfo, toByteOffset: 4, as: UInt32.self)
                unsafe bytes.storeBytes(of: address.bigEndian, toByteOffset: 8, as: UInt128.self)
                unsafe bytes.storeBytes(of: scopeId, toByteOffset: 24, as: UInt32.self)
            }
            storage.length = 28
            return storage
        }
    }

    extension Microsoft.Windows32.Kernel.Socket.Address.Storage {

        public var ipv6: Microsoft.Windows32.Kernel.Socket.Address.IPv6? {
            guard family == .inet6, length >= 28 else { return nil }
            return Swift.withUnsafeBytes(of: value) { bytes in
                unsafe Microsoft.Windows32.Kernel.Socket.Address.IPv6(
                    address: UInt128(bigEndian: bytes.loadUnaligned(fromByteOffset: 8, as: UInt128.self)),
                    port: IETF.RFC.`768`.Port(bigEndian: bytes.load(fromByteOffset: 2, as: UInt16.self)),
                    flowInfo: bytes.load(fromByteOffset: 4, as: UInt32.self),
                    scopeId: bytes.load(fromByteOffset: 24, as: UInt32.self)
                )
            }
        }
    }
#endif
