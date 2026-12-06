#if IO && os(Windows)
    internal import WinSDK

    extension Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Error.Code {

        public enum Operation {}
    }

    extension Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Error.Code.Operation {

        public static let aborted: UInt32 = UInt32(ERROR_OPERATION_ABORTED)
    }

#endif
