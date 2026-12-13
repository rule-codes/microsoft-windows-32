#if Kernel && os(Windows)
    package import WinSDK

    extension Microsoft.Windows.`32`.Kernel.Thread {

        // swift-linter:disable:next unchecked sendable without reason
        // REASON: the only stored state is a CONDITION_VARIABLE, which Windows reads and writes atomically from any thread.
        @safe public final class Condition: @unchecked Sendable {
            // swift-linter:disable:next lock without reason
            // REASON: this type is the primitive itself, the binding of Windows' CONDITION_VARIABLE, on which a thread parks until another signals it; an actor or an atomic cannot park a thread.
            private var cond: CONDITION_VARIABLE

            public init() {
                unsafe self.cond = unsafe CONDITION_VARIABLE()
                unsafe InitializeConditionVariable(&self.cond)
            }

        }
    }

    extension Microsoft.Windows.`32`.Kernel.Thread.Condition {

        public func wait(mutex: Microsoft.Windows.`32`.Kernel.Thread.Mutex) {
            _ = unsafe mutex.withUnsafeMutablePointer { mutexPtr in
                unsafe SleepConditionVariableSRW(&cond, mutexPtr, INFINITE, 0)
            }
        }

        public func wait(mutex: Microsoft.Windows.`32`.Kernel.Thread.Mutex, timeout: Swift.Duration) -> Bool {
            unsafe mutex.withUnsafeMutablePointer { mutexPtr in
                let (seconds, attoseconds) = timeout.components
                let totalMs = seconds * 1000 + attoseconds / 1_000_000_000_000_000
                let ms = DWORD(min(totalMs, Int64(DWORD.max - 1)))

                return unsafe SleepConditionVariableSRW(&cond, mutexPtr, ms, 0)
            }
        }

        package func wait(mutex: Microsoft.Windows.`32`.Kernel.Thread.Mutex, milliseconds: DWORD) -> Bool {
            unsafe mutex.withUnsafeMutablePointer { mutexPtr in
                unsafe SleepConditionVariableSRW(&cond, mutexPtr, milliseconds, 0)
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Thread.Condition {

        public func signal() {
            unsafe WakeConditionVariable(&cond)
        }

        public func broadcast() {
            unsafe WakeAllConditionVariable(&cond)
        }
    }

#endif
