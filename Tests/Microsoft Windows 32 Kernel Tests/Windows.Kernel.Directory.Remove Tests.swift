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

    extension Microsoft.Windows32.Kernel.Directory.Remove {
        enum Test {
            @Suite struct Unit {}
            @Suite struct EdgeCase {}
            @Suite struct Integration {}
            @Suite(.serialized) struct Performance {}
        }
    }

    extension Microsoft.Windows32.Kernel.Directory.Remove.Test.Unit {
        @Test
        func `Rmdir namespace exists`() {
            _ = Microsoft.Windows32.Kernel.Directory.Remove.self
        }
    }

    extension Microsoft.Windows32.Kernel.Directory.Remove.Test.Unit {
        @Test
        func `Error.notFound maps from FILE_NOT_FOUND`() {
            let error = Kernel.Directory.Remove.Error.current(
                from: UInt32(ERROR_FILE_NOT_FOUND)
            )
            if case .notFound = error {

            } else {
                Issue.record("Expected .notFound, got \(error)")
            }
        }

        @Test
        func `Error.notFound maps from PATH_NOT_FOUND`() {
            let error = Kernel.Directory.Remove.Error.current(
                from: UInt32(ERROR_PATH_NOT_FOUND)
            )
            if case .notFound = error {

            } else {
                Issue.record("Expected .notFound, got \(error)")
            }
        }

        @Test
        func `Error.permission maps from ACCESS_DENIED`() {
            let error = Kernel.Directory.Remove.Error.current(
                from: UInt32(ERROR_ACCESS_DENIED)
            )
            if case .permission = error {

            } else {
                Issue.record("Expected .permission, got \(error)")
            }
        }

        @Test
        func `Error.notEmpty maps from DIR_NOT_EMPTY`() {
            let error = Kernel.Directory.Remove.Error.current(
                from: UInt32(ERROR_DIR_NOT_EMPTY)
            )
            if case .notEmpty = error {

            } else {
                Issue.record("Expected .notEmpty, got \(error)")
            }
        }

        @Test
        func `Error.busy maps from SHARING_VIOLATION`() {
            let error = Kernel.Directory.Remove.Error.current(
                from: UInt32(ERROR_SHARING_VIOLATION)
            )
            if case .busy = error {

            } else {
                Issue.record("Expected .busy, got \(error)")
            }
        }
    }

    extension Microsoft.Windows32.Kernel.Directory.Remove.Test.EdgeCase {
        @Test
        func `rmdir on nonexistent path throws notFound`() {
            let fakePath = "C:\\nonexistent_dir_12345_\(GetCurrentProcessId())"
            let utf16Path = Array(fakePath.utf16) + [0]

            #expect(throws: Kernel.Directory.Remove.Error.self) {
                try utf16Path.withUnsafeBufferPointer { pathPtr in
                    let ptr = unsafe UnsafeRawPointer(pathPtr.baseAddress!).assumingMemoryBound(
                        to: UInt16.self
                    )
                    unsafe try Microsoft.Windows32.Kernel.Directory.Remove.remove(unsafePath: ptr)
                }
            }
        }
    }

#endif

#if Kernel
    import Microsoft_Windows_32_Kernel
    import Error
    import Testing

    @Suite struct `Windows.Kernel.Directory.Remove Tests` {
        @Test
        func `describes each case`() {
            #expect(Microsoft.Windows32.Kernel.Directory.Remove.Error.notFound.description == "directory not found")
            #expect(Microsoft.Windows32.Kernel.Directory.Remove.Error.permission.description == "permission denied")
            #expect(Microsoft.Windows32.Kernel.Directory.Remove.Error.notEmpty.description == "directory not empty")
            #expect(Microsoft.Windows32.Kernel.Directory.Remove.Error.notDirectory.description == "not a directory")
            #expect(Microsoft.Windows32.Kernel.Directory.Remove.Error.busy.description == "directory busy")
            #expect(Microsoft.Windows32.Kernel.Directory.Remove.Error.readOnly.description == "read-only filesystem")
            #expect(Microsoft.Windows32.Kernel.Directory.Remove.Error.loop.description == "too many symbolic links")
            #expect(Microsoft.Windows32.Kernel.Directory.Remove.Error.nameTooLong.description == "path name too long")
        }

        @Test
        func `describes each wrapped error`() {
            let platform = Error::Error(code: .win32(5))
            #expect(Microsoft.Windows32.Kernel.Directory.Remove.Error.platform(platform).description == "\(platform)")
        }

    }
#endif
