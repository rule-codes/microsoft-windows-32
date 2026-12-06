#if File && os(Windows)
    internal import WinSDK

    extension Microsoft.Windows.`32`.Kernel.File.Rename {

        public struct Error: Swift.Error, Sendable {
            public let code: Error::Error.Code

            public init(code: Error::Error.Code) {
                self.code = code
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.File.Rename.Error {

        public static let destinationExists = Self(
            code: .win32(UInt32(ERROR_ALREADY_EXISTS))
        )

        public static let permissionDenied = Self(
            code: .win32(UInt32(ERROR_ACCESS_DENIED))
        )

        public static let sharingViolation = Self(
            code: .win32(UInt32(ERROR_SHARING_VIOLATION))
        )

        public static let notSupported = Self(code: .win32(0x32))

        @usableFromInline
        internal static func current() -> Self {
            Self(code: Error::Error.captureLastError())
        }

        public var isTransient: Bool {
            guard let win32 = code.win32 else { return false }
            switch win32 {
            case UInt32(ERROR_ACCESS_DENIED),
                UInt32(ERROR_SHARING_VIOLATION),
                UInt32(ERROR_LOCK_VIOLATION):
                return true

            default:
                return false
            }
        }

        public var isDestinationExists: Bool {
            guard let win32 = code.win32 else { return false }
            switch win32 {
            case UInt32(ERROR_FILE_EXISTS),
                UInt32(ERROR_ALREADY_EXISTS):
                return true

            default:
                return false
            }
        }
    }

#endif
