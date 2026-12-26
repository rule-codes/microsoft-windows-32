#if Kernel && os(Windows)
    internal import WinSDK
    internal import Synchronization

    extension Microsoft.Windows32.Kernel.Thread.Pool.Timer {

        public struct Firing: ~Copyable {

            public let callback: Microsoft.Windows32.Kernel.Thread.Pool.Callback

            private let word: UInt

            private let state: State

            internal init(callback: consuming Microsoft.Windows32.Kernel.Thread.Pool.Callback, word: UInt, state: State) {
                self.callback = callback
                self.word = word
                self.state = state
            }
        }
    }

    extension Microsoft.Windows32.Kernel.Thread.Pool.Timer.Firing {

        public func schedule(after delay: Swift.Duration, tolerance: Swift.Duration = .zero) {
            guard !state.stopping.load(ordering: .sequentiallyConsistent) else { return }
            Self.set(word: word, after: delay, tolerance: tolerance, period: nil)
        }

        internal static func set(word: UInt, after delay: Swift.Duration, tolerance: Swift.Duration, period: Swift.Duration?) {
            let (seconds, attoseconds) = max(delay, .zero).components
            let ticks = seconds.multipliedReportingOverflow(by: 10_000_000)
            let due = ticks.partialValue.addingReportingOverflow((attoseconds + 99_999_999_999) / 100_000_000_000)
            let relative = UInt64(bitPattern: -(ticks.overflow || due.overflow ? Int64.max : due.partialValue))
            var time = FILETIME(
                dwLowDateTime: DWORD(truncatingIfNeeded: relative),
                dwHighDateTime: DWORD(truncatingIfNeeded: relative >> 32)
            )
            unsafe SetThreadpoolTimer(
                OpaquePointer(bitPattern: word),
                &time,
                period.map { max(milliseconds($0), 1) } ?? 0,
                milliseconds(tolerance)
            )
        }

        internal static func stop(word: UInt) {
            unsafe SetThreadpoolTimer(OpaquePointer(bitPattern: word), nil, 0, 0)
        }

        private static func milliseconds(_ duration: Swift.Duration) -> DWORD {
            let (seconds, attoseconds) = max(duration, .zero).components
            guard seconds < Int64(UInt32.max) / 1000 else { return DWORD(UInt32.max - 1) }
            return DWORD(seconds * 1000 + (attoseconds + 999_999_999_999_999) / 1_000_000_000_000_000)
        }
    }

#endif
