#if File && os(Windows)
    public import Byte
    internal import Error
    internal import WinSDK

    extension Microsoft.Windows.`32`.Kernel.IO.Write {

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
                DWORD(buffer.count),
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

            var bytesWritten: DWORD = 0
            let writeSuccess = unsafe WriteFile(
                pointer,
                baseAddress,
                DWORD(buffer.count),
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

    extension Microsoft.Windows.`32`.Kernel.IO.Write {

        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the caller's raw buffer, as WriteFile reads it; the layer above gives the Span forms.
        public static func write(
            _ descriptor: borrowing Microsoft.Windows.`32`.Kernel.Descriptor,
            from buffer: UnsafeRawBufferPointer
        ) throws(Error) -> Cardinal {
            guard descriptor.isValid else {
                throw .handle(.invalid)
            }
            return unsafe Cardinal(UInt(try write(descriptor._rawValue, from: buffer)))
        }

        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the caller's raw buffer, as WriteFile reads it; the layer above gives the Span forms.
        public static func pwrite(
            _ descriptor: borrowing Microsoft.Windows.`32`.Kernel.Descriptor,
            from buffer: UnsafeRawBufferPointer,
            at offset: Microsoft.Windows.`32`.Kernel.File.Offset
        ) throws(Error) -> Cardinal {
            guard descriptor.isValid else {
                throw .handle(.invalid)
            }
            return unsafe Cardinal(UInt(try pwrite(descriptor._rawValue, from: buffer, at: offset)))
        }
    }

    extension Microsoft.Windows.`32`.Kernel.IO.Write {

        public static func write(
            _ descriptor: borrowing Microsoft.Windows.`32`.Kernel.Descriptor,
            from span: borrowing Swift.Span<Byte>
        ) throws(Error) -> Cardinal {
            try span.withUnsafeBytes {
                (buffer: UnsafeRawBufferPointer) throws(Error) -> Cardinal in
                try unsafe write(descriptor, from: buffer)
            }
        }

        @inlinable
        public static func write(
            _ descriptor: borrowing Microsoft.Windows.`32`.Kernel.Descriptor,
            from span: Swift.Span<UInt8>
        ) throws(Error) -> Cardinal {
            try span.withUnsafeBytes { (buffer: UnsafeRawBufferPointer) throws(Error) -> Cardinal in
                unsafe try write(descriptor, from: buffer)
            }
        }

        @inlinable
        public static func pwrite(
            _ descriptor: borrowing Microsoft.Windows.`32`.Kernel.Descriptor,
            from span: Swift.Span<UInt8>,
            at offset: Microsoft.Windows.`32`.Kernel.File.Offset
        ) throws(Error) -> Cardinal {
            try span.withUnsafeBytes { (buffer: UnsafeRawBufferPointer) throws(Error) -> Cardinal in
                unsafe try pwrite(descriptor, from: buffer, at: offset)
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.IO.Write {
        public typealias Error = Microsoft.Windows.`32`.Kernel.IO.Write.Error
    }

    extension Microsoft.Windows.`32`.Kernel.IO.Write.Error {

        @usableFromInline
        internal static func current() -> Self {
            Self(code: Error::Error.captureLastError())
        }
    }

#endif
