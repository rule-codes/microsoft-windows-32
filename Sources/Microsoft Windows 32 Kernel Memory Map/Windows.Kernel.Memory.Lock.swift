#if MemoryMap && os(Windows)
    internal import Error
    public import Memory
    internal import WinSDK

    extension Memory.Lock {

        @unsafe
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the pointer is the Win32 call's own argument or result; this target is the system-call layer, and the layer above gives the safe forms.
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
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the pointer is the Win32 call's own argument or result; this target is the system-call layer, and the layer above gives the safe forms.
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
