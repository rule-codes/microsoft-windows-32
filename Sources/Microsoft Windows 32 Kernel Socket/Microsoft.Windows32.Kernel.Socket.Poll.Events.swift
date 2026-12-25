#if StandardLibraryExtensions && os(Windows)
    internal import Error
    internal import WinSDK

    extension Microsoft.Windows32.Kernel.Socket.Poll {

        // SOURCE: Microsoft Win32 API, winsock2.h, WSAPOLLFD
        public struct Events: OptionSet, Sendable {
            public let rawValue: Int16

            public init(rawValue: Int16) {
                self.rawValue = rawValue
            }
        }
    }

    extension Microsoft.Windows32.Kernel.Socket.Poll.Events {

        public static let readable = Self(rawValue: 0x0100)

        public static let writable = Self(rawValue: 0x0010)

        public static let failed = Self(rawValue: 0x0001)

        public static let ended = Self(rawValue: 0x0002)

        public static let invalid = Self(rawValue: 0x0004)
    }

    extension Int16 {

        package init(_ events: Microsoft.Windows32.Kernel.Socket.Poll.Events) {
            self = events.flags
        }
    }

    extension Microsoft.Windows32.Kernel.Socket.Poll.Events {

        package var flags: Int16 { rawValue }
    }
#endif
