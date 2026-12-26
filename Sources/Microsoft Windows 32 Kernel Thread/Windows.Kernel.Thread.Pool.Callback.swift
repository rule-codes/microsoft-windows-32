#if Kernel && os(Windows)
    internal import WinSDK
    internal import Synchronization

    extension Microsoft.Windows32.Kernel.Thread.Pool {

        public struct Callback: ~Copyable {

            package let instance: UInt

            private let marked: Atomic<Bool>

            private let granted: Atomic<Bool>

            package init(instance: UInt, runsLong: Bool) {
                self.instance = instance
                self.marked = .init(runsLong)
                self.granted = .init(runsLong)
            }
        }
    }

    extension Microsoft.Windows32.Kernel.Thread.Pool.Callback {

        @discardableResult
        public func mayRunLong() -> Bool {
            guard !marked.exchange(true, ordering: .relaxed) else { return granted.load(ordering: .relaxed) }
            let answer = unsafe CallbackMayRunLong(OpaquePointer(bitPattern: instance))
            granted.store(answer, ordering: .relaxed)
            return answer
        }
    }

#endif
