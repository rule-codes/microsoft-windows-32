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
    import Microsoft_Windows_32_Kernel_Process
    import Microsoft_Windows_32_Kernel_Socket
    import Microsoft_Windows_32_Kernel_System
    import Microsoft_Windows_32_Kernel_Thread
    import Microsoft_Windows_32_Kernel_Time
    @testable import Microsoft_Windows_32_Kernel_Memory_Map
    import Error
    import Memory

    extension Memory.Map {
        enum Test {
            @Suite struct Unit {}
            @Suite struct EdgeCase {}
            @Suite struct Integration {}
            @Suite(.serialized) struct Performance {}
        }
    }

    extension Memory.Map.Test.Unit {
        @Test
        func `Memory.Map namespace exists`() {
            _ = Memory.Map.self
        }

        @Test
        func `Memory.Map.Protection type exists`() {
            _ = Memory.Map.Protection.self
        }

        @Test
        func `Memory.Map.Options type exists`() {
            _ = Memory.Map.Options.self
        }
    }

    extension Memory.Map.Test.Unit {
        @Test
        func `Protection.read exists`() {
            let prot = Memory.Map.Protection.read
            #expect(prot.contains(.read))
        }

        @Test
        func `Protection.write exists`() {
            let prot = Memory.Map.Protection.write
            #expect(prot.contains(.write))
        }

        @Test
        func `Protection.execute exists`() {
            let prot = Memory.Map.Protection.execute
            #expect(prot.contains(.execute))
        }

        @Test
        func `Protection.readWrite exists`() {
            let prot = Memory.Map.Protection.readWrite
            #expect(prot.contains(.read))
            #expect(prot.contains(.write))
        }

        @Test
        func `Protection.readExecute exists`() {
            let prot = Memory.Map.Protection.readExecute
            #expect(prot.contains(.read))
            #expect(prot.contains(.execute))
        }
    }

    extension Memory.Map.Test.Unit {
        @Test
        func `Protection.read converts to PAGE_READONLY`() {
            let prot = Memory.Map.Protection.read
            #expect(prot.windowsVirtualProtect == DWORD(PAGE_READONLY))
        }

        @Test
        func `Protection.readWrite converts to PAGE_READWRITE`() {
            let prot = Memory.Map.Protection.readWrite
            #expect(prot.windowsVirtualProtect == DWORD(PAGE_READWRITE))
        }

        @Test
        func `Protection.execute converts to PAGE_EXECUTE`() {
            let prot = Memory.Map.Protection.execute
            #expect(prot.windowsVirtualProtect == DWORD(PAGE_EXECUTE))
        }

        @Test
        func `Protection.readExecute converts to PAGE_EXECUTE_READ`() {
            let prot = Memory.Map.Protection.readExecute
            #expect(prot.windowsVirtualProtect == DWORD(PAGE_EXECUTE_READ))
        }

        @Test
        func `Empty protection converts to PAGE_NOACCESS`() {
            let prot: Memory.Map.Protection = []
            #expect(prot.windowsVirtualProtect == DWORD(PAGE_NOACCESS))
        }
    }

    extension Memory.Map.Test.Unit {
        @Test
        func `mapAnonymous with zero length throws`() {
            #expect(throws: Memory.Map.Error.self) {
                _ = try Memory.Map.mapAnonymous(
                    length: Memory.Address.Count(UInt(0)),
                    protection: .readWrite
                )
            }
        }

        @Test
        func `mapAnonymous with valid length succeeds`() throws {
            let pageSize = Memory.Allocation.systemPageSize()
            let addr = try Memory.Map.mapAnonymous(
                length: Memory.Address.Count(pageSize),
                protection: .readWrite
            )

            try Memory.Map.Anonymous.unmap(
                addr: addr,
                length: Memory.Address.Count(pageSize)
            )
        }
    }

    extension Memory.Map.Test.Unit {
        @Test
        func `Protection.readWrite converts to PAGE_WRITECOPY for a private mapping object`() {
            let prot = Memory.Map.Protection.readWrite
            #expect(prot.windowsFileMapProtectCopyOnWrite == DWORD(PAGE_WRITECOPY))
        }

        @Test
        func
            `Protection.readExecute converts to PAGE_EXECUTE_WRITECOPY for a private mapping object`()
        {
            let prot = Memory.Map.Protection.readExecute
            #expect(prot.windowsFileMapProtectCopyOnWrite == DWORD(PAGE_EXECUTE_WRITECOPY))
        }

        @Test
        func `Protection.read converts to FILE_MAP_COPY for a private view`() {
            let prot = Memory.Map.Protection.read
            #expect(prot.windowsMapViewAccessCopyOnWrite == DWORD(FILE_MAP_COPY))
        }

        @Test
        func `Protection.readExecute adds FILE_MAP_EXECUTE to a private view`() {
            let prot = Memory.Map.Protection.readExecute
            let access = prot.windowsMapViewAccessCopyOnWrite
            #expect(access & DWORD(FILE_MAP_COPY) != 0)
            #expect(access & DWORD(FILE_MAP_EXECUTE) != 0)
        }

        @Test
        func `Private mapping conversion differs from shared for the same protection`() {

            let prot = Memory.Map.Protection.readWrite
            #expect(prot.windowsFileMapProtect != prot.windowsFileMapProtectCopyOnWrite)
            #expect(prot.windowsMapViewAccess != prot.windowsMapViewAccessCopyOnWrite)
        }
    }

    extension Memory.Map.Test.Unit {
        @Test
        func `Options.private is recognized as private, not shared`() {
            let flags = Memory.Map.Options.private
            #expect(flags.isPrivate)
            #expect(!flags.isShared)
        }

        @Test
        func `Options.shared is recognized as shared, not private`() {
            let flags = Memory.Map.Options.shared
            #expect(flags.isShared)
            #expect(!flags.isPrivate)
        }
    }

    extension Memory.Map.Test.EdgeCase {
        @Test
        func `Protection can be combined`() {
            let prot = Memory.Map.Protection.read | .write
            #expect(prot.contains(.read))
            #expect(prot.contains(.write))
        }

        @Test
        func `map with zero length throws .invalid(.length)`() {
            let invalid = Kernel.Descriptor.invalid

            do {
                _ = try Memory.Map.map(
                    fd: invalid,
                    length: Memory.Address.Count(UInt(0)),
                    protection: .read,
                    flags: .shared
                )
                Issue.record("Expected error")
            } catch let error {
                if case .invalid(.length) = error {

                } else {
                    Issue.record("Expected .invalid(.length), got \(error)")
                }
            }
        }

        @Test
        func `shared memory of a negative size is refused`() {
            #expect(throws: Memory.Shared.Error.open(.win32(DWORD(ERROR_INVALID_PARAMETER)))) {
                _ = try Memory.Shared.open(
                    name: "rule-codes-negative-\(GetCurrentProcessId())",
                    size: Kernel.File.Size(-1),
                    access: .both,
                    options: .create
                )
            }
        }

        @Test
        func `exclusive shared memory is created once`() throws {
            let name = "rule-codes-exclusive-\(GetCurrentProcessId())"
            let held = try Memory.Shared.open(name: name, size: .kilobyte, access: .both, options: [.create, .exclusive])
            #expect(throws: Memory.Shared.Error.open(.win32(DWORD(ERROR_ALREADY_EXISTS)))) {
                _ = try Memory.Shared.open(name: name, size: .kilobyte, access: .both, options: [.create, .exclusive])
            }
            let opened = try Memory.Shared.open(name: name, access: .read)
            let isOpen = opened.isValid
            #expect(isOpen)
            _ = consume held
        }
    }

    extension Memory.Map.Test.EdgeCase {
        @Test
        func `a file mapping with a negative offset is refused`() {
            #expect(throws: Memory.Map.Error.invalid(.offset)) {
                _ = try Memory.Map.map(
                    fd: Kernel.Descriptor.invalid,
                    length: Memory.Address.Count(UInt(4096)),
                    protection: .read,
                    offset: Kernel.File.Offset(-1),
                    flags: .shared
                )
            }
        }

        @Test
        func `a file mapping whose end no number holds is refused`() {
            #expect(throws: Memory.Map.Error.invalid(.length)) {
                _ = try Memory.Map.map(
                    fd: Kernel.Descriptor.invalid,
                    length: Memory.Address.Count(UInt.max),
                    protection: .read,
                    offset: Kernel.File.Offset(65_536),
                    flags: .shared
                )
            }
        }

        @Test
        func `a file mapping longer than any file throws`() {
            #expect(throws: Memory.Map.Error.self) {
                _ = try Memory.Map.map(
                    fd: Kernel.Descriptor.invalid,
                    length: Memory.Address.Count(UInt.max),
                    protection: .read,
                    flags: .shared
                )
            }
        }

        @Test
        func `the null address is refused by every call, not a crash`() {
            let length = Memory.Address.Count(UInt(4096))
            #expect(throws: Memory.Map.Error.self) { try Memory.Map.unmap(addr: .zero, length: length) }
            #expect(throws: Memory.Map.Error.self) { try Memory.Map.sync(addr: .zero, length: length) }
            #expect(throws: Memory.Map.Error.self) { try Memory.Map.sync(.zero, length: length) }
            #expect(throws: Memory.Map.Error.self) { try Memory.Map.protect(addr: .zero, length: length, protection: .read) }
            #expect(throws: Memory.Map.Error.self) { try Memory.Map.Anonymous.unmap(addr: .zero, length: length) }
            #expect(throws: Memory.Map.Error.self) { try Memory.Allocation.free(addr: .zero) }
        }

        @Test
        func `memory asked at the null address stands where the system chooses`() throws {
            let size = Memory.Address.Count(UInt(4096))
            let mapped = try Memory.Map.mapAnonymous(addr: .zero, length: size, protection: .readWrite)
            #expect(mapped != .zero)
            try Memory.Allocation.free(addr: mapped)
            let allocated = try Memory.Allocation.allocate(addr: .zero, size: size, protection: .readWrite)
            #expect(allocated != .zero)
            try Memory.Allocation.free(addr: allocated)
        }
    }
#endif
