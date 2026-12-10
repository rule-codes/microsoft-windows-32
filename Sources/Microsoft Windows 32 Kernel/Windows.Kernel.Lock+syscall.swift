#if Kernel
    import Error

    #if os(Windows)
        internal import Space
        internal import WinSDK
    #endif

    extension Microsoft.Windows.`32`.Kernel.Lock {

        public static func lock(
            _ descriptor: borrowing Microsoft.Windows.`32`.Kernel.Descriptor,
            range: Microsoft.Windows.`32`.Kernel.Lock.Range,
            kind: Microsoft.Windows.`32`.Kernel.Lock.Kind
        ) throws(Microsoft.Windows.`32`.Kernel.Lock.Error) {
            #if os(Windows)
                guard try validate(range) else { return }
                var overlapped = unsafe OVERLAPPED()
                let (offsetLow, offsetHigh, lengthLow, lengthHigh) = lockParameters(range: range)
                unsafe overlapped.Offset = offsetLow
                unsafe overlapped.OffsetHigh = offsetHigh

                var flags: DWORD = 0
                if kind == .exclusive {
                    flags |= DWORD(LOCKFILE_EXCLUSIVE_LOCK)
                }

                guard let handle = unsafe UnsafeMutableRawPointer(bitPattern: descriptor._rawValue) else {
                    throw Microsoft.Windows.`32`.Kernel.Lock.Error(Error::Error.captureLastError())
                }
                guard unsafe LockFileEx(handle, flags, 0, lengthLow, lengthHigh, &overlapped) else {
                    throw Microsoft.Windows.`32`.Kernel.Lock.Error(Error::Error.captureLastError())
                }
            #endif
        }

        public static func unlock(
            _ descriptor: borrowing Microsoft.Windows.`32`.Kernel.Descriptor,
            range: Microsoft.Windows.`32`.Kernel.Lock.Range
        ) throws(Microsoft.Windows.`32`.Kernel.Lock.Error) {
            #if os(Windows)
                guard try validate(range) else { return }
                var overlapped = unsafe OVERLAPPED()
                let (offsetLow, offsetHigh, lengthLow, lengthHigh) = lockParameters(range: range)
                unsafe overlapped.Offset = offsetLow
                unsafe overlapped.OffsetHigh = offsetHigh

                guard let handle = unsafe UnsafeMutableRawPointer(bitPattern: descriptor._rawValue) else {
                    throw Microsoft.Windows.`32`.Kernel.Lock.Error(Error::Error.captureLastError())
                }
                guard unsafe UnlockFileEx(handle, 0, lengthLow, lengthHigh, &overlapped) else {
                    throw Microsoft.Windows.`32`.Kernel.Lock.Error(Error::Error.captureLastError())
                }
            #endif
        }

        static func validate(
            _ range: Microsoft.Windows.`32`.Kernel.Lock.Range
        ) throws(Microsoft.Windows.`32`.Kernel.Lock.Error) -> Bool {
            guard case .bytes(let start, let end) = range else { return true }
            if end.underlying < start.underlying {
                throw .invalidRange(start: start.underlying, end: end.underlying)
            }
            return end.underlying != start.underlying
        }

        #if os(Windows)

            static func lockParameters(
                range: Microsoft.Windows.`32`.Kernel.Lock.Range
            ) -> (offsetLow: DWORD, offsetHigh: DWORD, lengthLow: DWORD, lengthHigh: DWORD) {
                switch range {
                case .file:
                    return (0, 0, 0xFFFF_FFFF, 0xFFFF_FFFF)

                case .bytes(let start, let end):
                    let offset = UInt64(bitPattern: start.underlying)
                    let length = UInt64(bitPattern: (end - start).underlying)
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

    extension Microsoft.Windows.`32`.Kernel.Lock {

        @frozen public enum Immediate {}
    }

    extension Microsoft.Windows.`32`.Kernel.Lock.Immediate {

        public static func lock(
            _ descriptor: borrowing Microsoft.Windows.`32`.Kernel.Descriptor,
            range: Microsoft.Windows.`32`.Kernel.Lock.Range,
            kind: Microsoft.Windows.`32`.Kernel.Lock.Kind
        ) throws(Microsoft.Windows.`32`.Kernel.Lock.Error) {
            #if os(Windows)

                guard try Microsoft.Windows.`32`.Kernel.Lock.validate(range) else { return }
                var overlapped = unsafe OVERLAPPED()
                let (offsetLow, offsetHigh, lengthLow, lengthHigh) = Microsoft.Windows.`32`.Kernel.Lock
                    .lockParameters(range: range)
                unsafe overlapped.Offset = offsetLow
                unsafe overlapped.OffsetHigh = offsetHigh

                var flags: DWORD = DWORD(LOCKFILE_FAIL_IMMEDIATELY)
                if kind == .exclusive {
                    flags |= DWORD(LOCKFILE_EXCLUSIVE_LOCK)
                }

                guard let handle = unsafe UnsafeMutableRawPointer(bitPattern: descriptor._rawValue) else {
                    throw Microsoft.Windows.`32`.Kernel.Lock.Error(Error::Error.captureLastError())
                }
                guard unsafe LockFileEx(handle, flags, 0, lengthLow, lengthHigh, &overlapped) else {
                    throw Microsoft.Windows.`32`.Kernel.Lock.Error(Error::Error.captureLastError())
                }
            #endif
        }
    }
#endif
