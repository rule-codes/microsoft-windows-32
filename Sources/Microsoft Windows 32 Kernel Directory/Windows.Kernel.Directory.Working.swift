#if Directory && os(Windows)
    internal import WinSDK
    public import String

    extension Microsoft.Windows32.Kernel.Directory.Working {

        public static func get(
            into buffer: inout MutableSpan<UInt16>
        ) throws(Microsoft.Windows32.Kernel.Directory.Working.Error) -> Cardinal {
            try buffer.withUnsafeMutableBufferPointer {
                (
                    units: UnsafeMutableBufferPointer<UInt16>
                )
                    throws(Microsoft.Windows32.Kernel.Directory.Working.Error) -> Cardinal in
                unsafe try fill(units)
            }
        }

        private static func fill(
            _ buffer: UnsafeMutableBufferPointer<UInt16>
        ) throws(Microsoft.Windows32.Kernel.Directory.Working.Error) -> Cardinal {
            let wbuffer = unsafe UnsafeMutableRawPointer(buffer.nonEmptyBaseAddress).assumingMemoryBound(
                to: WCHAR.self
            )
            let result = unsafe GetCurrentDirectoryW(DWORD(buffer.count), wbuffer)

            guard result != 0 else {
                throw .current()
            }

            if result > buffer.count {
                throw .platform(
                    Error::Error(code: .win32(DWORD(ERROR_INSUFFICIENT_BUFFER)))
                )
            }

            return Cardinal(UInt(result))
        }

        public static func get() throws(Microsoft.Windows32.Kernel.Directory.Working.Error) -> [UInt16] {

            let requiredSize = GetCurrentDirectoryW(0, nil)
            guard requiredSize > 0 else {
                throw .current()
            }

            var buffer = [UInt16](repeating: 0, count: Int(requiredSize))

            let written = unsafe GetCurrentDirectoryW(requiredSize, &buffer)
            guard written > 0, written < requiredSize else {
                throw .current()
            }

            return Array(buffer.prefix(Int(written)))
        }

        public static func set(
            path: borrowing Path
        ) throws(Microsoft.Windows32.Kernel.Directory.Working.Error) {
            try unsafe path.view.withUnsafePointer {
                ptr throws(Microsoft.Windows32.Kernel.Directory.Working.Error) in
                unsafe try set(unsafePath: ptr)
            }
        }

        @unsafe
        public static func set(
            unsafePath: UnsafePointer<Path.Char>
        ) throws(Microsoft.Windows32.Kernel.Directory.Working.Error) {
            let wpath = unsafe UnsafeRawPointer(unsafePath).assumingMemoryBound(to: WCHAR.self)
            guard unsafe SetCurrentDirectoryW(wpath) else {
                throw .current()
            }
        }
    }

    extension Microsoft.Windows32.Kernel.Directory.Working.Error {

        @usableFromInline
        internal static func current() -> Self {
            Self(code: Error::Error.captureLastError())
        }
    }

#endif
