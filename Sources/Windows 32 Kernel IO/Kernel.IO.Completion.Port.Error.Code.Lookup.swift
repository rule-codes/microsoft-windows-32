#if IO && os(Windows)
    internal import WinSDK

    extension Windows.`32`.Kernel.IO.Completion.Port.Error.Code {

        public enum Lookup {}
    }

    extension Windows.`32`.Kernel.IO.Completion.Port.Error.Code.Lookup {

        public static let notFound: UInt32 = UInt32(ERROR_NOT_FOUND)
    }

#endif
