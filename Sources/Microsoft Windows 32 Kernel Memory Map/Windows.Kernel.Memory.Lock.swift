#if MemoryMap && os(Windows)
    internal import Error
    public import Memory
    internal import WinSDK

    extension Memory.Lock {

        @unsafe
        public static func lock(
            address: UnsafeRawPointer,
            length: Memory.Address.Count
        ) throws(Memory.Lock.Error) {
            guard
                unsafe WinSDK.VirtualLock(
                    UnsafeMutableRawPointer(mutating: address),
                    SIZE_T(length.underlying.rawValue)
                )
            else {
                throw .lock(Error::Error.captureLastError())
            }
        }

        @unsafe
        public static func unlock(
            address: UnsafeRawPointer,
            length: Memory.Address.Count
        ) throws(Memory.Lock.Error) {
            guard
                unsafe WinSDK.VirtualUnlock(
                    UnsafeMutableRawPointer(mutating: address),
                    SIZE_T(length.underlying.rawValue)
                )
            else {
                throw .unlock(Error::Error.captureLastError())
            }
        }
    }

#endif
