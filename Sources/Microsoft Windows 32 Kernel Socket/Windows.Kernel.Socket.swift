#if StandardLibraryExtensions && os(Windows)
    public import Error
    public import WinSDK

    extension Microsoft.Windows.`32`.Kernel.Socket {

        public static func startup() throws(Error) {
            var wsaData = unsafe WSADATA()
            let result = unsafe WSAStartup(makeWord(2, 2), &wsaData)
            guard result == 0 else {
                throw .platform(
                    Error::Error(code: Error::Error.Code.win32(DWORD(result)))
                )
            }
        }

        @discardableResult
        public static func cleanup() -> Bool {
            WSACleanup() == 0
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Socket {

        @frozen public struct Family: RawRepresentable, Sendable, Equatable {
            public let rawValue: Int32

            public init(rawValue: Int32) {
                self.rawValue = rawValue
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Socket.Family {

        public static let inet = Self(rawValue: AF_INET)

        public static let inet6 = Self(rawValue: AF_INET6)

        public static let unix = Self(rawValue: AF_UNIX)

        public static let unspec = Self(rawValue: AF_UNSPEC)
    }

    extension Microsoft.Windows.`32`.Kernel.Socket {

        public static func create(
            family: Family,
            type: Kind,
            protocol: `Protocol` = .default
        ) throws(Error) -> Microsoft.Windows.`32`.Kernel.Socket.Descriptor {
            let sock = WinSDK.socket(family.rawValue, type.rawValue, `protocol`.rawValue)
            guard sock != INVALID_SOCKET else {
                throw .platform(Error::Error(code: captureLastSocketError()))
            }
            return Microsoft.Windows.`32`.Kernel.Socket.Descriptor(_rawValue: UInt(sock))
        }

        public static func close(_ socket: consuming Microsoft.Windows.`32`.Kernel.Socket.Descriptor) {

        }
    }

    @inlinable
    package func makeWord(_ low: UInt8, _ high: UInt8) -> WORD {
        WORD(low) | (WORD(high) << 8)
    }

    @usableFromInline
    internal func captureLastSocketError() -> Error::Error.Code {
        .win32(DWORD(WSAGetLastError()))
    }

#endif
