#if Kernel && os(Windows)
    internal import WinSDK

    extension Microsoft.Windows32.Kernel.Thread.Pool {

        public struct Environment: Sendable {

            public var priority: Priority

            public var runsLong: Bool

            public var cleanup: Cleanup?

            public init(priority: Priority = .normal, runsLong: Bool = false, cleanup: Cleanup? = nil) {
                self.priority = priority
                self.runsLong = runsLong
                self.cleanup = cleanup
            }
        }
    }

    extension Microsoft.Windows32.Kernel.Thread.Pool.Environment {

        internal func withRaw<Value>(pool: UInt, _ body: (UnsafeMutablePointer<TP_CALLBACK_ENVIRON>) -> Value) -> Value {
            var environment = unsafe TP_CALLBACK_ENVIRON()
            return withUnsafeMutablePointer(to: &environment) { raw in
                unsafe InitializeThreadpoolEnvironment(raw)
                defer { unsafe DestroyThreadpoolEnvironment(raw) }
                if pool != 0 {
                    unsafe SetThreadpoolCallbackPool(raw, OpaquePointer(bitPattern: pool))
                }
                switch priority {
                case .high: unsafe SetThreadpoolCallbackPriority(raw, TP_CALLBACK_PRIORITY_HIGH)
                case .normal: unsafe SetThreadpoolCallbackPriority(raw, TP_CALLBACK_PRIORITY_NORMAL)
                case .low: unsafe SetThreadpoolCallbackPriority(raw, TP_CALLBACK_PRIORITY_LOW)
                }
                if runsLong {
                    unsafe SetThreadpoolCallbackRunsLong(raw)
                }
                if let cleanup {
                    unsafe SetThreadpoolCallbackCleanupGroup(raw, OpaquePointer(bitPattern: cleanup.word), nil)
                }
                return unsafe body(raw)
            }
        }
    }

#endif
