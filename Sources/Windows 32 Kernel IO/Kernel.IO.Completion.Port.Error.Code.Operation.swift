#if IO && os(Windows)
    internal import WinSDK

    extension Windows.`32`.Kernel.IO.Completion.Port.Error.Code {

        public enum Operation {}
    }

    extension Windows.`32`.Kernel.IO.Completion.Port.Error.Code.Operation {

        public static let aborted: UInt32 = UInt32(ERROR_OPERATION_ABORTED)
    }

#endif
