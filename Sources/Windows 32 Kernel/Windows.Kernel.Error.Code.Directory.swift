#if Kernel && os(Windows)
    internal import WinSDK

    extension Error::Error.Code {

        public enum Directory {}
    }

    extension Error::Error.Code.Directory {

        public static let notEmpty: UInt32 = UInt32(ERROR_DIR_NOT_EMPTY)

        public static let invalidName: UInt32 = UInt32(ERROR_DIRECTORY)
    }

#endif
