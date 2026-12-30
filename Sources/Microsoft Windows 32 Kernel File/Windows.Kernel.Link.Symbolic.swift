#if File && os(Windows)
    internal import WinSDK
    public import String

    extension Microsoft.Windows32.Kernel.Link.Symbolic {

        public static func create(
            target: borrowing Path,
            linkPath: borrowing Path,
            kind: Kind = .file
        ) throws(Microsoft.Windows32.Kernel.Link.Symbolic.Error) {
            try unsafe target.view.withUnsafePointer {
                targetPtr throws(Microsoft.Windows32.Kernel.Link.Symbolic.Error) in
                try unsafe linkPath.view.withUnsafePointer {
                    linkPtr throws(Microsoft.Windows32.Kernel.Link.Symbolic.Error) in
                    unsafe try create(
                        target: targetPtr,
                        linkPath: linkPtr,
                        kind: kind
                    )
                }
            }
        }

        @unsafe
        public static func create(
            target: UnsafePointer<Path.Char>,
            linkPath: UnsafePointer<Path.Char>,
            kind: Kind = .file
        ) throws(Microsoft.Windows32.Kernel.Link.Symbolic.Error) {
            let wTarget = unsafe UnsafeRawPointer(target).assumingMemoryBound(to: WCHAR.self)
            let wLink = unsafe UnsafeRawPointer(linkPath).assumingMemoryBound(to: WCHAR.self)

            var flags: DWORD = DWORD(SYMBOLIC_LINK_FLAG_ALLOW_UNPRIVILEGED_CREATE)
            if kind == .directory {
                flags |= DWORD(SYMBOLIC_LINK_FLAG_DIRECTORY)
            }

            guard unsafe Microsoft.Windows32.Verbatim.withPath(wLink, { unsafe CreateSymbolicLinkW($0, wTarget, flags) }) != 0 else {
                throw .current()
            }
        }

        public static func readTarget(
            path: borrowing Path,
            into buffer: inout MutableSpan<UInt16>
        ) throws(Microsoft.Windows32.Kernel.Link.Symbolic.Error) -> Cardinal {
            try unsafe path.view.withUnsafePointer {
                ptr throws(Microsoft.Windows32.Kernel.Link.Symbolic.Error) in
                try buffer.withUnsafeMutableBufferPointer {
                    (units: UnsafeMutableBufferPointer<UInt16>) throws(Microsoft.Windows32.Kernel.Link.Symbolic.Error) -> Cardinal in
                    unsafe try readTarget(unsafePath: ptr, into: units)
                }
            }
        }

        @unsafe
        public static func readTarget(
            unsafePath: UnsafePointer<Path.Char>,
            into buffer: UnsafeMutableBufferPointer<UInt16>
        ) throws(Microsoft.Windows32.Kernel.Link.Symbolic.Error) -> Cardinal {
            Cardinal(UInt(try unsafe _readTarget(unsafePath: unsafePath, into: buffer)))
        }

        package static func _readTarget(
            unsafePath: UnsafePointer<Path.Char>,
            into buffer: UnsafeMutableBufferPointer<UInt16>
        ) throws(Microsoft.Windows32.Kernel.Link.Symbolic.Error) -> Int {
            let wpath = unsafe UnsafeRawPointer(unsafePath).assumingMemoryBound(to: WCHAR.self)

            let handle = unsafe Microsoft.Windows32.Verbatim.withPath(wpath) { path in
                unsafe CreateFileW(
                    path,
                    0,
                    DWORD(FILE_SHARE_READ | FILE_SHARE_WRITE | FILE_SHARE_DELETE),
                    nil,
                    DWORD(OPEN_EXISTING),
                    DWORD(FILE_FLAG_BACKUP_SEMANTICS | FILE_FLAG_OPEN_REPARSE_POINT),
                    nil
                )
            }

            guard unsafe handle != INVALID_HANDLE_VALUE else {
                throw .current()
            }
            defer { _ = unsafe CloseHandle(handle) }

            let capacity = 16 * 1024
            let reparse = UnsafeMutableRawPointer.allocate(
                byteCount: capacity,
                alignment: MemoryLayout<UInt32>.alignment
            )
            defer { unsafe reparse.deallocate() }

            let control: DWORD = 0x0009_00A8
            var returned: DWORD = 0
            guard
                unsafe DeviceIoControl(
                    handle,
                    control,
                    nil,
                    0,
                    reparse,
                    DWORD(capacity),
                    &returned,
                    nil
                )
            else {
                throw .current()
            }

            guard let name = unsafe target(in: RawSpan(_unsafeStart: reparse, byteCount: Int(returned))) else {
                throw .notSymbolicLink
            }

            let count = name.count / MemoryLayout<UInt16>.size
            if count > buffer.count {
                throw .bufferTooSmall
            }
            if count > 0, let base = buffer.baseAddress {
                unsafe UnsafeMutableRawPointer(base).copyMemory(
                    from: reparse + name.lowerBound,
                    byteCount: count * MemoryLayout<UInt16>.size
                )
            }
            if count < buffer.count {
                unsafe buffer[count] = 0
            }

            return count
        }

        package static func target(in reparse: RawSpan) -> Range<Int>? {
            let available = reparse.byteCount
            guard available >= 16 else { return nil }
            let pathBuffer: Int
            switch unsafe reparse.unsafeLoadUnaligned(as: UInt32.self) {
            case 0xA000_000C:
                pathBuffer = 20

            case 0xA000_0003:
                pathBuffer = 16

            default:
                return nil
            }

            var start = pathBuffer + Int(unit(in: reparse, at: 12))
            var length = Int(unit(in: reparse, at: 14))
            if length == 0 {
                start = pathBuffer + Int(unit(in: reparse, at: 8))
                length = Int(unit(in: reparse, at: 10))
                if length >= 8,
                    start + 8 <= available,
                    unit(in: reparse, at: start) == 0x5C,
                    unit(in: reparse, at: start + 2) == 0x3F,
                    unit(in: reparse, at: start + 4) == 0x3F,
                    unit(in: reparse, at: start + 6) == 0x5C
                {
                    start += 8
                    length -= 8
                }
            }

            guard start + length <= available else { return nil }
            return start..<start + length
        }

        private static func unit(in reparse: RawSpan, at offset: Int) -> UInt16 {
            unsafe reparse.unsafeLoadUnaligned(fromByteOffset: offset, as: UInt16.self)
        }
    }

    extension Microsoft.Windows32.Kernel.Link.Symbolic.Error {

        @usableFromInline
        internal static func current() -> Self {
            let code = Error::Error.captureLastError()
            guard let win32Code = code.win32 else {
                return .platform(Error::Error(code: code))
            }
            return current(from: win32Code)
        }

        package static func current(from win32Code: UInt32) -> Self {
            switch win32Code {
            case UInt32(ERROR_FILE_NOT_FOUND),
                UInt32(ERROR_PATH_NOT_FOUND):
                return .notFound

            case UInt32(ERROR_ACCESS_DENIED):
                return .permission

            case UInt32(ERROR_FILE_EXISTS),
                UInt32(ERROR_ALREADY_EXISTS):
                return .exists

            case UInt32(ERROR_DISK_FULL),
                UInt32(ERROR_HANDLE_DISK_FULL):
                return .noSpace

            case UInt32(ERROR_NOT_A_REPARSE_POINT):
                return .notSymbolicLink

            default:
                return .platform(Error::Error(code: .win32(win32Code)))
            }
        }
    }

#endif
