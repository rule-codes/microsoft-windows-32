#if Clock
    import Clock

    #if os(Windows)
        internal import WinSDK
        internal import Microsoft_Windows_32_Kernel_Clock
    #endif

    extension Microsoft.Windows.`32`.Kernel.Lock {

        // UNFROZEN: its fields include bookkeeping of the lock, not only its meaning.
        public struct Token: ~Copyable, Sendable {

            internal let descriptor: Microsoft.Windows.`32`.Kernel.Descriptor
            internal let range: Microsoft.Windows.`32`.Kernel.Lock.Range
            internal var isReleased: Bool

            public init(
                descriptor: consuming Microsoft.Windows.`32`.Kernel.Descriptor,
                range: Microsoft.Windows.`32`.Kernel.Lock.Range = .file,
                kind: Microsoft.Windows.`32`.Kernel.Lock.Kind,
                acquire: Microsoft.Windows.`32`.Kernel.Lock.Acquire = .wait
            ) throws(Microsoft.Windows.`32`.Kernel.Lock.Error) {

                try Self.acquireLock(
                    descriptor: descriptor,
                    range: range,
                    kind: kind,
                    acquire: acquire
                )

                self.descriptor = descriptor
                self.range = range
                self.isReleased = false
            }

            deinit {

                guard !isReleased else { return }
                do throws(Microsoft.Windows.`32`.Kernel.Lock.Error) {
                    try Microsoft.Windows.`32`.Kernel.Lock.unlock(descriptor, range: range)
                } catch {

                }
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Lock.Token {

        public mutating func release() throws(Microsoft.Windows.`32`.Kernel.Lock.Error) {
            guard !isReleased else { return }
            try Microsoft.Windows.`32`.Kernel.Lock.unlock(descriptor, range: range)
            isReleased = true
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Lock.Token {

        private static func acquireLock(
            descriptor: borrowing Microsoft.Windows.`32`.Kernel.Descriptor,
            range: Microsoft.Windows.`32`.Kernel.Lock.Range,
            kind: Microsoft.Windows.`32`.Kernel.Lock.Kind,
            acquire: Microsoft.Windows.`32`.Kernel.Lock.Acquire
        ) throws(Microsoft.Windows.`32`.Kernel.Lock.Error) {
            switch acquire {
            case .try:
                try Microsoft.Windows.`32`.Kernel.Lock.Immediate.lock(descriptor, range: range, kind: kind)

            case .wait:
                try Microsoft.Windows.`32`.Kernel.Lock.lock(descriptor, range: range, kind: kind)

            case .deadline(let deadline):
                try acquireWithDeadline(
                    descriptor: descriptor,
                    range: range,
                    kind: kind,
                    deadline: deadline
                )
            }
        }

        private static func acquireWithDeadline(
            descriptor: borrowing Microsoft.Windows.`32`.Kernel.Descriptor,
            range: Microsoft.Windows.`32`.Kernel.Lock.Range,
            kind: Microsoft.Windows.`32`.Kernel.Lock.Kind,
            deadline: Clock.Continuous.Instant
        ) throws(Microsoft.Windows.`32`.Kernel.Lock.Error) {
            #if os(Windows)
                var backoff: Swift.Duration = .milliseconds(1)
                let maxBackoff: Swift.Duration = .milliseconds(100)

                while true {

                    let now = Clock.Continuous.now
                    if now >= deadline {
                        throw .timedOut
                    }

                    do throws(Microsoft.Windows.`32`.Kernel.Lock.Error) {
                        try Microsoft.Windows.`32`.Kernel.Lock.Immediate.lock(
                            descriptor,
                            range: range,
                            kind: kind
                        )

                        if Clock.Continuous.now >= deadline {

                            try Microsoft.Windows.`32`.Kernel.Lock.unlock(descriptor, range: range)
                            throw Microsoft.Windows.`32`.Kernel.Lock.Error.timedOut
                        }
                        return
                    } catch {
                        switch error {
                        case .contention:
                            break

                        default:
                            throw error
                        }
                    }

                    let remaining = deadline.offset - Clock.Continuous.now.offset
                    if remaining <= .zero {
                        throw .timedOut
                    }

                    let sleepDuration = min(backoff, remaining)
                    sleep(sleepDuration)

                    backoff = min(backoff * 2, maxBackoff)
                }
            #else
                throw .timedOut
            #endif
        }

        private static func sleep(_ duration: Swift.Duration) {
            #if os(Windows)
                let (seconds, attoseconds) = duration.components
                let milliseconds = UInt64(seconds) * 1000 + UInt64(attoseconds) / 1_000_000_000_000_000
                Sleep(DWORD(milliseconds))
            #endif
        }
    }
#endif
