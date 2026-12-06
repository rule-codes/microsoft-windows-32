#if IO && os(Windows)
    internal import WinSDK

    extension Windows.`32`.Kernel.IO.Completion.Port.Error.Code {

        public enum IO {}
    }

    extension Windows.`32`.Kernel.IO.Completion.Port.Error.Code.IO {

        public static let pending: UInt32 = UInt32(ERROR_IO_PENDING)
    }

#endif
