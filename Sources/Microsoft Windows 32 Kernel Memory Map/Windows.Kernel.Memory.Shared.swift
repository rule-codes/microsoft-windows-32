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
            size: Microsoft.Windows.`32`.Kernel.File.Size,
            access: Memory.Shared.Access,
            options: Memory.Shared.Options = []
        ) throws(Memory.Shared.Error) -> Microsoft.Windows.`32`.Kernel.Descriptor {
            guard options.contains(.create) else {
                return try open(name: name, access: access)
            }

            var wideName = Array(name.utf16)
            wideName.append(0)

            var handle: UnsafeMutableRawPointer?
            var openError: Memory.Shared.Error?
            wideName.withUnsafeBufferPointer { buffer in
                do throws(Self.Error) {
                    unsafe handle = unsafe try create(
                        unsafeName: UnsafeRawPointer(buffer.nonEmptyBaseAddress).assumingMemoryBound(
                            to: WCHAR.self
                        ),
                        size: UInt64(size.underlying),
                        protection: access.protection
                    )
                } catch {
                    openError = error
                }
            }

            if let handle = unsafe handle {
                let error = Error::Error.captureLastError()
                if options.contains(.exclusive), GetLastError() == DWORD(ERROR_ALREADY_EXISTS) {
                    _ = unsafe CloseHandle(handle)
                    throw .open(error)
                }
                return Microsoft.Windows.`32`.Kernel.Descriptor(_rawValue: UInt(bitPattern: handle))
            }
            if let openError {
                throw openError
            }
            preconditionFailure("withUnsafeBufferPointer must set handle or openError")
        }

        public static func open(
            name: Swift.String,
            access: Memory.Shared.Access
        ) throws(Memory.Shared.Error) -> Microsoft.Windows.`32`.Kernel.Descriptor {
            var wideName = Array(name.utf16)
            wideName.append(0)

            var handle: UnsafeMutableRawPointer?
            var openError: Memory.Shared.Error?
            wideName.withUnsafeBufferPointer { buffer in
                do throws(Self.Error) {
                    unsafe handle = unsafe try open(
                        unsafeName: UnsafeRawPointer(buffer.nonEmptyBaseAddress).assumingMemoryBound(
                            to: WCHAR.self
                        ),
                        access: access.fileMapAccess
                    )
                } catch {
                    openError = error
                }
            }

            if let handle = unsafe handle {
                return Microsoft.Windows.`32`.Kernel.Descriptor(_rawValue: UInt(bitPattern: handle))
            }
            if let openError {
                throw openError
            }
            preconditionFailure("withUnsafeBufferPointer must set handle or openError")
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

        @inlinable
        @discardableResult
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the pointer is the Win32 call's own argument or result; this target is the system-call layer, and the layer above gives the safe forms.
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
