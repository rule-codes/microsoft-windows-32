#if Kernel && os(Windows)
    internal import Synchronization

    extension Microsoft.Windows32.Kernel.Thread.Pool.Timer {

        internal final class State: Sendable {

            internal let body: @Sendable (borrowing Firing) -> Void

            internal let stopping: Atomic<Bool>

            internal init(_ body: @escaping @Sendable (borrowing Firing) -> Void) {
                self.body = body
                self.stopping = .init(false)
            }
        }
    }

#endif
