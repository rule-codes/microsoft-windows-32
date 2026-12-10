#if IO && os(Windows)
    public import Error
    public import WinSDK

    extension Microsoft.Windows.`32`.Kernel.IO.Completion {

        @frozen public enum Port {

        }
    }

    extension Microsoft.Windows.`32`.Kernel.IO.Completion.Port {

        @inlinable
        public static func create(
            threads: UInt32 = 0
        ) throws(Error) -> Microsoft.Windows.`32`.Kernel.Descriptor {
            let handle = unsafe WinSDK.CreateIoCompletionPort(
                INVALID_HANDLE_VALUE,
                nil,
                0,
                DWORD(threads)
            )
            guard let handle = unsafe handle, unsafe handle != INVALID_HANDLE_VALUE else {
                throw .create(Error::Error.captureLastError())
            }
            return Microsoft.Windows.`32`.Kernel.Descriptor(_raw: UInt(bitPattern: handle))
        }

        @inlinable
        package static func associate(
            _ port: UInt,
            handle: UInt,
            key: Key
        ) throws(Error) {
            let result = unsafe WinSDK.CreateIoCompletionPort(
                Microsoft.Windows.`32`.Kernel.Descriptor.handle(from: handle),
                Microsoft.Windows.`32`.Kernel.Descriptor.handle(from: port),
                key.rawValue,
                0
            )
            guard unsafe result != nil else {
                throw .associate(Error::Error.captureLastError())
            }
        }

        @unsafe
        @inlinable
        package static func post(
            _ port: UInt,
            bytes: DWORD = 0,
            key: Key = .zero,
            overlapped: LPOVERLAPPED? = nil
        ) throws(Error) {
            let result = unsafe WinSDK.PostQueuedCompletionStatus(
                Microsoft.Windows.`32`.Kernel.Descriptor.handle(from: port),
                bytes,
                key.rawValue,
                overlapped
            )
            guard result else {
                throw .post(Error::Error.captureLastError())
            }
        }

        @unsafe
        @inlinable
        package static func read(
            _ handle: UInt,
            into buffer: UnsafeMutableRawBufferPointer,
            overlapped: UnsafeMutablePointer<Overlapped>
        ) throws(Error) -> Read.Result {
            var count: DWORD = 0
            let success = unsafe withUnsafeMutablePointer(to: &overlapped.pointee.raw) { rawPtr in
                unsafe ReadFile(
                    Microsoft.Windows.`32`.Kernel.Descriptor.handle(from: handle),
                    buffer.baseAddress,
                    DWORD(buffer.count),
                    &count,
                    rawPtr
                )
            }

            if success {
                return .completed(bytes: count)
            }

            let error = GetLastError()
            if error == Error.Code.IO.pending {
                return .pending
            }

            throw .read(.win32(UInt32(error)))
        }

        @unsafe
        @inlinable
        package static func write(
            _ handle: UInt,
            from buffer: UnsafeRawBufferPointer,
            overlapped: UnsafeMutablePointer<Overlapped>
        ) throws(Error) -> Write.Result {
            var count: DWORD = 0
            let success = unsafe withUnsafeMutablePointer(to: &overlapped.pointee.raw) { rawPtr in
                unsafe WriteFile(
                    Microsoft.Windows.`32`.Kernel.Descriptor.handle(from: handle),
                    buffer.baseAddress,
                    DWORD(buffer.count),
                    &count,
                    rawPtr
                )
            }

            if success {
                return .completed(bytes: count)
            }

            let error = GetLastError()
            if error == Error.Code.IO.pending {
                return .pending
            }

            throw .write(.win32(UInt32(error)))
        }

        @inlinable
        package static func result(
            _ handle: UInt,
            overlapped: inout Overlapped,
            incomplete: Incomplete = .thrown
        ) throws(Error) -> UInt32 {
            var count: DWORD = 0
            let success = unsafe withUnsafeMutablePointer(to: &overlapped.raw) { rawPtr in
                unsafe GetOverlappedResult(
                    Microsoft.Windows.`32`.Kernel.Descriptor.handle(from: handle),
                    rawPtr,
                    &count,
                    incomplete == .awaited
                )
            }

            if success {
                return count
            }

            throw .result(Error::Error.captureLastError())
        }
    }

    extension Microsoft.Windows.`32`.Kernel.IO.Completion.Port {

        @inlinable
        public static func associate(
            _ port: borrowing Microsoft.Windows.`32`.Kernel.Descriptor,
            handle: borrowing Microsoft.Windows.`32`.Kernel.Descriptor,
            key: Key
        ) throws(Error) {
            try associate(port._rawValue, handle: handle._rawValue, key: key)
        }

        @unsafe
        @inlinable
        public static func post(
            _ port: borrowing Microsoft.Windows.`32`.Kernel.Descriptor,
            bytes: UInt32 = 0,
            key: Key = .zero,
            overlapped: LPOVERLAPPED? = nil
        ) throws(Error) {
            try unsafe post(port._rawValue, bytes: bytes, key: key, overlapped: overlapped)
        }

        public static func close(_ port: consuming Microsoft.Windows.`32`.Kernel.Descriptor) {
            do throws(Microsoft.Windows.`32`.Kernel.Close.Error) {
                try Microsoft.Windows.`32`.Kernel.Close.close(port)
            } catch {

            }
        }

        @unsafe
        @inlinable
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the pointer is the Win32 call's own argument or result; this target is the system-call layer, and the layer above gives the safe forms.
        public static func read(
            _ handle: borrowing Microsoft.Windows.`32`.Kernel.Descriptor,
            into buffer: UnsafeMutableRawBufferPointer,
            overlapped: UnsafeMutablePointer<Overlapped>
        ) throws(Error) -> Read.Result {
            try unsafe read(handle._rawValue, into: buffer, overlapped: overlapped)
        }

        @unsafe
        @inlinable
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the pointer is the Win32 call's own argument or result; this target is the system-call layer, and the layer above gives the safe forms.
        public static func write(
            _ handle: borrowing Microsoft.Windows.`32`.Kernel.Descriptor,
            from buffer: UnsafeRawBufferPointer,
            overlapped: UnsafeMutablePointer<Overlapped>
        ) throws(Error) -> Write.Result {
            try unsafe write(handle._rawValue, from: buffer, overlapped: overlapped)
        }

        @inlinable
        public static func result(
            _ handle: borrowing Microsoft.Windows.`32`.Kernel.Descriptor,
            overlapped: inout Overlapped,
            incomplete: Incomplete = .thrown
        ) throws(Error) -> UInt32 {
            try result(handle._rawValue, overlapped: &overlapped, incomplete: incomplete)
        }
    }

#endif
