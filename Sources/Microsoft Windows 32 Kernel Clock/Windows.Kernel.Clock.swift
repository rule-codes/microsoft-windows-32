#if Clock && os(Windows)
    public import WinSDK

    extension Clock.Continuous {

        @inlinable
        public static var now: Clock.Continuous.Instant {
            var counter = LARGE_INTEGER()
            var frequency = LARGE_INTEGER()
            unsafe QueryPerformanceCounter(&counter)
            unsafe QueryPerformanceFrequency(&frequency)

            let counterValue = unsafe UInt64(bitPattern: counter.QuadPart)
            let frequencyValue = unsafe UInt64(bitPattern: frequency.QuadPart)

            let seconds = counterValue / frequencyValue
            let remainder = counterValue % frequencyValue

            let ns = seconds * 1_000_000_000 + (remainder * 1_000_000_000) / frequencyValue
            return Clock.Continuous.Instant(offset: .nanoseconds(ns))
        }
    }

    extension Clock.Suspending {

        @inlinable
        public static var now: Clock.Suspending.Instant {
            var unbiasedTime: ULONGLONG = 0
            unsafe QueryUnbiasedInterruptTime(&unbiasedTime)

            let ns = UInt64(unbiasedTime) * 100
            return Clock.Suspending.Instant(offset: .nanoseconds(ns))
        }
    }

#endif
