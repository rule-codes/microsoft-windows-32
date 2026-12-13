#if Directory && os(Windows)
    internal import WinSDK

    extension Microsoft.Windows.`32`.Kernel.Directory.Create {

        public static func create(
            path: borrowing Path,
            permissions: Microsoft.Windows.`32`.Kernel.File.Permissions = .standardDirectory
        ) throws(Microsoft.Windows.`32`.Kernel.Directory.Create.Error) {
            try unsafe path.view.withUnsafePointer {
                ptr throws(Microsoft.Windows.`32`.Kernel.Directory.Create.Error) in
                unsafe try create(unsafePath: ptr, permissions: permissions)
            }
        }

        public static func create(
            _ path: borrowing Path.Borrowed,
            permissions: Microsoft.Windows.`32`.Kernel.File.Permissions = .standardDirectory
        ) throws(Microsoft.Windows.`32`.Kernel.Directory.Create.Error) {
            try unsafe path.withUnsafePointer {
                ptr throws(Microsoft.Windows.`32`.Kernel.Directory.Create.Error) in
                unsafe try create(unsafePath: ptr, permissions: permissions)
            }
        }

        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the pointer is the Win32 call's own argument or result; this target is the system-call layer, and the layer above gives the safe forms.
        public static func create(
            unsafePath: UnsafePointer<Path.Char>,
            permissions: Microsoft.Windows.`32`.Kernel.File.Permissions = .standardDirectory
        ) throws(Microsoft.Windows.`32`.Kernel.Directory.Create.Error) {
            let wpath = unsafe UnsafeRawPointer(unsafePath).assumingMemoryBound(to: WCHAR.self)
            guard unsafe CreateDirectoryW(wpath, nil) else {
                throw .current()
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Directory.Create.Error {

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
            case UInt32(ERROR_PATH_NOT_FOUND):
                return .notFound

            case UInt32(ERROR_ACCESS_DENIED):
                return .permission

            case UInt32(ERROR_FILE_EXISTS),
                UInt32(ERROR_ALREADY_EXISTS):
                return .exists

            case UInt32(ERROR_DISK_FULL),
                UInt32(ERROR_HANDLE_DISK_FULL):
                return .noSpace

            default:
                return .platform(Error::Error(code: .win32(win32Code)))
            }
        }
    }

#endif
