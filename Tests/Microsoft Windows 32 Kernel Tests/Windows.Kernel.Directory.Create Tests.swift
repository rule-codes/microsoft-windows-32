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
    import Path
    import Clock
    import Random
    import CPU
    import Memory

    extension Microsoft.Windows32.Kernel.Directory.Create {
        enum Test {
            @Suite struct Unit {}
            @Suite struct EdgeCase {}
            @Suite struct Integration {}
            @Suite(.serialized) struct Performance {}
        }
    }

    extension Microsoft.Windows32.Kernel.Directory.Create.Test.Unit {
        @Test
        func `Mkdir namespace exists`() {
            _ = Microsoft.Windows32.Kernel.Directory.Create.self
        }
    }

    extension Microsoft.Windows32.Kernel.Directory.Create.Test.Unit {
        @Test
        func `Error.notFound maps from PATH_NOT_FOUND`() {
            let error = Kernel.Directory.Create.Error.current(
                from: UInt32(ERROR_PATH_NOT_FOUND)
            )
            if case .notFound = error {

            } else {
                Issue.record("Expected .notFound, got \(error)")
            }
        }

        @Test
        func `Error.permission maps from ACCESS_DENIED`() {
            let error = Kernel.Directory.Create.Error.current(
                from: UInt32(ERROR_ACCESS_DENIED)
            )
            if case .permission = error {

            } else {
                Issue.record("Expected .permission, got \(error)")
            }
        }

        @Test
        func `Error.exists maps from FILE_EXISTS`() {
            let error = Kernel.Directory.Create.Error.current(
                from: UInt32(ERROR_FILE_EXISTS)
            )
            if case .exists = error {

            } else {
                Issue.record("Expected .exists, got \(error)")
            }
        }

        @Test
        func `Error.exists maps from ALREADY_EXISTS`() {
            let error = Kernel.Directory.Create.Error.current(
                from: UInt32(ERROR_ALREADY_EXISTS)
            )
            if case .exists = error {

            } else {
                Issue.record("Expected .exists, got \(error)")
            }
        }

        @Test
        func `Error.noSpace maps from DISK_FULL`() {
            let error = Kernel.Directory.Create.Error.current(
                from: UInt32(ERROR_DISK_FULL)
            )
            if case .noSpace = error {

            } else {
                Issue.record("Expected .noSpace, got \(error)")
            }
        }
    }

    extension Microsoft.Windows32.Kernel.Directory.Create.Test.EdgeCase {
        @Test
        func `Permissions.standardDirectory exists`() {
            let perms = Kernel.File.Permissions.standardDirectory
            #expect((perms & .ownerRead) == .ownerRead)
            #expect((perms & .ownerWrite) == .ownerWrite)
            #expect((perms & .ownerExecute) == .ownerExecute)
        }
    }

#endif

#if Kernel
    import Microsoft_Windows_32_Kernel
    import Error
    import Testing

    @Suite struct `Windows.Kernel.Directory.Create Tests` {
        @Test
        func `describes each case`() {
            #expect(Microsoft.Windows32.Kernel.Directory.Create.Error.notFound.description == "path component not found")
            #expect(Microsoft.Windows32.Kernel.Directory.Create.Error.permission.description == "permission denied")
            #expect(Microsoft.Windows32.Kernel.Directory.Create.Error.exists.description == "path already exists")
            #expect(Microsoft.Windows32.Kernel.Directory.Create.Error.notDirectory.description == "path component is not a directory")
            #expect(Microsoft.Windows32.Kernel.Directory.Create.Error.readOnly.description == "read-only filesystem")
            #expect(Microsoft.Windows32.Kernel.Directory.Create.Error.noSpace.description == "no space left on device")
            #expect(Microsoft.Windows32.Kernel.Directory.Create.Error.loop.description == "too many symbolic links")
            #expect(Microsoft.Windows32.Kernel.Directory.Create.Error.nameTooLong.description == "path name too long")
        }

        @Test
        func `describes each wrapped error`() {
            let platform = Error::Error(code: .win32(5))
            #expect(Microsoft.Windows32.Kernel.Directory.Create.Error.platform(platform).description == "\(platform)")
        }

    }
#endif
