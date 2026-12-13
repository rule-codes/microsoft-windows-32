#if Directory && os(Windows)
    internal import WinSDK

    extension Microsoft.Windows.`32`.Kernel.Directory.Remove {

        public static func remove(
            path: borrowing Path
        ) throws(Microsoft.Windows.`32`.Kernel.Directory.Remove.Error) {
            try unsafe path.view.withUnsafePointer {
                ptr throws(Microsoft.Windows.`32`.Kernel.Directory.Remove.Error) in
                unsafe try remove(unsafePath: ptr)
            }
        }

        public static func remove(
            _ path: borrowing Path.Borrowed
        ) throws(Microsoft.Windows.`32`.Kernel.Directory.Remove.Error) {
            try unsafe path.withUnsafePointer {
                ptr throws(Microsoft.Windows.`32`.Kernel.Directory.Remove.Error) in
                unsafe try remove(unsafePath: ptr)
            }
        }

        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the pointer is the Win32 call's own argument or result; this target is the system-call layer, and the layer above gives the safe forms.
        public static func remove(
            unsafePath: UnsafePointer<Path.Char>
        ) throws(Microsoft.Windows.`32`.Kernel.Directory.Remove.Error) {
            let wpath = unsafe UnsafeRawPointer(unsafePath).assumingMemoryBound(to: WCHAR.self)
            guard unsafe RemoveDirectoryW(wpath) else {
                throw .current()
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Directory.Remove.Error {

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

            case UInt32(ERROR_DIR_NOT_EMPTY):
                return .notEmpty

            case UInt32(ERROR_SHARING_VIOLATION):
                return .busy

            default:
                return .platform(Error::Error(code: .win32(win32Code)))
            }
        }
    }

#endif
