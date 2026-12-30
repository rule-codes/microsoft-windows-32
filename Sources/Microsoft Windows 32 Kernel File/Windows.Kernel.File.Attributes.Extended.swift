#if File && os(Windows)
    internal import WinSDK
    public import Path
    import Error
    public import String

    extension Microsoft.Windows32.Kernel.File.Attributes {

        public enum Extended {}
    }

    extension Microsoft.Windows32.Kernel.File.Attributes.Extended {

        private static func stream(
            _ name: Swift::String,
            of path: borrowing Path.Borrowed
        ) -> [WCHAR] {
            let base = unsafe path.withUnsafePointer { pointer in
                unsafe Array(
                    UnsafeBufferPointer(
                        start: UnsafeRawPointer(pointer).assumingMemoryBound(to: WCHAR.self),
                        count: path.count
                    )
                )
            }
            return base + [WCHAR(UInt8(ascii: ":"))] + Array(name.utf16) + [0]
        }

        private static func requireFile(_ path: borrowing Path.Borrowed) throws(Microsoft.Windows32.Kernel.File.Attributes.Extended.Error) {
            let exists = unsafe path.withUnsafePointer { pointer in
                unsafe Microsoft.Windows32.Verbatim.withPath(
                    UnsafeRawPointer(pointer).assumingMemoryBound(to: WCHAR.self)
                ) { unsafe GetFileAttributesW($0) } != INVALID_FILE_ATTRIBUTES
            }
            guard exists else { throw .current() }
        }

        private static func requireMemory(_ count: Int) throws(Microsoft.Windows32.Kernel.File.Attributes.Extended.Error) {
            guard let block = unsafe HeapAlloc(GetProcessHeap(), 0, SIZE_T(count)) else {
                throw Error(code: .win32(UInt32(ERROR_NOT_ENOUGH_MEMORY)))
            }
            _ = unsafe HeapFree(GetProcessHeap(), 0, block)
        }

        private static func open(
            _ stream: [WCHAR],
            access: DWORD,
            disposition: DWORD
        ) throws(Microsoft.Windows32.Kernel.File.Attributes.Extended.Error) -> HANDLE {
            let handle = stream.withUnsafeBufferPointer { buffer in
                unsafe Microsoft.Windows32.Verbatim.withPath(optional: buffer.baseAddress) { path in
                    unsafe CreateFileW(
                        path,
                        access,
                        DWORD(FILE_SHARE_READ),
                        nil,
                        disposition,
                        DWORD(FILE_ATTRIBUTE_NORMAL),
                        nil
                    )
                }
            }
            guard let handle = unsafe handle, unsafe handle != INVALID_HANDLE_VALUE else {
                let error = Error.current()
                if error.code == .win32(UInt32(ERROR_FILE_NOT_FOUND)) { throw .notFound }
                throw error
            }
            return unsafe handle
        }
    }

    extension Microsoft.Windows32.Kernel.File.Attributes.Extended {

        public static func list(
            path: borrowing Path.Borrowed,
            symbolicLink: Microsoft.Windows32.Kernel.Link.Symbolic.Following = .followed
        ) throws(Microsoft.Windows32.Kernel.File.Attributes.Extended.Error) -> [Swift::String] {
            var data = WIN32_FIND_STREAM_DATA()
            let find = unsafe path.withUnsafePointer { pointer in
                unsafe Microsoft.Windows32.Verbatim.withPath(
                    UnsafeRawPointer(pointer).assumingMemoryBound(to: WCHAR.self)
                ) { path in
                    unsafe FindFirstStreamW(path, FindStreamInfoStandard, &data, 0)
                }
            }
            guard let find = unsafe find, unsafe find != INVALID_HANDLE_VALUE else {
                let error = Error.current()
                if error.code == .win32(UInt32(ERROR_HANDLE_EOF)) { return [] }
                throw error
            }
            defer { _ = unsafe FindClose(find) }

            var names: [Swift::String] = []
            repeat {
                let full = withUnsafeBytes(of: data.cStreamName) { bytes in
                    let units = unsafe bytes.bindMemory(to: WCHAR.self)
                    return unsafe Swift::String(decoding: units.prefix { $0 != 0 }, as: UTF16.self)
                }
                let parts = full.split(separator: ":", omittingEmptySubsequences: false)
                if parts.count == 3, !parts[1].isEmpty {
                    names.append(Swift::String(parts[1]))
                }
            } while unsafe FindNextStreamW(find, &data)

            let error = Error.current()
            guard error.code == .win32(UInt32(ERROR_HANDLE_EOF)) else { throw error }
            return names
        }

        public static func get(
            name: Swift::String,
            path: borrowing Path.Borrowed,
            symbolicLink: Microsoft.Windows32.Kernel.Link.Symbolic.Following = .followed
        ) throws(Microsoft.Windows32.Kernel.File.Attributes.Extended.Error) -> [UInt8] {
            try requireFile(path)
            let handle = unsafe try open(
                stream(name, of: path),
                access: DWORD(GENERIC_READ),
                disposition: DWORD(OPEN_EXISTING)
            )
            defer { _ = unsafe CloseHandle(handle) }

            var size = LARGE_INTEGER()
            guard unsafe GetFileSizeEx(handle, &size) else { throw .current() }

            let count = unsafe Int(size.QuadPart)
            try requireMemory(count)
            var bytes = [UInt8](repeating: 0, count: count)
            var filled = 0
            while filled < bytes.count {
                var read: DWORD = 0
                let success = bytes.withUnsafeMutableBytes { buffer in
                    guard let base = buffer.baseAddress else { return false }
                    return unsafe ReadFile(
                        handle,
                        base + filled,
                        DWORD(clamping: buffer.count - filled),
                        &read,
                        nil
                    )
                }
                guard success else { throw .current() }
                if read == 0 { break }
                filled += Int(read)
            }
            bytes.removeLast(bytes.count - filled)
            return bytes
        }

        public static func set(
            name: Swift::String,
            value: RawSpan,
            path: borrowing Path.Borrowed,
            symbolicLink: Microsoft.Windows32.Kernel.Link.Symbolic.Following = .followed
        ) throws(Microsoft.Windows32.Kernel.File.Attributes.Extended.Error) {
            try requireFile(path)
            let handle = unsafe try open(
                stream(name, of: path),
                access: DWORD(GENERIC_WRITE),
                disposition: DWORD(CREATE_ALWAYS)
            )
            defer { _ = unsafe CloseHandle(handle) }

            try value.withUnsafeBytes {
                (bytes: UnsafeRawBufferPointer) throws(Microsoft.Windows32.Kernel.File.Attributes.Extended.Error) in
                guard let base = bytes.baseAddress else { return }
                var written = 0
                while written < bytes.count {
                    var count: DWORD = 0
                    guard
                        unsafe WriteFile(
                            handle,
                            base + written,
                            DWORD(clamping: bytes.count - written),
                            &count,
                            nil
                        )
                    else { throw .current() }
                    written += Int(count)
                }
            }
        }

        public static func remove(
            name: Swift::String,
            path: borrowing Path.Borrowed,
            symbolicLink: Microsoft.Windows32.Kernel.Link.Symbolic.Following = .followed
        ) throws(Microsoft.Windows32.Kernel.File.Attributes.Extended.Error) {
            try requireFile(path)
            let deleted = stream(name, of: path).withUnsafeBufferPointer { buffer in
                unsafe Microsoft.Windows32.Verbatim.withPath(optional: buffer.baseAddress) { unsafe DeleteFileW($0) }
            }
            guard deleted else {
                let error = Error.current()
                if error.code == .win32(UInt32(ERROR_FILE_NOT_FOUND)) { throw .notFound }
                throw error
            }
        }
    }

#endif
