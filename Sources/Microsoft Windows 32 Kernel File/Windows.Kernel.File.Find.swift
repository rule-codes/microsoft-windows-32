#if File && os(Windows)
    public import Pair
    public import Path
    internal import WinSDK

    extension Microsoft.Windows32.Kernel.File {

        public enum Find: Sendable {}
    }

    extension Microsoft.Windows32.Kernel.File.Find {

        public typealias First = Pair<Handle, Entry>
    }

    extension Microsoft.Windows32.Kernel.File.Find {

        public static func first(in directory: borrowing Path) throws(Error) -> First {
            var pattern = directory.string
            if !pattern.hasSuffix("\\") {
                pattern += "\\"
            }
            pattern += "*"
            var findData = WIN32_FIND_DATAW()
            let handle = pattern.withCString(encodedAs: UTF16.self) { wpath in
                unsafe Microsoft.Windows32.Verbatim.withPath(wpath) { unsafe FindFirstFileW($0, &findData) }
            }
            guard let raw = unsafe handle, unsafe raw != INVALID_HANDLE_VALUE else {
                throw Error(lastError: GetLastError())
            }
            let entry = Entry(
                name: extractFileName(from: &findData),
                attributes: findData.dwFileAttributes
            )
            return First(Handle(_raw: UInt(bitPattern: raw)), entry)
        }
    }

    extension Microsoft.Windows32.Kernel.File.Find.Handle {

        public mutating func next() -> Microsoft.Windows32.Kernel.File.Find.Entry? {
            var findData = WIN32_FIND_DATAW()
            guard unsafe FindNextFileW(HANDLE(bitPattern: _raw), &findData) else {
                return nil
            }
            return .init(
                name: extractFileName(from: &findData),
                attributes: findData.dwFileAttributes
            )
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
