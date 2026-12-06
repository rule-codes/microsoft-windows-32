#if Kernel && os(Windows)
    internal import WinSDK

    extension Error::Error.Code {

        public enum Access {}
    }

    extension Error::Error.Code.Access {

        public static let denied: UInt32 = UInt32(ERROR_ACCESS_DENIED)

        public static let sharingViolation: UInt32 = UInt32(ERROR_SHARING_VIOLATION)

        public static let lockViolation: UInt32 = UInt32(ERROR_LOCK_VIOLATION)
    }

#endif
