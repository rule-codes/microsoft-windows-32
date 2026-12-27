#if MemoryMap && os(Windows)
    internal import Error
    public import Memory
    public import WinSDK

    extension Memory.Shared {

        package static func create(
            unsafeName: UnsafePointer<WCHAR>,
            size: UInt64,
            protection: Memory.Map.Protection
        ) throws(Memory.Shared.Error) -> HANDLE {
            let sizeHigh = DWORD(size >> 32)
            let sizeLow = DWORD(size & 0xFFFF_FFFF)

            let handle = unsafe CreateFileMappingW(
                INVALID_HANDLE_VALUE,
                nil,
                protection.windowsFileMapProtect,
                sizeHigh,
                sizeLow,
                unsafeName
            )

            guard let handle = unsafe handle, unsafe handle != INVALID_HANDLE_VALUE else {
                throw .open(Error::Error.captureLastError())
            }

            return unsafe handle
        }

        package static func open(
            unsafeName: UnsafePointer<WCHAR>,
            access: DWORD
        ) throws(Memory.Shared.Error) -> HANDLE {
            let handle = unsafe OpenFileMappingW(
                access,
                false,
                unsafeName
            )

            guard let handle = unsafe handle, unsafe handle != INVALID_HANDLE_VALUE else {
                throw .open(Error::Error.captureLastError())
            }

            return unsafe handle
        }

        @inlinable
        package static func close(_ handle: HANDLE) {
            _ = unsafe CloseHandle(handle)
        }
    }

    extension Memory.Shared {

        public static func open(
            name: Swift.String,
            size: Microsoft.Windows32.Kernel.File.Size,
            access: Memory.Shared.Access,
            options: Memory.Shared.Options = []
        ) throws(Memory.Shared.Error) -> Microsoft.Windows32.Kernel.Descriptor {
            guard options.contains(.create) else {
                return try open(name: name, access: access)
            }

            guard let size = UInt64(exactly: size.underlying) else {
                throw .open(.win32(DWORD(ERROR_INVALID_PARAMETER)))
            }

            let created: Swift.Result<(handle: UInt, code: DWORD), Memory.Shared.Error> = name.withCString(encodedAs: UTF16.self) {
                unsafeName in
                do throws(Memory.Shared.Error) {
                    let handle = unsafe try create(unsafeName: unsafeName, size: size, protection: access.protection)
                    return .success((UInt(bitPattern: handle), GetLastError()))
                } catch {
                    return .failure(error)
                }
            }
            let (handle, code) = try created.get()
            let descriptor = Microsoft.Windows32.Kernel.Descriptor(_rawValue: handle)
            if options.contains(.exclusive), code == DWORD(ERROR_ALREADY_EXISTS) {
                throw .open(.win32(code))
            }
            return descriptor
        }

        public static func open(
            name: Swift.String,
            access: Memory.Shared.Access
        ) throws(Memory.Shared.Error) -> Microsoft.Windows32.Kernel.Descriptor {
            let opened: Swift.Result<UInt, Memory.Shared.Error> = name.withCString(encodedAs: UTF16.self) { unsafeName in
                do throws(Memory.Shared.Error) {
                    return .success(UInt(bitPattern: unsafe try open(unsafeName: unsafeName, access: access.fileMapAccess)))
                } catch {
                    return .failure(error)
                }
            }
            return Microsoft.Windows32.Kernel.Descriptor(_rawValue: try opened.get())
        }
    }

    extension Memory.Shared {

        package static func map(
            _ handle: HANDLE,

            access: UInt32 = 0xF001F,
            offset: UInt64 = 0,
            size: Int = 0
        ) throws(Memory.Shared.Error) -> UnsafeMutableRawPointer {
            let offsetHigh = DWORD(offset >> 32)
            let offsetLow = DWORD(offset & 0xFFFF_FFFF)

            guard
                let ptr = unsafe MapViewOfFile(
                    handle,
                    access,
                    offsetHigh,
                    offsetLow,
                    SIZE_T(size)
                )
            else {
                throw .open(Error::Error.captureLastError())
            }

            return unsafe ptr
        }

        @unsafe
        @inlinable
        @discardableResult
        public static func unmap(_ address: UnsafeMutableRawPointer) -> Bool {
            unsafe UnmapViewOfFile(address)
        }
    }

    extension Memory.Shared.Access {

        @usableFromInline
        internal var fileMapAccess: DWORD {
            (read ? DWORD(FILE_MAP_READ) : 0) | (write ? DWORD(FILE_MAP_WRITE) : 0)
        }

        @usableFromInline
        internal var protection: Memory.Map.Protection {
            write ? .readWrite : .read
        }
    }

#endif
