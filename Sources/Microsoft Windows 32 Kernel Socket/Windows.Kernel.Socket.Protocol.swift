#if StandardLibraryExtensions && os(Windows)
    internal import WinSDK

    extension Microsoft.Windows.`32`.Kernel.Socket {

        public struct `Protocol`: RawRepresentable, Sendable, Equatable {
            public let rawValue: Int32

            public init(rawValue: Int32) {
                self.rawValue = rawValue
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Socket.`Protocol` {

        public static let tcp = Self(rawValue: IPPROTO_TCP.rawValue)

        public static let udp = Self(rawValue: IPPROTO_UDP.rawValue)

        public static let `default` = Self(rawValue: 0)
    }

#endif
