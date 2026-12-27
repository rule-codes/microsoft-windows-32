#if Kernel
    import Error
    internal import Standard_Library_Extensions

    #if os(Windows)
        internal import WinSDK
    #endif

    extension Microsoft.Windows32.Kernel.Lock {

        public static func lock(
            _ descriptor: borrowing Microsoft.Windows32.Kernel.Descriptor,
            range: Microsoft.Windows32.Kernel.Lock.Range,
            kind: Microsoft.Windows32.Kernel.Lock.Kind
        ) throws(Microsoft.Windows32.Kernel.Lock.Error) {
            guard try validate(range) else { return }
            #if os(Windows)
                var overlapped = unsafe OVERLAPPED()
                let (offsetLow, offsetHigh, lengthLow, lengthHigh) = lockParameters(range: range)
                unsafe overlapped.Offset = offsetLow
                unsafe overlapped.OffsetHigh = offsetHigh

                var flags: DWORD = 0
                if kind == .exclusive {
                    flags |= DWORD(LOCKFILE_EXCLUSIVE_LOCK)
                }

                guard let handle = unsafe UnsafeMutableRawPointer(bitPattern: descriptor._rawValue) else {
                    throw Microsoft.Windows32.Kernel.Lock.Error(Error::Error.captureLastError())
                }
                guard unsafe LockFileEx(handle, flags, 0, lengthLow, lengthHigh, &overlapped) else {
                    throw Microsoft.Windows32.Kernel.Lock.Error(Error::Error.captureLastError())
                }
            #else
                throw .unavailable
            #endif
        }

        public static func unlock(
            _ descriptor: borrowing Microsoft.Windows32.Kernel.Descriptor,
            range: Microsoft.Windows32.Kernel.Lock.Range
        ) throws(Microsoft.Windows32.Kernel.Lock.Error) {
            guard try validate(range) else { return }
            #if os(Windows)
                var overlapped = unsafe OVERLAPPED()
                let (offsetLow, offsetHigh, lengthLow, lengthHigh) = lockParameters(range: range)
                unsafe overlapped.Offset = offsetLow
                unsafe overlapped.OffsetHigh = offsetHigh

                guard let handle = unsafe UnsafeMutableRawPointer(bitPattern: descriptor._rawValue) else {
                    throw Microsoft.Windows32.Kernel.Lock.Error(Error::Error.captureLastError())
                }
                guard unsafe UnlockFileEx(handle, 0, lengthLow, lengthHigh, &overlapped) else {
                    throw Microsoft.Windows32.Kernel.Lock.Error(Error::Error.captureLastError())
                }
            #else
                throw .unavailable
            #endif
        }

        static func validate(
            _ range: Microsoft.Windows32.Kernel.Lock.Range
        ) throws(Microsoft.Windows32.Kernel.Lock.Error) -> Bool {
            guard case .bytes(let start, let end) = range else { return true }
            return try start.underlying.precedes(end.underlying, else: Self.Error.invalidRange)
        }

        #if os(Windows)

            static func lockParameters(
                range: Microsoft.Windows32.Kernel.Lock.Range
            ) -> (offsetLow: DWORD, offsetHigh: DWORD, lengthLow: DWORD, lengthHigh: DWORD) {
                switch range {
                case .file:
                    return (0, 0, 0xFFFF_FFFF, 0xFFFF_FFFF)

                case .bytes(let start, let end):
                    let offset = UInt64(bitPattern: start.underlying)
                    let length = UInt64(bitPattern: end.underlying &- start.underlying)
                    return (
                        DWORD(truncatingIfNeeded: offset),
                        DWORD(truncatingIfNeeded: offset >> 32),
                        DWORD(truncatingIfNeeded: length),
                        DWORD(truncatingIfNeeded: length >> 32)
                    )
                }
            }
        #endif
    }

    extension Microsoft.Windows32.Kernel.Lock {

        public enum Immediate {}
    }

    extension Microsoft.Windows32.Kernel.Lock.Immediate {

        public static func lock(
            _ descriptor: borrowing Microsoft.Windows32.Kernel.Descriptor,
            range: Microsoft.Windows32.Kernel.Lock.Range,
            kind: Microsoft.Windows32.Kernel.Lock.Kind
        ) throws(Microsoft.Windows32.Kernel.Lock.Error) {
            guard try Microsoft.Windows32.Kernel.Lock.validate(range) else { return }
            #if os(Windows)
                var overlapped = unsafe OVERLAPPED()
                let (offsetLow, offsetHigh, lengthLow, lengthHigh) = Microsoft.Windows32.Kernel.Lock
                    .lockParameters(range: range)
                unsafe overlapped.Offset = offsetLow
                unsafe overlapped.OffsetHigh = offsetHigh

                var flags: DWORD = DWORD(LOCKFILE_FAIL_IMMEDIATELY)
                if kind == .exclusive {
                    flags |= DWORD(LOCKFILE_EXCLUSIVE_LOCK)
                }

                guard let handle = unsafe UnsafeMutableRawPointer(bitPattern: descriptor._rawValue) else {
                    throw Microsoft.Windows32.Kernel.Lock.Error(Error::Error.captureLastError())
                }
                guard unsafe LockFileEx(handle, flags, 0, lengthLow, lengthHigh, &overlapped) else {
                    throw Microsoft.Windows32.Kernel.Lock.Error(Error::Error.captureLastError())
                }
            #else
                throw .unavailable
            #endif
        }
    }
#endif
