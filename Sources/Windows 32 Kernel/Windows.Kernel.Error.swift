#if Kernel && os(Windows)
    public import Error
    public import WinSDK

    extension Error::Error {

        @inlinable
        public static func captureLastError() -> Error::Error.Code {
            .win32(GetLastError())
        }
    }

    extension Error::Error.Code {

        public enum File {}
    }

    extension Error::Error.Code.File {

        public static let notFound: UInt32 = UInt32(ERROR_FILE_NOT_FOUND)

        public static let pathNotFound: UInt32 = UInt32(ERROR_PATH_NOT_FOUND)

        public static let exists: UInt32 = UInt32(ERROR_FILE_EXISTS)

        public static let alreadyExists: UInt32 = UInt32(ERROR_ALREADY_EXISTS)
    }

#endif
