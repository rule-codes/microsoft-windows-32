#if MemoryMap && os(Windows)
    public import Error
    public import Memory
    public import WinSDK

    extension Memory.Lock {

        @unsafe
        public static func lock(
            address: UnsafeRawPointer,
            length: Memory.Address.Count
        ) throws(Memory.Lock.Error) {
            guard
                WinSDK.VirtualLock(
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
                WinSDK.VirtualUnlock(
                    UnsafeMutableRawPointer(mutating: address),
                    SIZE_T(length.underlying.rawValue)
                )
            else {
                throw .unlock(Error::Error.captureLastError())
            }
        }
    }

#endif
