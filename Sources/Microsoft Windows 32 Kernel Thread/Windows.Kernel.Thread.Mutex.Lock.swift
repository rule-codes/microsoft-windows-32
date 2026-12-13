#if Kernel && os(Windows)
    internal import WinSDK

    extension Microsoft.Windows.`32`.Kernel.Thread.Mutex {

        @frozen public struct Lock: Sendable {
            // swift-linter:disable:next lock without reason
            // REASON: not a second lock: this is a view of the mutex it was made from, the lock primitive itself, and holds only that reference to name the ways to take it.
            let mutex: Microsoft.Windows.`32`.Kernel.Thread.Mutex
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Thread.Mutex.Lock {

        public func callAsFunction() {
            unsafe mutex.withUnsafeMutablePointer { pointer in
                unsafe AcquireSRWLockExclusive(pointer)
            }
        }

        public func immediate() throws(Error) {
            let acquired = unsafe mutex.withUnsafeMutablePointer { pointer in
                unsafe TryAcquireSRWLockExclusive(pointer) != 0
            }
            guard acquired else {
                throw .contention
            }
        }
    }

#endif
