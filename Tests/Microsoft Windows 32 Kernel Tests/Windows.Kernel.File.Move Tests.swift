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

    extension Microsoft.Windows32.Kernel.File.Move {
        enum Test {
            @Suite struct Unit {}
            @Suite struct EdgeCase {}
            @Suite struct Integration {}
            @Suite(.serialized) struct Performance {}
        }
    }

    extension Microsoft.Windows32.Kernel.File.Move.Test.Unit {
        @Test
        func `Rename namespace exists`() {
            _ = Microsoft.Windows32.Kernel.File.Move.self
        }
    }

    extension Microsoft.Windows32.Kernel.File.Move.Test.Unit {
        @Test
        func `Error.notFound maps from FILE_NOT_FOUND`() {
            let error = Kernel.File.Move.Error.current(
                from: UInt32(ERROR_FILE_NOT_FOUND)
            )
            if case .notFound = error {

            } else {
                Issue.record("Expected .notFound, got \(error)")
            }
        }

        @Test
        func `Error.notFound maps from PATH_NOT_FOUND`() {
            let error = Kernel.File.Move.Error.current(
                from: UInt32(ERROR_PATH_NOT_FOUND)
            )
            if case .notFound = error {

            } else {
                Issue.record("Expected .notFound, got \(error)")
            }
        }

        @Test
        func `Error.permission maps from ACCESS_DENIED`() {
            let error = Kernel.File.Move.Error.current(
                from: UInt32(ERROR_ACCESS_DENIED)
            )
            if case .permission = error {

            } else {
                Issue.record("Expected .permission, got \(error)")
            }
        }

        @Test
        func `Error.exists maps from FILE_EXISTS`() {
            let error = Kernel.File.Move.Error.current(
                from: UInt32(ERROR_FILE_EXISTS)
            )
            if case .exists = error {

            } else {
                Issue.record("Expected .exists, got \(error)")
            }
        }

        @Test
        func `Error.busy maps from SHARING_VIOLATION`() {
            let error = Kernel.File.Move.Error.current(
                from: UInt32(ERROR_SHARING_VIOLATION)
            )
            if case .busy = error {

            } else {
                Issue.record("Expected .busy, got \(error)")
            }
        }
    }

    extension Microsoft.Windows32.Kernel.File.Move.Test.EdgeCase {
        @Test
        func `rename nonexistent file throws notFound`() {
            let oldPath = "C:\\nonexistent_rename_\(GetCurrentProcessId()).tmp"
            let newPath = "C:\\renamed_\(GetCurrentProcessId()).tmp"

            let old = Array(oldPath.utf16) + [0]
            let new = Array(newPath.utf16) + [0]

            #expect(throws: Kernel.File.Move.Error.self) {
                try old.withUnsafeBufferPointer { oldPtr in
                    try new.withUnsafeBufferPointer { newPtr in
                        let wold = unsafe UnsafeRawPointer(oldPtr.baseAddress!).assumingMemoryBound(
                            to: UInt16.self
                        )
                        let wnew = unsafe UnsafeRawPointer(newPtr.baseAddress!).assumingMemoryBound(
                            to: UInt16.self
                        )
                        unsafe try Microsoft.Windows32.Kernel.File.Move.move(from: wold, to: wnew)
                    }
                }
            }
        }
    }

#endif

#if Kernel
    import Microsoft_Windows_32_Kernel
    import Error
    import Testing

    @Suite struct `Windows.Kernel.File.Move Tests` {
        @Test
        func `describes each case`() {
            #expect(Microsoft.Windows32.Kernel.File.Move.Error.notFound.description == "source path not found")
            #expect(Microsoft.Windows32.Kernel.File.Move.Error.permission.description == "permission denied")
            #expect(Microsoft.Windows32.Kernel.File.Move.Error.exists.description == "destination already exists")
            #expect(Microsoft.Windows32.Kernel.File.Move.Error.busy.description == "file in use by another process")
            #expect(Microsoft.Windows32.Kernel.File.Move.Error.crossDevice.description == "cross-device move not supported")
            #expect(Microsoft.Windows32.Kernel.File.Move.Error.notEmpty.description == "destination directory not empty")
            #expect(Microsoft.Windows32.Kernel.File.Move.Error.notDirectory.description == "path component is not a directory")
            #expect(Microsoft.Windows32.Kernel.File.Move.Error.invalidArgument.description == "invalid argument")
            #expect(Microsoft.Windows32.Kernel.File.Move.Error.isDirectory.description == "cannot overwrite directory with file")
            #expect(Microsoft.Windows32.Kernel.File.Move.Error.readOnly.description == "read-only filesystem")
            #expect(Microsoft.Windows32.Kernel.File.Move.Error.loop.description == "too many symbolic links")
            #expect(Microsoft.Windows32.Kernel.File.Move.Error.nameTooLong.description == "path name too long")
            #expect(Microsoft.Windows32.Kernel.File.Move.Error.noSpace.description == "no space left on device")
        }

        @Test
        func `describes each wrapped error`() {
            let platform = Error::Error(code: .win32(5))
            #expect(Microsoft.Windows32.Kernel.File.Move.Error.platform(platform).description == "\(platform)")
        }

    }
#endif
