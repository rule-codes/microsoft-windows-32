#if File && os(Windows)
    public import Byte
    internal import Error
    internal import WinSDK

    extension Microsoft.Windows32.Kernel.IO.Write {

        package static func write(
            _ handle: UInt,
            from buffer: UnsafeRawBufferPointer
        ) throws(Error) -> Int {
            guard let baseAddress = buffer.baseAddress else {
                return 0
            }
            guard let pointer = unsafe UnsafeMutableRawPointer(bitPattern: handle) else {
                throw .handle(.invalid)
            }

            var bytesWritten: DWORD = 0
            let success = unsafe WriteFile(
                pointer,
                baseAddress,
                DWORD(clamping: buffer.count),
                &bytesWritten,
                nil
            )

            guard success else {
                throw .current()
            }

            return Int(bytesWritten)
        }

        package static func pwrite(
            _ handle: UInt,
            from buffer: UnsafeRawBufferPointer,
            at offset: Microsoft.Windows32.Kernel.File.Offset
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

            var bytesWritten: DWORD = 0
            let writeSuccess = unsafe WriteFile(
                pointer,
                baseAddress,
                DWORD(clamping: buffer.count),
                &bytesWritten,
                nil
            )

            _ = unsafe SetFilePointerEx(pointer, currentPos, nil, DWORD(FILE_BEGIN))

            guard writeSuccess else {
                throw .current()
            }

            return Int(bytesWritten)
        }
    }

    extension Microsoft.Windows32.Kernel.IO.Write {

        public static func write(
            _ descriptor: borrowing Microsoft.Windows32.Kernel.Descriptor,
            from buffer: RawSpan
        ) throws(Error) -> Cardinal {
            guard descriptor.isValid else {
                throw .handle(.invalid)
            }
            let handle = descriptor._rawValue
            let count = try buffer.withUnsafeBytes {
                (bytes: UnsafeRawBufferPointer) throws(Error) -> Int in
                unsafe try write(handle, from: bytes)
            }
            return Cardinal(UInt(count))
        }

        public static func pwrite(
            _ descriptor: borrowing Microsoft.Windows32.Kernel.Descriptor,
            from buffer: RawSpan,
            at offset: Microsoft.Windows32.Kernel.File.Offset
        ) throws(Error) -> Cardinal {
            guard descriptor.isValid else {
                throw .handle(.invalid)
            }
            let handle = descriptor._rawValue
            let count = try buffer.withUnsafeBytes {
                (bytes: UnsafeRawBufferPointer) throws(Error) -> Int in
                unsafe try pwrite(handle, from: bytes, at: offset)
            }
            return Cardinal(UInt(count))
        }
    }

    extension Microsoft.Windows32.Kernel.IO.Write {

        public static func write(
            _ descriptor: borrowing Microsoft.Windows32.Kernel.Descriptor,
            from span: borrowing Swift.Span<Byte>
        ) throws(Error) -> Cardinal {
            try unsafe write(descriptor, from: span.bytes)
        }

        @inlinable
        public static func write(
            _ descriptor: borrowing Microsoft.Windows32.Kernel.Descriptor,
            from span: Swift.Span<UInt8>
        ) throws(Error) -> Cardinal {
            try write(descriptor, from: span.bytes)
        }

        @inlinable
        public static func pwrite(
            _ descriptor: borrowing Microsoft.Windows32.Kernel.Descriptor,
            from span: Swift.Span<UInt8>,
            at offset: Microsoft.Windows32.Kernel.File.Offset
        ) throws(Error) -> Cardinal {
            try pwrite(descriptor, from: span.bytes, at: offset)
        }
    }

    extension Microsoft.Windows32.Kernel.IO.Write {
        public typealias Error = Microsoft.Windows32.Kernel.IO.Write.Error
    }

    extension Microsoft.Windows32.Kernel.IO.Write.Error {

        @usableFromInline
        internal static func current() -> Self {
            Self(code: Error::Error.captureLastError())
        }
    }

#endif
