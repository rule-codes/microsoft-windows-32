#if Kernel && os(Windows)
    internal import WinSDK

    extension Error::Error.Code {

        public enum General {}
    }

    extension Error::Error.Code.General {

        public static let invalidParameter: UInt32 = UInt32(ERROR_INVALID_PARAMETER)

        public static let notEnoughMemory: UInt32 = UInt32(ERROR_NOT_ENOUGH_MEMORY)

        public static let success: UInt32 = UInt32(ERROR_SUCCESS)
    }

#endif
