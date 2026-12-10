#if File && os(Windows)
    public import WinSDK

    extension Microsoft.Windows.`32`.Kernel.File.Stats {

        internal init(_from info: BY_HANDLE_FILE_INFORMATION) {
            let size = (Int64(info.nFileSizeHigh) << 32) | Int64(info.nFileSizeLow)

            let type: Microsoft.Windows.`32`.Kernel.File.Stats.Kind
            type =
                if (info.dwFileAttributes & DWORD(FILE_ATTRIBUTE_REPARSE_POINT)) != 0 {
                    .link(.symbolic)
                } else if (info.dwFileAttributes & DWORD(FILE_ATTRIBUTE_DIRECTORY)) != 0 {
                    .directory
                } else {
                    .regular
                }

            var permissions: Microsoft.Windows.`32`.Kernel.File.Permissions = .standard
            if (info.dwFileAttributes & DWORD(FILE_ATTRIBUTE_READONLY)) != 0 {

                permissions = Microsoft.Windows.`32`.Kernel.File.Permissions(rawValue: 0o444)
            }
            if (info.dwFileAttributes & DWORD(FILE_ATTRIBUTE_DIRECTORY)) != 0 {

                permissions = permissions | Microsoft.Windows.`32`.Kernel.File.Permissions(rawValue: 0o111)
            }

            let inode = (UInt64(info.nFileIndexHigh) << 32) | UInt64(info.nFileIndexLow)

            self.init(
                size: Microsoft.Windows.`32`.Kernel.File.Size(size),
                type: type,
                permissions: permissions,
                uid: .root,
                gid: .root,
                inode: Microsoft.Windows.`32`.Kernel.Inode(inode),
                device: Microsoft.Windows.`32`.Kernel.Device(UInt64(info.dwVolumeSerialNumber)),
                linkCount: Microsoft.Windows.`32`.Kernel.Link.Count(
                    _unchecked: Cardinal(UInt(info.nNumberOfLinks))
                ),
                accessTime: Time::Time.Instant(_from: info.ftLastAccessTime),
                modificationTime: Time::Time.Instant(_from: info.ftLastWriteTime),
                changeTime: Time::Time.Instant(_from: info.ftLastWriteTime)
            )
        }
    }

    extension Microsoft.Windows.`32`.Kernel.File {

        package static func getStats(
            _ handle: UInt
        ) throws(Microsoft.Windows.`32`.Kernel.File.Stats.Error) -> Stats {
            var info = BY_HANDLE_FILE_INFORMATION()

            guard unsafe GetFileInformationByHandle(Microsoft.Windows.`32`.Kernel.Descriptor.handle(from: handle), &info)
            else {
                throw .platform(
                    Error::Error(code: Error::Error.captureLastError())
                )
            }

            return Stats(_from: info)
        }

        @inlinable
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the pointer is the Win32 call's own argument or result; this target is the system-call layer, and the layer above gives the safe forms.
        public static func getAttributes(
            path: UnsafePointer<UInt16>
        ) -> UInt32 {
            unsafe GetFileAttributesW(path)
        }

        package static func getSize(
            _ handle: UInt
        ) -> UInt64? {
            var size: LARGE_INTEGER = LARGE_INTEGER()
            guard unsafe GetFileSizeEx(Microsoft.Windows.`32`.Kernel.Descriptor.handle(from: handle), &size) else {
                return nil
            }
            return unsafe UInt64(bitPattern: size.QuadPart)
        }
    }

    extension Microsoft.Windows.`32`.Kernel.File {

        public static func getStats(
            _ descriptor: borrowing Microsoft.Windows.`32`.Kernel.Descriptor
        ) throws(Microsoft.Windows.`32`.Kernel.File.Stats.Error) -> Stats {
            try getStats(descriptor._rawValue)
        }

        public static func getSize(
            _ descriptor: borrowing Microsoft.Windows.`32`.Kernel.Descriptor
        ) -> UInt64? {
            getSize(descriptor._rawValue)
        }
    }

    extension Microsoft.Windows.`32`.Kernel.File {

        @inlinable
        public static func exists(path: borrowing Path) -> Bool {
            unsafe path.view.withUnsafePointer { ptr in
                let wpath = unsafe UnsafeRawPointer(ptr).assumingMemoryBound(to: WCHAR.self)
                return unsafe GetFileAttributesW(wpath) != INVALID_FILE_ATTRIBUTES
            }
        }

        @inlinable
        package static func exists(path: UnsafePointer<WCHAR>) -> Bool {
            unsafe GetFileAttributesW(path) != INVALID_FILE_ATTRIBUTES
        }

        @inlinable
        public static func getAttributes(path: borrowing Path) -> Attributes? {
            unsafe path.view.withUnsafePointer { ptr in
                let wpath = unsafe UnsafeRawPointer(ptr).assumingMemoryBound(to: WCHAR.self)
                let result = unsafe GetFileAttributesW(wpath)
                guard result != INVALID_FILE_ATTRIBUTES else {
                    return nil
                }
                return Attributes(rawValue: result)
            }
        }

        @inlinable
        public static func isDirectory(path: borrowing Path) -> Bool {
            guard let attrs = getAttributes(path: path) else {
                return false
            }
            return attrs.contains(.directory)
        }

        @inlinable
        public static func isRegularFile(path: borrowing Path) -> Bool {
            guard let attrs = getAttributes(path: path) else {
                return false
            }
            return !attrs.contains(.directory) && !attrs.contains(.reparsePoint)
        }
    }

    extension Microsoft.Windows.`32`.Kernel.File {

        @frozen public enum Kind: DWORD, Sendable {

            case unknown = 0x0000

            case disk = 0x0001

            case char = 0x0002

            case pipe = 0x0003
        }

        @inlinable
        package static func getType(
            _ handle: UInt
        ) -> Kind {
            let type = unsafe GetFileType(Microsoft.Windows.`32`.Kernel.Descriptor.handle(from: handle))
            return Kind(rawValue: type) ?? .unknown
        }

        public static func getType(
            _ descriptor: borrowing Microsoft.Windows.`32`.Kernel.Descriptor
        ) -> Kind {
            getType(descriptor._rawValue)
        }
    }

#endif
