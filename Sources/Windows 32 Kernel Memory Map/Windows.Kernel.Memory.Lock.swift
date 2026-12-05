#if os(Windows)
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
                VirtualLock(
                    UnsafeMutableRawPointer(mutating: address),
                    // swift-linter:disable:next raw value access
                    // REASON: the byte count as the SIZE_T that VirtualLock takes; this literal layer mirrors that call.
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
                VirtualUnlock(
                    UnsafeMutableRawPointer(mutating: address),
                    // swift-linter:disable:next raw value access
                    // REASON: the byte count as the SIZE_T that VirtualUnlock takes; this literal layer mirrors that call.
                    SIZE_T(length.underlying.rawValue)
                )
            else {
                throw .unlock(Error::Error.captureLastError())
            }
        }
    }

#endif
