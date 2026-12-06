#if File && os(Windows)
    public import WinSDK

    extension Microsoft.Windows.`32`.Kernel.File.Delete {

        public static func delete(
            path: borrowing Path
        ) throws(Microsoft.Windows.`32`.Kernel.File.Delete.Error) {
            try unsafe path.view.withUnsafePointer {
                ptr throws(Microsoft.Windows.`32`.Kernel.File.Delete.Error) in
                try delete(unsafePath: ptr)
            }
        }

        public static func delete(
            unsafePath: UnsafePointer<Path.Char>
        ) throws(Microsoft.Windows.`32`.Kernel.File.Delete.Error) {
            let wpath = UnsafeRawPointer(unsafePath).assumingMemoryBound(to: WCHAR.self)
            guard DeleteFileW(wpath) else {
                throw .current()
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.File.Delete.Error {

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

            case UInt32(ERROR_SHARING_VIOLATION):
                return .busy

            default:
                return .platform(Error::Error(code: .win32(win32Code)))
            }
        }
    }

#endif
