#if IO && os(Windows)
    internal import WinSDK

    extension Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Error.Code {

        public enum Lookup {}
    }

    extension Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Error.Code.Lookup {

        public static let notFound: UInt32 = UInt32(ERROR_NOT_FOUND)
    }

#endif
