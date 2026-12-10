#if File && os(Windows)
    internal import WinSDK

    extension Microsoft.Windows.`32`.Kernel.Link.Symbolic {

        public static func create(
            target: borrowing Path,
            linkPath: borrowing Path,
            kind: Kind = .file
        ) throws(Microsoft.Windows.`32`.Kernel.Link.Symbolic.Error) {
            try unsafe target.view.withUnsafePointer {
                targetPtr throws(Microsoft.Windows.`32`.Kernel.Link.Symbolic.Error) in
                try unsafe linkPath.view.withUnsafePointer {
                    linkPtr throws(Microsoft.Windows.`32`.Kernel.Link.Symbolic.Error) in
                    unsafe try create(
                        target: targetPtr,
                        linkPath: linkPtr,
                        kind: kind
                    )
                }
            }
        }

        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the pointer is the Win32 call's own argument or result; this target is the system-call layer, and the layer above gives the safe forms.
        public static func create(
            target: UnsafePointer<Path.Char>,
            linkPath: UnsafePointer<Path.Char>,
            kind: Kind = .file
        ) throws(Microsoft.Windows.`32`.Kernel.Link.Symbolic.Error) {
            let wTarget = unsafe UnsafeRawPointer(target).assumingMemoryBound(to: WCHAR.self)
            let wLink = unsafe UnsafeRawPointer(linkPath).assumingMemoryBound(to: WCHAR.self)

            var flags: DWORD = DWORD(SYMBOLIC_LINK_FLAG_ALLOW_UNPRIVILEGED_CREATE)
            if kind == .directory {
                flags |= DWORD(SYMBOLIC_LINK_FLAG_DIRECTORY)
            }

            guard unsafe CreateSymbolicLinkW(wLink, wTarget, flags) != 0 else {
                throw .current()
            }
        }

        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the pointer is the Win32 call's own argument or result; this target is the system-call layer, and the layer above gives the safe forms.
        public static func readTarget(
            path: borrowing Path,
            into buffer: UnsafeMutableBufferPointer<UInt16>
        ) throws(Microsoft.Windows.`32`.Kernel.Link.Symbolic.Error) -> Cardinal {
            try unsafe path.view.withUnsafePointer {
                ptr throws(Microsoft.Windows.`32`.Kernel.Link.Symbolic.Error) in
                unsafe try readTarget(unsafePath: ptr, into: buffer)
            }
        }

        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the pointer is the Win32 call's own argument or result; this target is the system-call layer, and the layer above gives the safe forms.
        public static func readTarget(
            unsafePath: UnsafePointer<Path.Char>,
            into buffer: UnsafeMutableBufferPointer<UInt16>
        ) throws(Microsoft.Windows.`32`.Kernel.Link.Symbolic.Error) -> Cardinal {
            Cardinal(UInt(try unsafe _readTarget(unsafePath: unsafePath, into: buffer)))
        }

        package static func _readTarget(
            unsafePath: UnsafePointer<Path.Char>,
            into buffer: UnsafeMutableBufferPointer<UInt16>
        ) throws(Microsoft.Windows.`32`.Kernel.Link.Symbolic.Error) -> Int {
            let wpath = unsafe UnsafeRawPointer(unsafePath).assumingMemoryBound(to: WCHAR.self)

            let handle = unsafe CreateFileW(
                wpath,
                0,
                DWORD(FILE_SHARE_READ | FILE_SHARE_WRITE | FILE_SHARE_DELETE),
                nil,
                DWORD(OPEN_EXISTING),
                DWORD(FILE_FLAG_BACKUP_SEMANTICS | FILE_FLAG_OPEN_REPARSE_POINT),
                nil
            )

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

            let symbolicTag: UInt32 = 0xA000_000C
            let junctionTag: UInt32 = 0xA000_0003
            let available = Int(returned)
            guard available >= 16 else {
                throw .notSymbolicLink
            }
            let pathBuffer: Int
            switch unsafe reparse.load(as: UInt32.self) {
            case symbolicTag:
                pathBuffer = 20

            case junctionTag:
                pathBuffer = 16

            default:
                throw .notSymbolicLink
            }

            let substituteOffset = unsafe Int(reparse.load(fromByteOffset: 8, as: UInt16.self))
            let substituteLength = unsafe Int(reparse.load(fromByteOffset: 10, as: UInt16.self))
            let printOffset = unsafe Int(reparse.load(fromByteOffset: 12, as: UInt16.self))
            let printLength = unsafe Int(reparse.load(fromByteOffset: 14, as: UInt16.self))

            var start = pathBuffer + printOffset
            var length = printLength
            if printLength == 0 {
                start = pathBuffer + substituteOffset
                length = substituteLength
                if length >= 8,
                    start + 8 <= available,
                    unsafe reparse.load(fromByteOffset: start, as: UInt16.self) == 0x5C,
                    unsafe reparse.load(fromByteOffset: start + 2, as: UInt16.self) == 0x3F,
                    unsafe reparse.load(fromByteOffset: start + 4, as: UInt16.self) == 0x3F,
                    unsafe reparse.load(fromByteOffset: start + 6, as: UInt16.self) == 0x5C
                {
                    start += 8
                    length -= 8
                }
            }

            guard start + length <= available else {
                throw .notSymbolicLink
            }

            let count = length / MemoryLayout<UInt16>.size
            if count > buffer.count {
                throw .bufferTooSmall
            }
            if count > 0 {
                unsafe UnsafeMutableRawPointer(buffer.nonEmptyBaseAddress).copyMemory(
                    from: reparse + start,
                    byteCount: count * MemoryLayout<UInt16>.size
                )
            }
            if count < buffer.count {
                unsafe buffer[count] = 0
            }

            return count
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Link.Symbolic.Error {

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
