#if Kernel && os(Windows)
    public import Error
    public import WinSDK

    extension Error::Error {

        @inlinable
        public static func captureLastError() -> Error::Error.Code {
            .win32(GetLastError())
        }
    }

#endif
