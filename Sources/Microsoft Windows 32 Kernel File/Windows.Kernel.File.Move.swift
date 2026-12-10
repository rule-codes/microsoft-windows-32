#if File && os(Windows)
    public import WinSDK

    extension Microsoft.Windows.`32`.Kernel.File.Move {

        @frozen public struct Options: OptionSet, Sendable {
            public let rawValue: DWORD

            public init(rawValue: DWORD) {
                self.rawValue = rawValue
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.File.Move.Options {

        public static let replaceExisting = Self(rawValue: DWORD(MOVEFILE_REPLACE_EXISTING))

        public static let writeThrough = Self(rawValue: DWORD(MOVEFILE_WRITE_THROUGH))

        public static let copyAllowed = Self(rawValue: DWORD(MOVEFILE_COPY_ALLOWED))

        public static let delayUntilReboot = Self(rawValue: DWORD(MOVEFILE_DELAY_UNTIL_REBOOT))
    }

    extension Microsoft.Windows.`32`.Kernel.File.Move {

        public static func move(
            from oldPath: borrowing Path,
            to newPath: borrowing Path,
            options: Options = []
        ) throws(Microsoft.Windows.`32`.Kernel.File.Move.Error) {
            try unsafe oldPath.view.withUnsafePointer {
                oldPtr throws(Microsoft.Windows.`32`.Kernel.File.Move.Error) in
                try unsafe newPath.view.withUnsafePointer {
                    newPtr throws(Microsoft.Windows.`32`.Kernel.File.Move.Error) in
                    unsafe try move(
                        from: oldPtr,
                        to: newPtr,
                        options: options
                    )
                }
            }
        }

        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the pointer is the Win32 call's own argument or result; this target is the system-call layer, and the layer above gives the safe forms.
        public static func move(
            from oldPath: UnsafePointer<Path.Char>,
            to newPath: UnsafePointer<Path.Char>,
            options: Options = []
        ) throws(Microsoft.Windows.`32`.Kernel.File.Move.Error) {
            let wOldPath = unsafe UnsafeRawPointer(oldPath).assumingMemoryBound(to: WCHAR.self)
            let wNewPath = unsafe UnsafeRawPointer(newPath).assumingMemoryBound(to: WCHAR.self)

            guard unsafe WinSDK.MoveFileExW(wOldPath, wNewPath, options.rawValue) else {
                throw .current()
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.File.Move.Error {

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

            case UInt32(ERROR_SHARING_VIOLATION):
                return .busy

            default:
                return .platform(Error::Error(code: .win32(win32Code)))
            }
        }
    }

#endif
