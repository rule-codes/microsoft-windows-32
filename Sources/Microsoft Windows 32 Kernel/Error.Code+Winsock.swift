#if Kernel && os(Windows)

    extension Error::Error.Code {

        @inlinable
        public static var WSAEINVAL: Error::Error.Code { .win32(10022) }

        @inlinable
        public static var WSAEMFILE: Error::Error.Code { .win32(10024) }

        @inlinable
        public static var WSAEWOULDBLOCK: Error::Error.Code { .win32(10035) }

        @inlinable
        public static var WSAEMSGSIZE: Error::Error.Code { .win32(10040) }

        @inlinable
        public static var WSAEADDRINUSE: Error::Error.Code { .win32(10048) }

        @inlinable
        public static var WSAENETUNREACH: Error::Error.Code { .win32(10051) }

        @inlinable
        public static var WSAECONNABORTED: Error::Error.Code { .win32(10053) }

        @inlinable
        public static var WSAECONNRESET: Error::Error.Code { .win32(10054) }

        @inlinable
        public static var WSAENOBUFS: Error::Error.Code { .win32(10055) }

        @inlinable
        public static var WSAENOTCONN: Error::Error.Code { .win32(10057) }

        @inlinable
        public static var WSAESHUTDOWN: Error::Error.Code { .win32(10058) }

        @inlinable
        public static var WSAETIMEDOUT: Error::Error.Code { .win32(10060) }

        @inlinable
        public static var WSAECONNREFUSED: Error::Error.Code { .win32(10061) }

        @inlinable
        public static var WSAEHOSTUNREACH: Error::Error.Code { .win32(10065) }
    }

    extension Error::Error.Code {

        // SOURCE: Microsoft Win32 API, winerror.h; WSAGetOverlappedResult gives the Winsock code, a dequeued completion the system's.
        public var winsock: Error::Error.Code {
            switch self {
            case .win32(64): .WSAECONNRESET
            case .win32(121): .WSAETIMEDOUT
            case .win32(234): .WSAEMSGSIZE
            case .win32(1225): .WSAECONNREFUSED
            case .win32(1227): .WSAEADDRINUSE
            case .win32(1231): .WSAENETUNREACH
            case .win32(1232): .WSAEHOSTUNREACH
            case .win32(1234): .WSAECONNRESET
            case .win32(1236): .WSAECONNABORTED
            default: self
            }
        }
    }
#endif
