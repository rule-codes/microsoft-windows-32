#if Kernel && os(Windows)
    package import WinSDK
    #if Clock
        internal import Microsoft_Windows_32_Kernel_Clock
    #endif

    extension Microsoft.Windows32.Kernel.Thread {

        // SAFETY: the only stored state is a CONDITION_VARIABLE, which Windows reads and writes atomically from any thread.
        @safe public final class Condition: @unchecked Sendable {
            // SAFETY: this type is the primitive itself, the binding of Windows' CONDITION_VARIABLE, on which a thread parks until another signals it; an actor or an atomic cannot park a thread.
            private var cond: CONDITION_VARIABLE

            public init() {
                unsafe self.cond = unsafe CONDITION_VARIABLE()
                unsafe InitializeConditionVariable(&self.cond)
            }

        }
    }

    extension Microsoft.Windows32.Kernel.Thread.Condition {

        public func wait(mutex: Microsoft.Windows32.Kernel.Thread.Mutex) {
            _ = unsafe mutex.withUnsafeMutablePointer { mutexPtr in
                unsafe SleepConditionVariableSRW(&cond, mutexPtr, INFINITE, 0)
            }
        }

        #if Clock
            public func wait(mutex: Microsoft.Windows32.Kernel.Thread.Mutex, timeout: Swift.Duration) -> Bool {
                let timeout = min(max(timeout, .zero), .seconds(Int64.max))
                let end = Clock.Continuous.now.offset + timeout
                var remaining = timeout
                repeat {
                    let (seconds, attoseconds) = min(remaining, .milliseconds(INFINITE - 1)).components
                    let (whole, part) = attoseconds.quotientAndRemainder(dividingBy: 1_000_000_000_000_000)
                    if wait(mutex: mutex, milliseconds: DWORD(seconds * 1000 + whole + (part > 0 ? 1 : 0))) {
                        return true
                    }
                    remaining = end - Clock.Continuous.now.offset
                } while remaining > .zero
                return false
            }
        #endif

        package func wait(mutex: Microsoft.Windows32.Kernel.Thread.Mutex, milliseconds: DWORD) -> Bool {
            unsafe mutex.withUnsafeMutablePointer { mutexPtr in
                unsafe SleepConditionVariableSRW(&cond, mutexPtr, milliseconds, 0)
            }
        }
    }

    extension Microsoft.Windows32.Kernel.Thread.Condition {

        public func signal() {
            unsafe WakeConditionVariable(&cond)
        }

        public func broadcast() {
            unsafe WakeAllConditionVariable(&cond)
        }
    }

#endif
