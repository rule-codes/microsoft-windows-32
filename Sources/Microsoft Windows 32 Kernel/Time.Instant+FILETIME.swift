#if Kernel && os(Windows)
    package import Time
    package import WinSDK

    extension Time::Time.Instant {

        package init(_from ft: FILETIME) {
            let intervals = (UInt64(ft.dwHighDateTime) << 32) | UInt64(ft.dwLowDateTime)

            self.init(
                _unchecked: (),
                secondsSinceUnixEpoch: Int64(intervals / 10_000_000) - 11_644_473_600,
                nanosecondFraction: Int32(intervals % 10_000_000) * 100
            )
        }
    }
#endif
