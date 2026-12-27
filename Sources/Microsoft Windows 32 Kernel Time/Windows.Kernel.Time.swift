#if Clock && os(Windows)
    package import WinSDK
    internal import Microsoft_Windows_32_Kernel_Clock

    extension Time::Time.Instant {

        package static func systemTime() -> FILETIME {
            var fileTime = FILETIME()
            unsafe GetSystemTimePreciseAsFileTime(&fileTime)
            return fileTime
        }

        public static func realtime() -> Time::Time.Instant {
            Time::Time.Instant(_from: systemTime())
        }
    }

#endif
