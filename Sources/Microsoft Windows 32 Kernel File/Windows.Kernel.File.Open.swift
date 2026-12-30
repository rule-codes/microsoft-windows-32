#if File && os(Windows)
    internal import WinSDK
    public import String

    extension Microsoft.Windows32.Kernel.File.Open {

        @inlinable
        public static func open(
            path: borrowing Path,
            mode: Microsoft.Windows32.Kernel.File.Open.Mode,
            permissions: Microsoft.Windows32.Kernel.File.Permissions = .standard,
            options: Microsoft.Windows32.Kernel.File.Open.Options
        ) throws(Microsoft.Windows32.Kernel.File.Open.Error) -> Microsoft.Windows32.Kernel.Descriptor {
            try unsafe path.view.withUnsafePointer {
                ptr throws(Microsoft.Windows32.Kernel.File.Open.Error) in
                unsafe try open(
                    unsafePath: ptr,
                    mode: mode,
                    permissions: permissions,
                    options: options
                )
            }
        }

        @unsafe
        public static func open(
            unsafePath: UnsafePointer<Path.Char>,
            mode: Microsoft.Windows32.Kernel.File.Open.Mode,
            permissions: Microsoft.Windows32.Kernel.File.Permissions = .standard,
            options: Microsoft.Windows32.Kernel.File.Open.Options
        ) throws(Microsoft.Windows32.Kernel.File.Open.Error) -> Microsoft.Windows32.Kernel.Descriptor {
            var desiredAccess = mode.windowsDesiredAccess

            if options.contains(.append) && mode.write {
                desiredAccess &= ~DWORD(GENERIC_WRITE)
                desiredAccess |=
                    DWORD(FILE_APPEND_DATA) | DWORD(FILE_WRITE_ATTRIBUTES) | DWORD(SYNCHRONIZE)
            }
            let shareMode: DWORD = DWORD(FILE_SHARE_READ | FILE_SHARE_WRITE | FILE_SHARE_DELETE)
            let creationDisposition = options.windowsCreationDisposition
            var flagsAndAttributes = options.windowsFlagsAndAttributesFull

            if (permissions & .ownerWrite) == .none && !mode.write {
                flagsAndAttributes |= DWORD(FILE_ATTRIBUTE_READONLY)
            }

            let wpath = unsafe UnsafeRawPointer(unsafePath).assumingMemoryBound(to: WCHAR.self)

            let handle = unsafe Microsoft.Windows32.Verbatim.withPath(wpath) { path in
                unsafe CreateFileW(
                    path,
                    desiredAccess,
                    shareMode,
                    nil,
                    creationDisposition,
                    flagsAndAttributes,
                    nil
                )
            }

            guard unsafe handle != INVALID_HANDLE_VALUE else {
                throw .current()
            }

            return Microsoft.Windows32.Kernel.Descriptor(_raw: UInt(bitPattern: handle))
        }
    }

    extension Microsoft.Windows32.Kernel.File.Open.Error {

        @usableFromInline
        internal static func current() -> Self {
            Self(code: Error::Error.captureLastError())
        }
    }

#endif
