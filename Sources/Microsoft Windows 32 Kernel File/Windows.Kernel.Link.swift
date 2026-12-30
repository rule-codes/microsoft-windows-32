#if File && os(Windows)
    internal import WinSDK
    internal import String

    extension Microsoft.Windows32.Kernel.Link {

        public static func create(
            source: borrowing Path,
            linkPath: borrowing Path
        ) throws(Microsoft.Windows32.Kernel.Link.Error) {
            try unsafe source.view.withUnsafePointer {
                sourcePtr throws(Microsoft.Windows32.Kernel.Link.Error) in
                try unsafe linkPath.view.withUnsafePointer {
                    linkPtr throws(Microsoft.Windows32.Kernel.Link.Error) in
                    unsafe try create(source: sourcePtr, linkPath: linkPtr)
                }
            }
        }

        @unsafe
        public static func create(
            source: UnsafePointer<Path.Char>,
            linkPath: UnsafePointer<Path.Char>
        ) throws(Microsoft.Windows32.Kernel.Link.Error) {
            let wSource = unsafe UnsafeRawPointer(source).assumingMemoryBound(to: WCHAR.self)
            let wLink = unsafe UnsafeRawPointer(linkPath).assumingMemoryBound(to: WCHAR.self)

            let linked = unsafe Microsoft.Windows32.Verbatim.withPath(wLink) { link in
                unsafe Microsoft.Windows32.Verbatim.withPath(wSource) { source in
                    unsafe CreateHardLinkW(link, source, nil)
                }
            }
            guard linked else {
                throw .current()
            }
        }
    }

    extension Microsoft.Windows32.Kernel.Link.Error {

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

            default:
                return .platform(Error::Error(code: .win32(win32Code)))
            }
        }
    }

#endif
