#if Kernel && os(Windows)
    public import WinSDK

    extension Microsoft.Windows.`32`.Kernel.Thread.Mutex {

        public struct Lock: Sendable {
            let mutex: Microsoft.Windows.`32`.Kernel.Thread.Mutex
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Thread.Mutex.Lock {

        public func callAsFunction() {
            mutex.withUnsafeMutablePointer { pointer in
                unsafe AcquireSRWLockExclusive(pointer)
            }
        }

        public func immediate() throws(Error) {
            let acquired = mutex.withUnsafeMutablePointer { pointer in
                unsafe TryAcquireSRWLockExclusive(pointer) != 0
            }
            guard acquired else {
                throw .contention
            }
        }
    }

#endif
