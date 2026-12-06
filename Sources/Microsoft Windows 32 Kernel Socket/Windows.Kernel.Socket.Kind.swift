#if StandardLibraryExtensions && os(Windows)
    internal import WinSDK

    extension Microsoft.Windows.`32`.Kernel.Socket {

        public struct Kind: RawRepresentable, Sendable, Equatable {
            public let rawValue: Int32

            public init(rawValue: Int32) {
                self.rawValue = rawValue
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Socket.Kind {

        public static let stream = Self(rawValue: SOCK_STREAM)

        public static let datagram = Self(rawValue: SOCK_DGRAM)

        public static let raw = Self(rawValue: SOCK_RAW)
    }

#endif
