#if StandardLibraryExtensions && os(Windows)
    internal import WinSDK

    extension Microsoft.Windows.`32`.Kernel.Socket {

        public struct OptionName: RawRepresentable, Sendable, Equatable {
            public let rawValue: Int32

            public init(rawValue: Int32) {
                self.rawValue = rawValue
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Socket.OptionName {

        public static let reuseAddr = Self(rawValue: SO_REUSEADDR)

        public static let keepAlive = Self(rawValue: SO_KEEPALIVE)

        public static let receiveBuffer = Self(rawValue: SO_RCVBUF)

        public static let sendBuffer = Self(rawValue: SO_SNDBUF)

        public static let receiveTimeout = Self(rawValue: SO_RCVTIMEO)

        public static let sendTimeout = Self(rawValue: SO_SNDTIMEO)

        public static let linger = Self(rawValue: SO_LINGER)

        package static let error = Self(rawValue: SO_ERROR)

        public static let type = Self(rawValue: SO_TYPE)

        public static let broadcast = Self(rawValue: SO_BROADCAST)

        public static let oobInline = Self(rawValue: SO_OOBINLINE)

        public static let tcpNoDelay = Self(rawValue: TCP_NODELAY)

        public static let ipv6Only = Self(rawValue: IPV6_V6ONLY)

        package static let updateAcceptContext = Self(rawValue: 0x700B)

        package static let updateConnectContext = Self(rawValue: 0x7010)
    }

#endif
