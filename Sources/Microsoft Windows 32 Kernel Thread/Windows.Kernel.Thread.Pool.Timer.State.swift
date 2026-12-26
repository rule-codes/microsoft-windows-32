#if Kernel && os(Windows)
    internal import Synchronization

    extension Microsoft.Windows32.Kernel.Thread.Pool.Timer {

        internal final class State: Sendable {

            internal let body: @Sendable (borrowing Firing) -> Void

            internal let stopping: Atomic<Bool>

            internal let runsLong: Bool

            internal init(runsLong: Bool, _ body: @escaping @Sendable (borrowing Firing) -> Void) {
                self.body = body
                self.stopping = .init(false)
                self.runsLong = runsLong
            }
        }
    }

#endif
