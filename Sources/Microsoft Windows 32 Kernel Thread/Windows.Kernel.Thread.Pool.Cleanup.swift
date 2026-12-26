#if Kernel && os(Windows)
    internal import Error
    internal import WinSDK

    extension Microsoft.Windows32.Kernel.Thread.Pool {

        // SAFETY: word, mutex and idle are let; closed, users and unrun are read and written only while mutex is held.
        @safe public final class Cleanup: @unchecked Sendable {
            package let word: UInt
            // SAFETY: close() blocks until the calls on members have returned, so a lock and a condition, not an actor or an atomic.
            private let mutex: Microsoft.Windows32.Kernel.Thread.Mutex
            // SAFETY: the condition close() parks on under mutex; only a blocking condition can park the closing thread.
            private let idle: Microsoft.Windows32.Kernel.Thread.Condition
            private var closed: Bool
            private var users: Int
            private var unrun: Set<UInt>

            public init() throws(Microsoft.Windows32.Kernel.Thread.Pool.Error) {
                guard let group = unsafe CreateThreadpoolCleanupGroup() else {
                    throw .create(Error::Error(code: .win32(GetLastError())))
                }
                self.word = UInt(bitPattern: group)
                self.mutex = .init()
                self.idle = .init()
                self.closed = false
                self.users = 0
                self.unrun = []
            }

            deinit {
                close()
                unsafe CloseThreadpoolCleanupGroup(OpaquePointer(bitPattern: word))
            }
        }
    }

    extension Microsoft.Windows32.Kernel.Thread.Pool.Cleanup {

        public func close() {
            end(dropsPending: false)
        }

        public func cancel() {
            end(dropsPending: true)
        }

        private func end(dropsPending: Bool) {
            mutex.lock()
            let first = !closed
            closed = true
            while users > 0 {
                idle.wait(mutex: mutex)
            }
            mutex.unlock()
            guard first else { return }
            unsafe CloseThreadpoolCleanupGroupMembers(OpaquePointer(bitPattern: word), dropsPending, nil)
            mutex.lock()
            let dropped = unrun
            unrun = []
            mutex.unlock()
            for context in dropped {
                guard let body = unsafe UnsafeMutableRawPointer(bitPattern: context) else { continue }
                unsafe Unmanaged<Microsoft.Windows32.Kernel.Thread.Pool.Body>.fromOpaque(body).release()
            }
        }

        package func expect(_ context: UInt) {
            mutex.lock()
            unrun.insert(context)
            mutex.unlock()
        }

        package func claim(_ context: UInt) {
            mutex.lock()
            unrun.remove(context)
            mutex.unlock()
        }

        package func use<Value>(_ body: () -> Value) -> Value? {
            mutex.lock()
            guard !closed else {
                mutex.unlock()
                return nil
            }
            users += 1
            mutex.unlock()
            defer {
                mutex.lock()
                users -= 1
                if users == 0 { idle.broadcast() }
                mutex.unlock()
            }
            return body()
        }
    }

#endif
