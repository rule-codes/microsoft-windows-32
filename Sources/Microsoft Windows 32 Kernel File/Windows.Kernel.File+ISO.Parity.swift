#if File && os(Windows)
    internal import WinSDK
    public import String

    extension Microsoft.Windows32.Kernel.File.Stats {

        public static func get(
            path: borrowing Path.Borrowed
        ) throws(Microsoft.Windows32.Kernel.File.Stats.Error) -> Microsoft.Windows32.Kernel.File.Stats {
            try unsafe path.withUnsafePointer { ptr throws(Microsoft.Windows32.Kernel.File.Stats.Error) in
                unsafe try _get(unsafePath: ptr, followSymlinks: true)
            }
        }

        public static func lget(
            path: borrowing Path.Borrowed
        ) throws(Microsoft.Windows32.Kernel.File.Stats.Error) -> Microsoft.Windows32.Kernel.File.Stats {
            try unsafe path.withUnsafePointer { ptr throws(Microsoft.Windows32.Kernel.File.Stats.Error) in
                unsafe try _get(unsafePath: ptr, followSymlinks: false)
            }
        }

        public static func get(
            descriptor: borrowing Microsoft.Windows32.Kernel.Descriptor
        ) throws(Microsoft.Windows32.Kernel.File.Stats.Error) -> Microsoft.Windows32.Kernel.File.Stats {
            try Microsoft.Windows32.Kernel.File.getStats(descriptor._rawValue)
        }

        internal static func _get(
            unsafePath: UnsafePointer<Path.Char>,
            followSymlinks: Bool
        ) throws(Microsoft.Windows32.Kernel.File.Stats.Error) -> Microsoft.Windows32.Kernel.File.Stats {
            let wpath = unsafe UnsafeRawPointer(unsafePath).assumingMemoryBound(to: WCHAR.self)
            var flags = DWORD(FILE_FLAG_BACKUP_SEMANTICS)
            if !followSymlinks {
                flags |= DWORD(FILE_FLAG_OPEN_REPARSE_POINT)
            }
            let handle = unsafe Microsoft.Windows32.Verbatim.withPath(wpath) { path in
                unsafe CreateFileW(
                    path,
                    DWORD(FILE_READ_ATTRIBUTES),
                    DWORD(FILE_SHARE_READ | FILE_SHARE_WRITE | FILE_SHARE_DELETE),
                    nil,
                    DWORD(OPEN_EXISTING),
                    flags,
                    nil
                )
            }
            guard let handle = unsafe handle, unsafe handle != INVALID_HANDLE_VALUE else {
                throw .platform(
                    Error::Error(code: Error::Error.captureLastError())
                )
            }
            defer { unsafe CloseHandle(handle) }

            var info = BY_HANDLE_FILE_INFORMATION()
            guard unsafe GetFileInformationByHandle(handle, &info) else {
                throw .platform(
                    Error::Error(code: Error::Error.captureLastError())
                )
            }
            return Microsoft.Windows32.Kernel.File.Stats(_from: info)
        }
    }

    extension Microsoft.Windows32.Kernel.File.Delete {

        public static func delete(
            _ path: borrowing Path.Borrowed
        ) throws(Microsoft.Windows32.Kernel.File.Delete.Error) {
            try unsafe path.withUnsafePointer { ptr throws(Microsoft.Windows32.Kernel.File.Delete.Error) in
                unsafe try delete(unsafePath: ptr)
            }
        }
    }

    extension Microsoft.Windows32.Kernel.File.Open {

        public static func open(
            path: borrowing Path.Borrowed,
            mode: Microsoft.Windows32.Kernel.File.Open.Mode,
            permissions: Microsoft.Windows32.Kernel.File.Permissions,
            options: Microsoft.Windows32.Kernel.File.Open.Options
        ) throws(Microsoft.Windows32.Kernel.File.Open.Error) -> Microsoft.Windows32.Kernel.Descriptor {
            try unsafe path.withUnsafePointer { ptr throws(Microsoft.Windows32.Kernel.File.Open.Error) in
                unsafe try open(unsafePath: ptr, mode: mode, permissions: permissions, options: options)
            }
        }
    }

    extension Microsoft.Windows32.Kernel.File.Times {

        public static func set(
            access accessTime: Time::Time.Instant,
            modification modificationTime: Time::Time.Instant,
            at path: borrowing Path.Borrowed,
            symbolicLink: Microsoft.Windows32.Kernel.Link.Symbolic.Following = .followed
        ) throws(Microsoft.Windows32.Kernel.File.Times.Error) {
            try unsafe path.withUnsafePointer { ptr throws(Microsoft.Windows32.Kernel.File.Times.Error) in
                let wpath = unsafe UnsafeRawPointer(ptr).assumingMemoryBound(to: WCHAR.self)
                var flags = DWORD(FILE_FLAG_BACKUP_SEMANTICS)
                if symbolicLink == .unfollowed {
                    flags |= DWORD(FILE_FLAG_OPEN_REPARSE_POINT)
                }
                let handle = unsafe Microsoft.Windows32.Verbatim.withPath(wpath) { path in
                    unsafe CreateFileW(
                        path,
                        DWORD(FILE_WRITE_ATTRIBUTES),
                        DWORD(FILE_SHARE_READ | FILE_SHARE_WRITE | FILE_SHARE_DELETE),
                        nil,
                        DWORD(OPEN_EXISTING),
                        flags,
                        nil
                    )
                }
                guard let handle = unsafe handle, unsafe handle != INVALID_HANDLE_VALUE else {
                    throw .platform(
                        Error::Error(code: Error::Error.captureLastError())
                    )
                }
                defer { unsafe CloseHandle(handle) }

                var access = try FILETIME(_from: accessTime)
                var write = try FILETIME(_from: modificationTime)
                guard unsafe SetFileTime(handle, nil, &access, &write) else {
                    throw .platform(
                        Error::Error(code: Error::Error.captureLastError())
                    )
                }
            }
        }
    }

    extension Microsoft.Windows32.Kernel.File.Attributes {

        public static func set(
            _ permissions: Microsoft.Windows32.Kernel.File.Permissions,
            at path: borrowing Path.Borrowed
        ) throws(Microsoft.Windows32.Kernel.File.Attributes.Error) {
            try unsafe path.withUnsafePointer {
                ptr throws(Microsoft.Windows32.Kernel.File.Attributes.Error) in
                let wpath = unsafe UnsafeRawPointer(ptr).assumingMemoryBound(to: WCHAR.self)
                let current = unsafe Microsoft.Windows32.Verbatim.withPath(wpath) { unsafe GetFileAttributesW($0) }
                guard current != INVALID_FILE_ATTRIBUTES else {
                    throw .platform(
                        Error::Error(code: Error::Error.captureLastError())
                    )
                }
                var updated = current
                if (permissions & .ownerWrite) == .none {
                    updated |= DWORD(FILE_ATTRIBUTE_READONLY)
                } else {
                    updated &= ~DWORD(FILE_ATTRIBUTE_READONLY)
                }
                guard unsafe updated == current || Microsoft.Windows32.Verbatim.withPath(wpath, { unsafe WinSDK.SetFileAttributesW($0, updated) }) else {
                    throw .platform(
                        Error::Error(code: Error::Error.captureLastError())
                    )
                }
            }
        }
    }

    extension Microsoft.Windows32.Kernel.File.Move {

        public static func move(
            from oldPath: borrowing Path.Borrowed,
            to newPath: borrowing Path.Borrowed
        ) throws(Microsoft.Windows32.Kernel.File.Move.Error) {
            try unsafe oldPath.withUnsafePointer {
                oldPtr throws(Microsoft.Windows32.Kernel.File.Move.Error) in
                try unsafe newPath.withUnsafePointer {
                    newPtr throws(Microsoft.Windows32.Kernel.File.Move.Error) in
                    unsafe try replace(from: oldPtr, to: newPtr)
                }
            }
        }

        @unsafe
        private static func replace(
            from oldPath: UnsafePointer<Path.Char>,
            to newPath: UnsafePointer<Path.Char>
        ) throws(Microsoft.Windows32.Kernel.File.Move.Error) {
            do throws(Microsoft.Windows32.Kernel.File.Rename.Error) {
                try unsafe Microsoft.Windows32.Kernel.File.Rename.atomic(from: oldPath, to: newPath, existing: .replaced)
            } catch {
                guard let code = error.code.win32 else { throw .platform(Error::Error(code: error.code)) }
                switch code {
                case UInt32(ERROR_INVALID_PARAMETER), UInt32(ERROR_NOT_SUPPORTED), UInt32(ERROR_INVALID_FUNCTION):
                    unsafe try move(from: oldPath, to: newPath, options: .replaceExisting)

                default:
                    throw .current(from: code)
                }
            }
        }
    }

    extension Microsoft.Windows32.Kernel.File.Times {

        public static func set(
            access accessTime: Time::Time.Instant,
            modification modificationTime: Time::Time.Instant,
            on descriptor: borrowing Microsoft.Windows32.Kernel.Descriptor
        ) throws(Microsoft.Windows32.Kernel.File.Times.Error) {
            var access = try FILETIME(_from: accessTime)
            var write = try FILETIME(_from: modificationTime)
            let handle = unsafe UnsafeMutableRawPointer(bitPattern: descriptor._rawValue)
            guard unsafe SetFileTime(handle, nil, &access, &write) else {
                throw .platform(
                    Error::Error(code: Error::Error.captureLastError())
                )
            }
        }
    }

    extension Microsoft.Windows32.Kernel.File.Seek {

        public typealias Whence = Origin

        @discardableResult
        public static func seek(
            _ descriptor: borrowing Microsoft.Windows32.Kernel.Descriptor,
            offset: Int64,
            whence: Whence
        ) throws(Microsoft.Windows32.Kernel.File.Seek.Error) -> Int64 {
            try seek(descriptor, offset: offset, origin: whence)
        }
    }

    extension Microsoft.Windows32.Kernel.Link {

        public static func create(
            at linkPath: borrowing Path.Borrowed,
            to existingPath: borrowing Path.Borrowed
        ) throws(Microsoft.Windows32.Kernel.Link.Error) {
            try unsafe existingPath.withUnsafePointer {
                sourcePtr throws(Microsoft.Windows32.Kernel.Link.Error) in
                try unsafe linkPath.withUnsafePointer {
                    linkPtr throws(Microsoft.Windows32.Kernel.Link.Error) in
                    unsafe try create(source: sourcePtr, linkPath: linkPtr)
                }
            }
        }
    }

    extension Microsoft.Windows32.Kernel.File.Attributes {

        public static func set(
            _ permissions: Microsoft.Windows32.Kernel.File.Permissions,
            on descriptor: borrowing Microsoft.Windows32.Kernel.Descriptor
        ) throws(Microsoft.Windows32.Kernel.File.Attributes.Error) {
            let handle = unsafe UnsafeMutableRawPointer(bitPattern: descriptor._rawValue)
            var info = FILE_BASIC_INFO()
            guard
                unsafe GetFileInformationByHandleEx(
                    handle,
                    FileBasicInfo,
                    &info,
                    DWORD(MemoryLayout<FILE_BASIC_INFO>.size)
                )
            else {
                throw .platform(
                    Error::Error(code: Error::Error.captureLastError())
                )
            }
            let current = info.FileAttributes
            var updated = current
            if (permissions & .ownerWrite) == .none {
                updated |= DWORD(FILE_ATTRIBUTE_READONLY)
            } else {
                updated &= ~DWORD(FILE_ATTRIBUTE_READONLY)
            }
            guard updated != current else { return }
            info.FileAttributes = updated

            unsafe info.CreationTime.QuadPart = 0
            unsafe info.LastAccessTime.QuadPart = 0
            unsafe info.LastWriteTime.QuadPart = 0
            unsafe info.ChangeTime.QuadPart = 0
            guard
                unsafe SetFileInformationByHandle(
                    handle,
                    FileBasicInfo,
                    &info,
                    DWORD(MemoryLayout<FILE_BASIC_INFO>.size)
                )
            else {
                throw .platform(
                    Error::Error(code: Error::Error.captureLastError())
                )
            }
        }
    }

    extension Microsoft.Windows32.Kernel.Link.Symbolic {

        public static func create(
            target: borrowing Path.Borrowed,
            at linkPath: borrowing Path.Borrowed
        ) throws(Microsoft.Windows32.Kernel.Link.Symbolic.Error) {
            try unsafe target.withUnsafePointer {
                targetPtr throws(Microsoft.Windows32.Kernel.Link.Symbolic.Error) in
                try unsafe linkPath.withUnsafePointer {
                    linkPtr throws(Microsoft.Windows32.Kernel.Link.Symbolic.Error) in

                    let wTarget = unsafe UnsafeRawPointer(targetPtr).assumingMemoryBound(to: WCHAR.self)
                    let attributes = unsafe Microsoft.Windows32.Verbatim.withPath(wTarget) { unsafe GetFileAttributesW($0) }
                    let kind: Kind =
                        attributes != INVALID_FILE_ATTRIBUTES
                            && (attributes & DWORD(FILE_ATTRIBUTE_DIRECTORY)) != 0
                        ? .directory : .file
                    unsafe try create(target: targetPtr, linkPath: linkPtr, kind: kind)
                }
            }
        }

        public static func withTargetBytes<R: ~Copyable>(
            at path: borrowing Path.Borrowed,
            _ body: (Swift.Span<Path.Char>) -> R
        ) throws(Microsoft.Windows32.Kernel.Link.Symbolic.Error) -> R {
            unsafe try withTargetUnits(at: path) { pointer, count in
                let span = unsafe Swift.Span(_unsafeStart: pointer, count: count)
                return body(span)
            }
        }

        public static func withTarget<R: ~Copyable>(
            at path: borrowing Path.Borrowed,
            _ body: (borrowing String::String.Borrowed) -> R
        ) throws(Microsoft.Windows32.Kernel.Link.Symbolic.Error) -> R {
            unsafe try withTargetUnits(at: path) { pointer, count throws(Microsoft.Windows32.Kernel.Link.Symbolic.Error) in
                let units = unsafe UnsafeBufferPointer(start: pointer, count: count)
                guard unsafe !units.contains(String::String.terminator) else {
                    throw .platform(Error::Error(code: .win32(UInt32(ERROR_INVALID_REPARSE_DATA))))
                }
                let view = unsafe String::String.Borrowed(pointer, count: Cardinal(UInt(count)))
                return body(view)
            }
        }

        public static func readTarget(
            at path: borrowing Path.Borrowed
        ) throws(Microsoft.Windows32.Kernel.Link.Symbolic.Error) -> String::String {
            try withTarget(at: path) { view in
                String::String(copying: view)
            }
        }

        private static func withTargetUnits<R: ~Copyable>(
            at path: borrowing Path.Borrowed,
            _ body: (UnsafePointer<Path.Char>, Int) throws(Microsoft.Windows32.Kernel.Link.Symbolic.Error) -> R
        ) throws(Microsoft.Windows32.Kernel.Link.Symbolic.Error) -> R {

            let capacity = 32768
            let raw = UnsafeMutablePointer<Path.Char>.allocate(capacity: capacity + 1)
            defer { unsafe raw.deallocate() }
            unsafe raw.initialize(repeating: 0, count: capacity + 1)
            let buf = unsafe UnsafeMutableBufferPointer(start: raw, count: capacity)
            let length = try unsafe path.withUnsafePointer {
                ptr throws(Microsoft.Windows32.Kernel.Link.Symbolic.Error) in
                try unsafe _readTarget(unsafePath: ptr, into: buf)
            }

            var start = unsafe raw
            var count = length
            if length >= 4,
                unsafe raw[0] == 0x5C, unsafe raw[1] == 0x5C,
                unsafe raw[2] == 0x3F, unsafe raw[3] == 0x5C
            {
                // SAFETY: the four units checked above are inside the buffer, so `start` stays
                // within the `length` units that the reader wrote.
                unsafe start = unsafe raw.advanced(by: 4)
                count = length - 4
            }
            return unsafe try body(UnsafePointer(start), count)
        }
    }

    extension FILETIME {

        internal init(_from instant: Time::Time.Instant) throws(Microsoft.Windows32.Kernel.File.Times.Error) {
            let seconds = instant.seconds.addingReportingOverflow(11_644_473_600)
            let whole = seconds.partialValue.multipliedReportingOverflow(by: 10_000_000)
            let intervals = whole.partialValue.addingReportingOverflow(Int64(instant.nanoseconds) / 100)
            guard !seconds.overflow, !whole.overflow, !intervals.overflow, intervals.partialValue >= 0 else {
                throw .platform(Error::Error(code: .win32(UInt32(ERROR_INVALID_PARAMETER))))
            }
            self.init(
                dwLowDateTime: DWORD(truncatingIfNeeded: intervals.partialValue),
                dwHighDateTime: DWORD(truncatingIfNeeded: intervals.partialValue >> 32)
            )
        }
    }

#endif
