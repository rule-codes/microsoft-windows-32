#if Kernel && os(Windows)
    public import WinSDK

    extension Microsoft.Windows32.Kernel.Thread {

        @inlinable
        public static func sleep(_ duration: Swift.Duration) {
            var remaining = max(duration, .zero)
            repeat {
                let next = pause(within: remaining)
                Sleep(next.milliseconds)
                remaining = next.rest
            } while remaining > .zero
        }

        @usableFromInline
        internal static func pause(within remaining: Swift.Duration) -> (milliseconds: DWORD, rest: Swift.Duration) {
            let step = min(remaining, .milliseconds(INFINITE - 1))
            let (seconds, attoseconds) = step.components
            return (DWORD(seconds * 1000 + attoseconds / 1_000_000_000_000_000), remaining - step)
        }
    }

#endif
