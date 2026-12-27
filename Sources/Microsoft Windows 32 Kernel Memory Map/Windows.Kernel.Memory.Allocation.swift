#if MemoryMap && os(Windows)
    internal import Error
    public import Memory
    internal import WinSDK

    extension Memory.Allocation {

        public static func allocate(
            addr: Memory.Address? = nil,
            size: Memory.Address.Count,
            protection: Memory.Map.Protection
        ) throws(Memory.Map.Error) -> Memory.Address {
            try _allocate(addr: addr, size: Int(clamping: size.underlying), protection: protection)
        }

        package static func _allocate(
            addr: Memory.Address? = nil,
            size: Int,
            protection: Memory.Map.Protection
        ) throws(Memory.Map.Error) -> Memory.Address {
            guard size > 0 else {
                throw .invalid(.length)
            }

            let result = unsafe VirtualAlloc(
                addr.flatMap { unsafe $0.location },
                SIZE_T(size),
                DWORD(MEM_COMMIT | MEM_RESERVE),
                protection.windowsVirtualProtect
            )

            guard let result = unsafe result else {
                throw .map(Error::Error.captureLastError())
            }

            return unsafe Memory.Address(result)
        }

        public static func free(
            addr: Memory.Address
        ) throws(Memory.Map.Error) {
            guard unsafe VirtualFree(addr.location, 0, DWORD(MEM_RELEASE)) else {
                throw .unmap(Error::Error.captureLastError())
            }
        }

        public static func allocateAligned(
            size: Memory.Address.Count,
            alignment: Memory.Alignment,
            protection: Memory.Map.Protection
        ) throws(Memory.Map.Error) -> Memory.Address {
            let magnitude: Int
            do throws(Memory.Alignment.Error) {
                magnitude = try alignment.magnitude()
            } catch {
                throw .invalid(.alignment)
            }
            return try _allocateAligned(
                size: Int(clamping: size.underlying),
                alignment: magnitude,
                protection: protection
            )
        }

        package static func _allocateAligned(
            size: Int,
            alignment: Int,
            protection: Memory.Map.Protection
        ) throws(Memory.Map.Error) -> Memory.Address {

            guard size > 0 else {
                throw .invalid(.length)
            }
            guard alignment > 0, alignment & (alignment - 1) == 0 else {
                throw .invalid(.alignment)
            }

            var info = unsafe SYSTEM_INFO()
            unsafe GetSystemInfo(&info)

            if unsafe alignment <= Int(info.dwAllocationGranularity) {
                return try _allocate(size: size, protection: protection)
            }

            let (span, overflow) = size.addingReportingOverflow(alignment)
            guard !overflow else {
                throw .invalid(.length)
            }

            for _ in 0..<16 {
                let reservation = unsafe VirtualAlloc(
                    nil,
                    SIZE_T(span),
                    DWORD(MEM_RESERVE),
                    DWORD(PAGE_NOACCESS)
                )
                guard let reservation = unsafe reservation else {
                    throw .map(Error::Error.captureLastError())
                }

                let aligned = unsafe reservation.alignedUp(toMultipleOf: alignment)
                _ = unsafe VirtualFree(reservation, 0, DWORD(MEM_RELEASE))

                let result = unsafe VirtualAlloc(
                    aligned,
                    SIZE_T(size),
                    DWORD(MEM_COMMIT | MEM_RESERVE),
                    protection.windowsVirtualProtect
                )
                if let result = unsafe result {
                    return unsafe Memory.Address(result)
                }
            }

            throw .map(Error::Error.captureLastError())
        }

        public static func systemPageSize() -> UInt {
            var sysInfo = unsafe SYSTEM_INFO()
            unsafe GetSystemInfo(&sysInfo)
            return unsafe UInt(sysInfo.dwPageSize)
        }

        public static var system: Memory.Allocation.Granularity {
            var sysInfo = unsafe SYSTEM_INFO()
            unsafe GetSystemInfo(&sysInfo)
            let granularity = unsafe Int(sysInfo.dwAllocationGranularity)

            do {
                return Memory.Allocation.Granularity(try Memory.Alignment(Cardinal(UInt(clamping: granularity))))
            } catch {
                preconditionFailure("System allocation granularity is not a valid alignment")
            }
        }
    }

#endif
