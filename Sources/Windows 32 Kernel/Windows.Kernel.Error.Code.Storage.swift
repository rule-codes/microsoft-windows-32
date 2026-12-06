#if Kernel && os(Windows)
    internal import WinSDK

    extension Error::Error.Code {

        public enum Storage {}
    }

    extension Error::Error.Code.Storage {

        public static let diskFull: UInt32 = UInt32(ERROR_DISK_FULL)

        public static let handleDiskFull: UInt32 = UInt32(ERROR_HANDLE_DISK_FULL)
    }

#endif
