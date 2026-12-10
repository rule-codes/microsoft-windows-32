#if Kernel && os(Windows)
    public import WinSDK

    extension Microsoft.Windows.`32`.Kernel.Directory {

        @safe @frozen public struct Iterator: ~Copyable {
            @usableFromInline
            internal var handle: HANDLE
            @usableFromInline
            internal var findData: WIN32_FIND_DATAW
            @usableFromInline
            internal var firstEntry: Bool

            @usableFromInline
            internal init(handle: HANDLE, findData: WIN32_FIND_DATAW) {
                unsafe self.handle = unsafe handle
                self.findData = findData
                self.firstEntry = true
            }

            deinit {
                if unsafe handle != INVALID_HANDLE_VALUE {
                    _ = unsafe FindClose(handle)
                }
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Directory.Iterator {

        public static func open(
            path: borrowing Path
        ) throws(Microsoft.Windows.`32`.Kernel.Directory.Error) -> Self {
            try unsafe path.view.withUnsafePointer {
                ptr throws(Microsoft.Windows.`32`.Kernel.Directory.Error) in
                unsafe try open(unsafePath: ptr)
            }
        }

        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the pointer is the Win32 call's own argument or result; this target is the system-call layer, and the layer above gives the safe forms.
        public static func open(
            unsafePath: UnsafePointer<Path.Char>
        ) throws(Microsoft.Windows.`32`.Kernel.Directory.Error) -> Self {
            var findData = WIN32_FIND_DATAW()
            let handle = unsafe _findFirst(unsafePath: unsafePath, findData: &findData)

            guard let handle = unsafe handle, unsafe handle != INVALID_HANDLE_VALUE else {
                let error = GetLastError()
                throw Microsoft.Windows.`32`.Kernel.Directory.Error(_windowsError: error)
            }

            return unsafe Self(handle: handle, findData: findData)
        }

        internal static func _findFirst(
            unsafePath: UnsafePointer<Path.Char>,
            findData: inout WIN32_FIND_DATAW
        ) -> HANDLE? {

            let pathChars = unsafe unsafePath
            var length = 0
            while unsafe pathChars[length] != 0 { length += 1 }

            var pattern = [UInt16](repeating: 0, count: length + 3)
            for i in (0..<length) {
                pattern[i] = unsafe pathChars[i]
            }

            let lastChar = length > 0 ? pattern[length - 1] : 0
            var patternLength = length
            if lastChar != 0x5C && lastChar != 0x2F {
                pattern[patternLength] = 0x5C
                patternLength += 1
            }
            pattern[patternLength] = 0x2A
            patternLength += 1
            pattern[patternLength] = 0

            return pattern.withUnsafeBufferPointer { patternBuffer in
                let wpath = unsafe UnsafeRawPointer(patternBuffer.nonEmptyBaseAddress).assumingMemoryBound(
                    to: WCHAR.self
                )
                return unsafe FindFirstFileW(wpath, &findData)
            }
        }

        public mutating func next() throws(Microsoft.Windows.`32`.Kernel.Directory.Error) -> Microsoft.Windows.`32`
            .Kernel.Directory.Entry?
        {
            if firstEntry {
                firstEntry = false
                return entryFromFindData()
            }

            guard unsafe FindNextFileW(handle, &findData) else {
                let error = GetLastError()
                if error == DWORD(ERROR_NO_MORE_FILES) {
                    return nil
                }
                throw Microsoft.Windows.`32`.Kernel.Directory.Error(_windowsError: error)
            }

            return entryFromFindData()
        }

        public consuming func close() {
            if unsafe handle != INVALID_HANDLE_VALUE {
                _ = unsafe FindClose(handle)

                unsafe handle = unsafe INVALID_HANDLE_VALUE
            }
        }

        @usableFromInline
        internal func entryFromFindData() -> Microsoft.Windows.`32`.Kernel.Directory.Entry {
            Self._entry(from: findData)
        }

        internal static func _entry(
            from findData: WIN32_FIND_DATAW
        ) -> Microsoft.Windows.`32`.Kernel.Directory.Entry {

            var nameChars = withUnsafeBytes(of: findData.cFileName) { buffer in
                let ptr = unsafe buffer.nonEmptyBaseAddress.assumingMemoryBound(to: UInt16.self)
                let capacity =
                    MemoryLayout.size(ofValue: findData.cFileName) / MemoryLayout<UInt16>.size
                var length = 0
                while unsafe length < capacity && ptr[length] != 0 {
                    length += 1
                }
                return unsafe Array(UnsafeBufferPointer(start: ptr, count: length))
            }
            nameChars.append(0)

            let type: Microsoft.Windows.`32`.Kernel.File.Stats.Kind?
            type =
                if (findData.dwFileAttributes & DWORD(FILE_ATTRIBUTE_REPARSE_POINT)) != 0 {
                    .link(.symbolic)
                } else if (findData.dwFileAttributes & DWORD(FILE_ATTRIBUTE_DIRECTORY)) != 0 {
                    .directory
                } else {
                    .regular
                }

            return Microsoft.Windows.`32`.Kernel.Directory.Entry(rawName: nameChars, inode: nil, type: type)
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Directory.Error {

        package init(_windowsError error: DWORD) {
            switch error {
            case UInt32(ERROR_FILE_NOT_FOUND),
                UInt32(ERROR_PATH_NOT_FOUND):
                self = .notFound

            case UInt32(ERROR_ACCESS_DENIED):
                self = .permission

            case UInt32(ERROR_DIRECTORY):

                self = .notDirectory

            default:
                self = .platform(Error::Error(code: .win32(error)))
            }
        }
    }

#endif
