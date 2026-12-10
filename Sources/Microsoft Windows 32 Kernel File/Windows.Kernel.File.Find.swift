#if File && os(Windows)
    public import Pair
    internal import WinSDK

    extension Microsoft.Windows.`32`.Kernel.File {

        @frozen public enum Find: Sendable {}
    }

    extension Microsoft.Windows.`32`.Kernel.File.Find {

        public typealias First = Pair<Handle, Entry>
    }

    extension Microsoft.Windows.`32`.Kernel.File.Find {

        // swift-linter:disable:next raw concept
        // REASON: Windows system-call text, as FindFirstFileW takes it, wildcards included; looked at Path, which describes a path rather than this search pattern.
        public static func first(path: Swift.String) throws(Error) -> First {
            var findData = WIN32_FIND_DATAW()
            let handle = unsafe withWideString(path) { wpath in
                unsafe FindFirstFileW(wpath, &findData)
            }
            guard let raw = unsafe handle, unsafe raw != INVALID_HANDLE_VALUE else {
                throw Error(lastError: GetLastError())
            }
            let entry = Entry(
                name: extractFileName(from: &findData),
                attributes: findData.dwFileAttributes
            )
            return unsafe First(Handle(_raw: raw), entry)
        }
    }

    extension Microsoft.Windows.`32`.Kernel.File.Find.Handle {

        public mutating func next() -> Microsoft.Windows.`32`.Kernel.File.Find.Entry? {
            var findData = WIN32_FIND_DATAW()
            guard unsafe FindNextFileW(_raw, &findData) else {
                return nil
            }
            return .init(
                name: extractFileName(from: &findData),
                attributes: findData.dwFileAttributes
            )
        }
    }

    extension Microsoft.Windows.`32`.Kernel.File {

        // swift-linter:disable:next raw concept
        // REASON: Windows system-call text, handed verbatim to GetFileAttributesW, which is a leaf in this package; looked at Path, available in this target, and left the system call taking its own text.
        public static func pathExists(_ path: Swift.String) -> Bool {
            unsafe withWideString(path) { wpath in
                unsafe GetFileAttributesW(wpath) != INVALID_FILE_ATTRIBUTES
            }
        }
    }

    private func withWideString<R>(
        _ string: Swift.String,
        _ body: (UnsafePointer<WCHAR>) -> R
    ) -> R {
        var utf16 = Array(string.utf16)
        utf16.append(0)
        return utf16.withUnsafeBufferPointer { buffer in
            unsafe buffer.nonEmptyBaseAddress.withMemoryRebound(
                to: WCHAR.self,
                capacity: buffer.count
            ) { wcharPtr in
                unsafe body(wcharPtr)
            }
        }
    }

    private func extractFileName(from findData: inout WIN32_FIND_DATAW) -> Swift.String {
        withUnsafePointer(to: &findData.cFileName) { ptr in
            unsafe ptr.withMemoryRebound(to: WCHAR.self, capacity: 260) { wcharPtr in
                var length = 0
                while length < 260, unsafe wcharPtr[length] != 0 {
                    length += 1
                }
                let buffer = unsafe UnsafeBufferPointer(start: wcharPtr, count: length)
                return unsafe Swift.String(decoding: buffer, as: UTF16.self)
            }
        }
    }

#endif
