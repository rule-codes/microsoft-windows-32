#if MemoryMap && os(Windows)
    internal import Error
    public import Memory
    public import Space
    internal import WinSDK

    extension Memory.Map {

        package static func map(
            fd handle: UInt,
            length: Memory.Address.Count,
            protection: Protection,
            offset: Microsoft.Windows32.Kernel.File.Offset = .zero,
            flags: Options
        ) throws(Memory.Map.Error) -> Memory.Address {
            guard UInt(length) > 0 else {
                throw .invalid(.length)
            }
            guard let start = UInt64(exactly: offset.underlying) else {
                throw .invalid(.offset)
            }
            let (end, overflow) = start.addingReportingOverflow(UInt64(UInt(length)))
            guard !overflow else {
                throw .invalid(.length)
            }

            let isPrivate = flags.isPrivate

            let fileMappingProtect =
                isPrivate
                ? protection.windowsFileMapProtectCopyOnWrite
                : protection.windowsFileMapProtect
            let mappingHandle = unsafe WinSDK.CreateFileMappingW(
                Microsoft.Windows32.Kernel.Descriptor.handle(from: handle),
                nil,
                fileMappingProtect,
                DWORD(end >> 32),
                DWORD(end & 0xFFFF_FFFF),
                nil
            )

            guard let mappingHandle = unsafe mappingHandle, unsafe mappingHandle != INVALID_HANDLE_VALUE else {
                throw .map(Error::Error.captureLastError())
            }

            let desiredAccess =
                isPrivate
                ? protection.windowsMapViewAccessCopyOnWrite
                : protection.windowsMapViewAccess
            let baseAddress = unsafe WinSDK.MapViewOfFile(
                mappingHandle,
                desiredAccess,
                DWORD(start >> 32),
                DWORD(start & 0xFFFF_FFFF),
                SIZE_T(UInt(length))
            )

            let failure = Error::Error.captureLastError()

            _ = unsafe CloseHandle(mappingHandle)

            guard let baseAddress = unsafe baseAddress else {
                throw .map(failure)
            }

            return unsafe Memory.Address(baseAddress)
        }

        public static func map(
            fd: borrowing Microsoft.Windows32.Kernel.Descriptor,
            length: Memory.Address.Count,
            protection: Protection,
            offset: Microsoft.Windows32.Kernel.File.Offset = .zero,
            flags: Options
        ) throws(Memory.Map.Error) -> Memory.Address {
            try map(
                fd: fd._rawValue,
                length: length,
                protection: protection,
                offset: offset,
                flags: flags
            )
        }

        public static func mapAnonymous(
            addr: Memory.Address? = nil,
            length: Memory.Address.Count,
            protection: Protection
        ) throws(Memory.Map.Error) -> Memory.Address {
            guard UInt(length) > 0 else {
                throw .invalid(.length)
            }

            let allocationType = DWORD(MEM_COMMIT | MEM_RESERVE)
            let result = unsafe WinSDK.VirtualAlloc(
                addr.flatMap { unsafe $0.location },
                SIZE_T(UInt(length)),
                allocationType,
                protection.windowsVirtualProtect
            )

            guard let result = unsafe result else {
                throw .map(Error::Error.captureLastError())
            }

            return unsafe Memory.Address(result)
        }

        public static func unmap(
            addr: Memory.Address,
            length: Memory.Address.Count
        ) throws(Memory.Map.Error) {
            guard unsafe WinSDK.UnmapViewOfFile(addr.location) else {
                throw .unmap(Error::Error.captureLastError())
            }
        }

        public static func sync(
            addr: Memory.Address,
            length: Memory.Address.Count
        ) throws(Memory.Map.Error) {
            guard unsafe WinSDK.FlushViewOfFile(addr.location, SIZE_T(UInt(length))) else {
                throw .sync(Error::Error.captureLastError())
            }
        }

        public static func protect(
            addr: Memory.Address,
            length: Memory.Address.Count,
            protection: Protection
        ) throws(Memory.Map.Error) {
            var oldProtect: DWORD = 0
            guard
                unsafe WinSDK.VirtualProtect(
                    addr.location,
                    SIZE_T(UInt(length)),
                    protection.windowsVirtualProtect,
                    &oldProtect
                )
            else {
                throw .protect(Error::Error.captureLastError())
            }
        }
    }

#endif
