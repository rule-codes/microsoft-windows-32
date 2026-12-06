#if Kernel && os(Windows)
    public import WinSDK

    extension Microsoft.Windows.`32`.Kernel.Directory.Remove {

        public static func remove(
            path: borrowing Path
        ) throws(Microsoft.Windows.`32`.Kernel.Directory.Remove.Error) {
            try unsafe path.view.withUnsafePointer {
                ptr throws(Microsoft.Windows.`32`.Kernel.Directory.Remove.Error) in
                try remove(unsafePath: ptr)
            }
        }

        public static func remove(
            _ path: borrowing Path.Borrowed
        ) throws(Microsoft.Windows.`32`.Kernel.Directory.Remove.Error) {
            try unsafe path.withUnsafePointer {
                ptr throws(Microsoft.Windows.`32`.Kernel.Directory.Remove.Error) in
                try remove(unsafePath: ptr)
            }
        }

        public static func remove(
            unsafePath: UnsafePointer<Path.Char>
        ) throws(Microsoft.Windows.`32`.Kernel.Directory.Remove.Error) {
            let wpath = UnsafeRawPointer(unsafePath).assumingMemoryBound(to: WCHAR.self)
            guard RemoveDirectoryW(wpath) else {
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
