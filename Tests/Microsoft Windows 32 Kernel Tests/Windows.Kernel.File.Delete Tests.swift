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

    extension Microsoft.Windows.`32`.Kernel.File.Delete {
        enum Test {
            @Suite struct Unit {}
            @Suite struct EdgeCase {}
            @Suite struct Integration {}
            @Suite(.serialized) struct Performance {}
        }
    }

    extension Microsoft.Windows.`32`.Kernel.File.Delete.Test.Unit {
        @Test
        func `Unlink namespace exists`() {
            _ = Microsoft.Windows.`32`.Kernel.File.Delete.self
        }
    }

    extension Microsoft.Windows.`32`.Kernel.File.Delete.Test.Unit {
        @Test
        func `Error.notFound maps from FILE_NOT_FOUND`() {
            let error = Kernel.File.Delete.Error.current(
                from: UInt32(ERROR_FILE_NOT_FOUND)
            )
            if case .notFound = error {

            } else {
                Issue.record("Expected .notFound, got \(error)")
            }
        }

        @Test
        func `Error.notFound maps from PATH_NOT_FOUND`() {
            let error = Kernel.File.Delete.Error.current(
                from: UInt32(ERROR_PATH_NOT_FOUND)
            )
            if case .notFound = error {

            } else {
                Issue.record("Expected .notFound, got \(error)")
            }
        }

        @Test
        func `Error.permission maps from ACCESS_DENIED`() {
            let error = Kernel.File.Delete.Error.current(
                from: UInt32(ERROR_ACCESS_DENIED)
            )
            if case .permission = error {

            } else {
                Issue.record("Expected .permission, got \(error)")
            }
        }

        @Test
        func `Error.busy maps from SHARING_VIOLATION`() {
            let error = Kernel.File.Delete.Error.current(
                from: UInt32(ERROR_SHARING_VIOLATION)
            )
            if case .busy = error {

            } else {
                Issue.record("Expected .busy, got \(error)")
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.File.Delete.Test.EdgeCase {
        @Test
        func `unlink nonexistent file throws notFound`() {
            let filePath = "C:\\nonexistent_file_\(GetCurrentProcessId()).tmp"
            let path = Array(filePath.utf16) + [0]

            #expect(throws: Kernel.File.Delete.Error.self) {
                try path.withUnsafeBufferPointer { pathPtr in
                    let wpath = unsafe UnsafeRawPointer(pathPtr.baseAddress!).assumingMemoryBound(
                        to: UInt16.self
                    )
                    unsafe try Microsoft.Windows.`32`.Kernel.File.Delete.delete(unsafePath: wpath)
                }
            }
        }
    }

#endif
