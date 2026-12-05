#if os(Windows)
    public import Error
    public import Memory
    public import Space
    public import WinSDK

    extension Memory.Map {

        package static func map(
            fd handle: UInt,
            length: Memory.Address.Count,
            protection: Protection,
            flags: Options,
            offset: Windows.`32`.Kernel.File.Offset = .zero
        ) throws(Memory.Map.Error) -> Memory.Address {
            // swift-linter:disable:next raw value access
            // REASON: the byte count checked as the integer that CreateFileMappingW and MapViewOfFile take; this literal layer mirrors those calls.
            guard length.underlying.rawValue > 0 else {
                throw .invalid(.length)
            }

            let isPrivate = flags.isPrivate

            let fileMappingProtect =
                isPrivate
                ? protection.windowsFileMapProtectCopyOnWrite
                : protection.windowsFileMapProtect
            let mappingHandle = CreateFileMappingW(
                Windows.`32`.Kernel.Descriptor.handle(from: handle),
                nil,
                fileMappingProtect,
                // swift-linter:disable:next raw value access
                // REASON: the mapping's end as the high DWORD that CreateFileMappingW takes; this literal layer mirrors that call.
                DWORD((offset.underlying + Int64(length.underlying.rawValue)) >> 32),
                // swift-linter:disable:next raw value access
                // REASON: the mapping's end as the low DWORD that CreateFileMappingW takes; this literal layer mirrors that call.
                DWORD((offset.underlying + Int64(length.underlying.rawValue)) & 0xFFFF_FFFF),
                nil
            )

            guard let mappingHandle, mappingHandle != INVALID_HANDLE_VALUE else {
                throw .map(Error::Error.captureLastError())
            }

            let desiredAccess =
                isPrivate
                ? protection.windowsMapViewAccessCopyOnWrite
                : protection.windowsMapViewAccess
            let baseAddress = MapViewOfFile(
                mappingHandle,
                desiredAccess,
                DWORD(offset.underlying >> 32),
                DWORD(offset.underlying & 0xFFFF_FFFF),
                // swift-linter:disable:next raw value access
                // REASON: the byte count as the SIZE_T that MapViewOfFile takes; this literal layer mirrors that call.
                SIZE_T(length.underlying.rawValue)
            )

            let mapError = Error::Error.captureLastError()

            _ = CloseHandle(mappingHandle)

            guard let baseAddress else {
                throw .map(mapError)
            }

            return unsafe Memory.Address(baseAddress)
        }

        public static func map(
            fd: borrowing Windows.`32`.Kernel.Descriptor,
            length: Memory.Address.Count,
            protection: Protection,
            flags: Options,
            offset: Windows.`32`.Kernel.File.Offset = .zero
        ) throws(Memory.Map.Error) -> Memory.Address {
            try map(
                fd: fd._rawValue,
                length: length,
                protection: protection,
                flags: flags,
                offset: offset
            )
        }

        public static func mapAnonymous(
            addr: Memory.Address? = nil,
            length: Memory.Address.Count,
            protection: Protection
        ) throws(Memory.Map.Error) -> Memory.Address {
            // swift-linter:disable:next raw value access
            // REASON: the byte count checked as the SIZE_T that VirtualAlloc takes; this literal layer mirrors that call.
            guard length.underlying.rawValue > 0 else {
                throw .invalid(.length)
            }

            let allocationType = DWORD(MEM_COMMIT | MEM_RESERVE)
            let result = unsafe VirtualAlloc(
                addr.map { UnsafeMutableRawPointer($0) },
                // swift-linter:disable:next raw value access
                // REASON: the byte count as the SIZE_T that VirtualAlloc takes; this literal layer mirrors that call.
                SIZE_T(length.underlying.rawValue),
                allocationType,
                protection.windowsVirtualProtect
            )

            guard let result else {
                throw .map(Error::Error.captureLastError())
            }

            return unsafe Memory.Address(result)
        }

        public static func unmap(
            addr: Memory.Address,
            length: Memory.Address.Count,
            isAnonymous: Bool = false
        ) throws(Memory.Map.Error) {
            let success: Bool
            success =
                if isAnonymous {
                    unsafe VirtualFree(UnsafeMutableRawPointer(addr), 0, DWORD(MEM_RELEASE))
                } else {
                    unsafe UnmapViewOfFile(addr.pointer)
                }

            guard success else {
                throw .unmap(Error::Error.captureLastError())
            }
        }

        public static func sync(
            addr: Memory.Address,
            length: Memory.Address.Count
        ) throws(Memory.Map.Error) {
            // swift-linter:disable:next raw value access
            // REASON: the byte count as the SIZE_T that FlushViewOfFile takes; this literal layer mirrors that call.
            guard unsafe FlushViewOfFile(addr.pointer, SIZE_T(length.underlying.rawValue)) else {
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
                unsafe VirtualProtect(
                    UnsafeMutableRawPointer(addr),
                    // swift-linter:disable:next raw value access
                    // REASON: the byte count as the SIZE_T that VirtualProtect takes; this literal layer mirrors that call.
                    SIZE_T(length.underlying.rawValue),
                    protection.windowsVirtualProtect,
                    &oldProtect
                )
            else {
                throw .protect(Error::Error.captureLastError())
            }
        }
    }

#endif
