#if Kernel && os(Windows)
    internal import WinSDK

    extension Error::Error.Code {

        public enum Handle {}
    }

    extension Error::Error.Code.Handle {

        public static let invalid: UInt32 = UInt32(ERROR_INVALID_HANDLE)
    }

#endif
