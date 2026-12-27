#if Kernel && os(Windows)
    import WinSDK
    import Testing

    @testable import Microsoft_Windows_32_Kernel
    import Microsoft_Windows_32_Kernel_Clock
    import Microsoft_Windows_32_Kernel_Lock
    import Microsoft_Windows_32_Kernel_Console
    import Microsoft_Windows_32_Kernel_Directory
    import Microsoft_Windows_32_Kernel_Environment
    import Microsoft_Windows_32_Kernel_File
    import Microsoft_Windows_32_Kernel_IO
    import Microsoft_Windows_32_Kernel_Terminal
    import Microsoft_Windows_32_Kernel_Memory_Map
    import Microsoft_Windows_32_Kernel_Process
    import Microsoft_Windows_32_Kernel_Socket
    import Microsoft_Windows_32_Kernel_System
    import Microsoft_Windows_32_Kernel_Thread
    import Microsoft_Windows_32_Kernel_Time
    import Error
    import Memory

    extension Memory.Allocation {
        enum Test {
            @Suite struct Unit {}
            @Suite struct EdgeCase {}
            @Suite struct Integration {}
            @Suite(.serialized) struct Performance {}
        }
    }

    extension Memory.Allocation.Test.Unit {
        @Test
        func `Memory.Allocation namespace exists`() {
            _ = Memory.Allocation.self
        }

        @Test
        func `Memory.Allocation.Error type exists`() {
            _ = Memory.Allocation.Error.self
        }
    }

    extension Memory.Allocation.Test.Unit {
        @Test
        func `systemPageSize returns non-zero`() {
            let pageSize = Memory.Allocation.systemPageSize()
            #expect(pageSize > 0)
        }

        @Test
        func `systemPageSize is typically 4096`() {
            let pageSize = Memory.Allocation.systemPageSize()

            #expect(pageSize >= 4096)
            #expect(pageSize <= 65536)
        }

        @Test
        func `system granularity exists`() {
            let granularity = Memory.Allocation.system
            #expect(granularity.underlying >= .byte)
        }
    }

    extension Memory.Allocation.Test.Unit {
        @Test
        func `allocate with zero size throws invalid length`() {
            #expect(throws: Memory.Map.Error.self) {
                _ = try Memory.Allocation.allocate(
                    size: Memory.Address.Count(UInt(0)),
                    protection: .readWrite
                )
            }
        }

        @Test
        func `allocate with valid size succeeds`() throws {
            let pageSize = Int(Memory.Allocation.systemPageSize())
            let addr = try Memory.Allocation.allocate(
                size: Memory.Address.Count(UInt(pageSize)),
                protection: .readWrite
            )

            try Memory.Allocation.free(addr: addr)
        }

        @Test
        func `allocate and free round-trip`() throws {
            let pageSize = Int(Memory.Allocation.systemPageSize())

            for _ in 0..<10 {
                let addr = try Memory.Allocation.allocate(
                    size: Memory.Address.Count(UInt(pageSize)),
                    protection: .readWrite
                )
                try Memory.Allocation.free(addr: addr)
            }
        }
    }

    extension Memory.Allocation.Test.Unit {
        @Test
        func `Error.exhausted exists`() {
            let error = Memory.Allocation.Error.exhausted
            #expect(error == .exhausted)
        }
    }

    extension Memory.Allocation.Test.EdgeCase {
        @Test
        func `allocate large size`() throws {

            let size = 1024 * 1024
            let addr = try Memory.Allocation.allocate(
                size: Memory.Address.Count(UInt(size)),
                protection: .readWrite
            )

            try Memory.Allocation.free(addr: addr)
        }
    }

    extension Memory.Allocation.Test.Integration {
        @Test
        func `allocateAligned above the allocation granularity succeeds and is aligned`() throws {
            var info = unsafe SYSTEM_INFO()
            unsafe GetSystemInfo(&info)
            let alignment = unsafe Int(info.dwAllocationGranularity) * 2
            let size = unsafe Int(info.dwPageSize)

            for _ in 0..<32 {
                let address = try Memory.Allocation.allocateAligned(
                    size: Memory.Address.Count(UInt(size)),
                    alignment: try Memory.Alignment(Cardinal(UInt(alignment))),
                    protection: .readWrite
                )
                unsafe #expect(Int(bitPattern: UnsafeRawPointer(unchecked: address)) % alignment == 0)
                try Memory.Allocation.free(addr: address)
            }
        }
    }

#endif
