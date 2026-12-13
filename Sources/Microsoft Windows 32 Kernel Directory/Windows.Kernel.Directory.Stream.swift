#if Directory && os(Windows)
    internal import WinSDK

    extension Microsoft.Windows.`32`.Kernel.Directory {

        @safe
        public final class Stream {
            private var handle: HANDLE?
            private var findData: WIN32_FIND_DATAW
            private var firstEntry: Bool

            fileprivate init(handle: HANDLE, findData: WIN32_FIND_DATAW) {
                unsafe self.handle = unsafe handle
                self.findData = findData
                self.firstEntry = true
            }

            deinit {
                if let h = unsafe handle {
                    _ = unsafe FindClose(h)
                }
            }
        }

        public static func open(
            at path: borrowing Path.Borrowed
        ) throws(Error) -> Stream {
            try unsafe path.withUnsafePointer { (ptr: UnsafePointer<Path.Char>) throws(Error) in
                try unsafe open(at: ptr)
            }
        }

        @unsafe
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the NUL-terminated UTF-16 path, as FindFirstFileW takes it; the Path.Borrowed form above forwards here.
        public static func open(
            at path: UnsafePointer<Path.Char>
        ) throws(Error) -> Stream {
            var findData = WIN32_FIND_DATAW()
            let handle = unsafe Iterator._findFirst(unsafePath: path, findData: &findData)
            guard let handle = unsafe handle, unsafe handle != INVALID_HANDLE_VALUE else {
                throw Error(_windowsError: GetLastError())
            }
            return unsafe Stream(handle: handle, findData: findData)
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Directory.Stream {

        public func close() {
            if let h = unsafe handle {
                _ = unsafe FindClose(h)
                unsafe handle = nil
            }
        }

        public func next() throws(Microsoft.Windows.`32`.Kernel.Directory.Error) -> Microsoft.Windows.`32`.Kernel
            .Directory.Entry?
        {
            guard let h = unsafe handle else {
                throw .closed
            }
            if firstEntry {
                firstEntry = false
                return Microsoft.Windows.`32`.Kernel.Directory.Iterator._entry(from: findData)
            }
            guard unsafe FindNextFileW(h, &findData) else {
                let error = GetLastError()
                if error == DWORD(ERROR_NO_MORE_FILES) {
                    return nil
                }
                throw Microsoft.Windows.`32`.Kernel.Directory.Error(_windowsError: error)
            }
            return Microsoft.Windows.`32`.Kernel.Directory.Iterator._entry(from: findData)
        }
    }

#endif
