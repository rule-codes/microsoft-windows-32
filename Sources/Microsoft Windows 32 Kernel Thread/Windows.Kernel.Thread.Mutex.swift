#if Kernel && os(Windows)
    internal import WinSDK

    extension Microsoft.Windows.`32`.Kernel.Thread {

        // swift-linter:disable:next unchecked sendable without reason
        // REASON: the only stored state is an SRWLOCK, which Windows reads and writes atomically from any thread.
        @safe public final class Mutex: @unchecked Sendable {
            private var srwlock: SRWLOCK

            public init() {
                unsafe self.srwlock = unsafe SRWLOCK()
                unsafe InitializeSRWLock(&self.srwlock)
            }

        }
    }

    extension Microsoft.Windows.`32`.Kernel.Thread.Mutex {

        public func unlock() {
            unsafe ReleaseSRWLockExclusive(&srwlock)
        }

        public var lock: Lock { Lock(mutex: self) }
    }

    extension Microsoft.Windows.`32`.Kernel.Thread.Mutex {

        public func withLock<T, E: Swift.Error>(_ body: () throws(E) -> T) throws(E) -> T {
            lock()
            defer { unlock() }
            return try body()
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Thread.Mutex {

        func withUnsafeMutablePointer<T>(_ body: (UnsafeMutablePointer<SRWLOCK>) -> T) -> T {
            unsafe Swift.withUnsafeMutablePointer(to: &srwlock, body)
        }
    }

#endif
