#if Directory && os(Windows)
    public import String
    internal import WinSDK

    extension Microsoft.Windows.`32`.Kernel.Directory.Working {

        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the caller's buffer, as GetCurrentDirectoryW fills it; the closure forms below need no pointer.
        public static func current(
            into buffer: UnsafeMutableBufferPointer<Path.Char>
        ) throws(Microsoft.Windows.`32`.Kernel.Directory.Working.Error) -> Cardinal {
            try unsafe get(into: buffer)
        }

        public static func withCurrentBytes<R: ~Copyable>(
            _ body: (Swift.Span<Path.Char>) -> R
        ) throws(Microsoft.Windows.`32`.Kernel.Directory.Working.Error) -> R {
            unsafe try withCurrentUnits { pointer, count in
                let span = unsafe Swift.Span(_unsafeStart: pointer, count: count)
                return body(span)
            }
        }

        public static func withCurrent<R: ~Copyable>(
            _ body: (borrowing String::String.Borrowed) -> R
        ) throws(Microsoft.Windows.`32`.Kernel.Directory.Working.Error) -> R {
            unsafe try withCurrentUnits { pointer, count in
                let view = unsafe String::String.Borrowed(pointer, count: Cardinal(UInt(count)))
                return body(view)
            }
        }

        public static func current() throws(Microsoft.Windows.`32`.Kernel.Directory.Working.Error) -> String::String {
            try withCurrent { view in
                String::String(copying: view)
            }
        }

        private static func withCurrentUnits<R: ~Copyable>(
            _ body: (UnsafePointer<Path.Char>, Int) -> R
        ) throws(Microsoft.Windows.`32`.Kernel.Directory.Working.Error) -> R {
            var capacity = Int(GetCurrentDirectoryW(0, nil))
            guard capacity > 0 else {
                throw .current()
            }
            while true {
                let buffer = UnsafeMutablePointer<Path.Char>.allocate(capacity: capacity)
                defer { unsafe buffer.deallocate() }
                let wbuffer = unsafe UnsafeMutableRawPointer(buffer).assumingMemoryBound(to: WCHAR.self)
                let written = unsafe Int(GetCurrentDirectoryW(DWORD(capacity), wbuffer))
                guard written > 0 else {
                    throw .current()
                }
                if written < capacity {
                    return unsafe body(UnsafePointer(buffer), written)
                }
                capacity = written + 1
            }
        }
    }

#endif
