#if Clock && os(Windows)
    package import WinSDK
    internal import Microsoft_Windows_32_Kernel_Clock

    extension Time::Time.Instant {

        package static func systemTime() -> FILETIME {
            var fileTime = FILETIME()
            unsafe GetSystemTimePreciseAsFileTime(&fileTime)
            return fileTime
        }

        package static func systemTimeRaw() -> UInt64 {
            var fileTime = FILETIME()
            unsafe GetSystemTimePreciseAsFileTime(&fileTime)
            return UInt64(fileTime.dwHighDateTime) << 32 | UInt64(fileTime.dwLowDateTime)
        }

        public static func realtime() -> Time::Time.Instant {

            let windowsEpochDiff: UInt64 = 116_444_736_000_000_000
            let intervals = systemTimeRaw()
            let sinceUnix = intervals - windowsEpochDiff
            return Time::Time.Instant(
                _unchecked: (),
                secondsSinceUnixEpoch: Int64(sinceUnix / 10_000_000),
                nanosecondFraction: Int32(sinceUnix % 10_000_000) * 100
            )
        }
    }

#endif
