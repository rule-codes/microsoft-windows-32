#if IO && os(Windows)
    internal import WinSDK

    extension Microsoft.Windows32.Kernel.IO.Completion.Port.Error.Code {

        public enum Wait {}
    }

    extension Microsoft.Windows32.Kernel.IO.Completion.Port.Error.Code.Wait {

        public static let timeout: UInt32 = UInt32(bitPattern: WAIT_TIMEOUT)

        public static let infinite: UInt32 = INFINITE
    }

#endif
