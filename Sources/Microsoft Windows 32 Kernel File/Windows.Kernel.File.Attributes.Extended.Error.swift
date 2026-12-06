#if File && os(Windows)
    internal import WinSDK

    extension Microsoft.Windows.`32`.Kernel.File.Attributes.Extended {

        public struct Error: Swift::Error, Sendable {
            public let code: Error::Error.Code

            public init(code: Error::Error.Code) {
                self.code = code
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.File.Attributes.Extended.Error {

        public static let notFound = Self(code: .win32(UInt32(ERROR_NOT_FOUND)))

        public static let noSpace = Self(code: .win32(UInt32(ERROR_DISK_FULL)))

        public static let permissionDenied = Self(code: .win32(UInt32(ERROR_ACCESS_DENIED)))

        @usableFromInline
        internal static func current() -> Self {
            Self(code: Error::Error.captureLastError())
        }
    }

#endif
