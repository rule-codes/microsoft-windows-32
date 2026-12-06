#if Kernel && os(Windows)
    internal import WinSDK

    extension Error::Error.Code {

        public enum IO {}
    }

    extension Error::Error.Code.IO {

        public static let pending: UInt32 = UInt32(ERROR_IO_PENDING)

        public static let handleEOF: UInt32 = UInt32(ERROR_HANDLE_EOF)

        public static let brokenPipe: UInt32 = UInt32(ERROR_BROKEN_PIPE)

        public static let noData: UInt32 = UInt32(ERROR_NO_DATA)
    }

#endif
