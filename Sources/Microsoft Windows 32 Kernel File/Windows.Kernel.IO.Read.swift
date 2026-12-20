#if File && os(Windows)
    public import Byte
    internal import Error
    public import Standard_Library_Extensions_Span
    internal import WinSDK

    extension Microsoft.Windows.`32`.Kernel.IO.Read {

        package static func read(
            _ handle: UInt,
            into buffer: UnsafeMutableRawBufferPointer
        ) throws(Error) -> Int {
            guard let baseAddress = buffer.baseAddress else {
                return 0
            }
            guard let pointer = unsafe UnsafeMutableRawPointer(bitPattern: handle) else {
                throw .handle(.invalid)
            }

            var bytesRead: DWORD = 0
            let success = unsafe ReadFile(
                pointer,
                baseAddress,
                DWORD(buffer.count),
                &bytesRead,
                nil
            )

            if !success {
                let error = GetLastError()

                if error == UInt32(ERROR_HANDLE_EOF) {
                    return 0
                }
                throw .current()
            }

            return Int(bytesRead)
        }

        package static func pread(
            _ handle: UInt,
            into buffer: UnsafeMutableRawBufferPointer,
            at offset: Microsoft.Windows.`32`.Kernel.File.Offset
        ) throws(Error) -> Int {
            guard let baseAddress = buffer.baseAddress else {
                return 0
            }
            guard let pointer = unsafe UnsafeMutableRawPointer(bitPattern: handle) else {
                throw .handle(.invalid)
            }

            var currentPos: LARGE_INTEGER = LARGE_INTEGER()
            var zero: LARGE_INTEGER = LARGE_INTEGER()
            unsafe zero.QuadPart = 0
            guard unsafe SetFilePointerEx(pointer, zero, &currentPos, DWORD(FILE_CURRENT)) else {
                throw .current()
            }

            var targetPos: LARGE_INTEGER = LARGE_INTEGER()
            unsafe targetPos.QuadPart = offset.underlying
            guard unsafe SetFilePointerEx(pointer, targetPos, nil, DWORD(FILE_BEGIN)) else {
                throw .current()
            }

            var bytesRead: DWORD = 0
            let readSuccess = unsafe ReadFile(
                pointer,
                baseAddress,
                DWORD(buffer.count),
                &bytesRead,
                nil
            )

            _ = unsafe SetFilePointerEx(pointer, currentPos, nil, DWORD(FILE_BEGIN))

            if !readSuccess {
                let error = GetLastError()
                if error == UInt32(ERROR_HANDLE_EOF) {
                    return 0
                }
                throw .current()
            }

            return Int(bytesRead)
        }
    }

    extension Microsoft.Windows.`32`.Kernel.IO.Read {

        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the caller's raw buffer, as ReadFile fills it; the layer above gives the Span forms.
        public static func read(
            _ descriptor: borrowing Microsoft.Windows.`32`.Kernel.Descriptor,
            into buffer: UnsafeMutableRawBufferPointer
        ) throws(Error) -> Cardinal {
            guard descriptor.isValid else {
                throw .handle(.invalid)
            }
            return unsafe Cardinal(UInt(try read(descriptor._rawValue, into: buffer)))
        }

        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the caller's raw buffer, as ReadFile fills it; the layer above gives the Span forms.
        public static func pread(
            _ descriptor: borrowing Microsoft.Windows.`32`.Kernel.Descriptor,
            into buffer: UnsafeMutableRawBufferPointer,
            at offset: Microsoft.Windows.`32`.Kernel.File.Offset
        ) throws(Error) -> Cardinal {
            guard descriptor.isValid else {
                throw .handle(.invalid)
            }
            return unsafe Cardinal(UInt(try pread(descriptor._rawValue, into: buffer, at: offset)))
        }
    }

    extension Microsoft.Windows.`32`.Kernel.IO.Read {

        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the caller's raw buffer, as ReadFile fills it; the layer above gives the Span forms.
        public static func pipe(
            _ descriptor: borrowing Microsoft.Windows.`32`.Kernel.Descriptor,
            into buffer: UnsafeMutableRawBufferPointer
        ) throws(Error) -> Cardinal {
            unsafe try pipe(rawValue: descriptor._rawValue, into: buffer)
        }

        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the caller's raw buffer, as ReadFile fills it; the layer above gives the Span forms.
        public static func pipe(
            rawValue: UInt,
            into buffer: UnsafeMutableRawBufferPointer
        ) throws(Error) -> Cardinal {
            guard let baseAddress = buffer.baseAddress else {
                return Cardinal(UInt(0))
            }
            guard let pointer = unsafe UnsafeMutableRawPointer(bitPattern: rawValue) else {
                throw .handle(.invalid)
            }
            var bytesRead: DWORD = 0
            let success = unsafe ReadFile(pointer, baseAddress, DWORD(buffer.count), &bytesRead, nil)
            if !success {
                if GetLastError() == UInt32(ERROR_BROKEN_PIPE) {
                    return Cardinal(UInt(0))
                }
                throw .current()
            }
            return Cardinal(UInt(bytesRead))
        }
    }

    extension Microsoft.Windows.`32`.Kernel.IO.Read {

        public static func read(
            _ descriptor: borrowing Microsoft.Windows.`32`.Kernel.Descriptor,
            into output: inout Span<Byte>.Output
        ) throws(Error) -> Cardinal {
            let count = try unsafe output.withUnsafeMutableBufferPointer {
                buffer,
                initializedCount throws(Error) -> Int in
                guard initializedCount < buffer.count else { return 0 }

                let bytes = UnsafeMutableRawBufferPointer(buffer)
                let offset = initializedCount * MemoryLayout<Byte>.stride
                let free = unsafe UnsafeMutableRawBufferPointer(
                    rebasing: bytes[offset..<bytes.count]
                )
                let read = Int(clamping: try unsafe read(descriptor, into: free))
                initializedCount += read
                return read
            }
            return Cardinal(UInt(count))
        }

        @inlinable
        public static func read(
            _ descriptor: borrowing Microsoft.Windows.`32`.Kernel.Descriptor,
            into span: inout Span<UInt8>.Mutable
        ) throws(Error) -> Cardinal {
            try span.withUnsafeMutableBytes {
                (buffer: UnsafeMutableRawBufferPointer) throws(Error) -> Cardinal in
                unsafe try read(descriptor, into: buffer)
            }
        }

        @inlinable
        public static func pread(
            _ descriptor: borrowing Microsoft.Windows.`32`.Kernel.Descriptor,
            into span: inout Span<UInt8>.Mutable,
            at offset: Microsoft.Windows.`32`.Kernel.File.Offset
        ) throws(Error) -> Cardinal {
            try span.withUnsafeMutableBytes {
                (buffer: UnsafeMutableRawBufferPointer) throws(Error) -> Cardinal in
                unsafe try pread(descriptor, into: buffer, at: offset)
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.IO.Read {
        public typealias Error = Microsoft.Windows.`32`.Kernel.IO.Read.Error
    }

    extension Microsoft.Windows.`32`.Kernel.IO.Read.Error {

        @usableFromInline
        internal static func current() -> Self {
            Self(code: Error::Error.captureLastError())
        }
    }

#endif
