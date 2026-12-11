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

    extension Microsoft.Windows.`32`.Kernel.Link {
        enum Test {
            @Suite struct Unit {}
            @Suite struct EdgeCase {}
            @Suite struct Integration {}
            @Suite(.serialized) struct Performance {}
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Link.Test.Unit {
        @Test
        func `Link namespace exists`() {
            _ = Microsoft.Windows.`32`.Kernel.Link.self
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Link.Test.Unit {
        @Test
        func `Error.notFound maps from FILE_NOT_FOUND`() {
            let error = Kernel.Link.Error.current(from: UInt32(ERROR_FILE_NOT_FOUND))
            if case .notFound = error {

            } else {
                Issue.record("Expected .notFound, got \(error)")
            }
        }

        @Test
        func `Error.notFound maps from PATH_NOT_FOUND`() {
            let error = Kernel.Link.Error.current(
                from: UInt32(ERROR_PATH_NOT_FOUND)
            )
            if case .notFound = error {

            } else {
                Issue.record("Expected .notFound, got \(error)")
            }
        }

        @Test
        func `Error.permission maps from ACCESS_DENIED`() {
            let error = Kernel.Link.Error.current(from: UInt32(ERROR_ACCESS_DENIED))
            if case .permission = error {

            } else {
                Issue.record("Expected .permission, got \(error)")
            }
        }

        @Test
        func `Error.exists maps from FILE_EXISTS`() {
            let error = Kernel.Link.Error.current(from: UInt32(ERROR_FILE_EXISTS))
            if case .exists = error {

            } else {
                Issue.record("Expected .exists, got \(error)")
            }
        }

        @Test
        func `Error.noSpace maps from DISK_FULL`() {
            let error = Kernel.Link.Error.current(
                from: UInt32(ERROR_DISK_FULL)
            )
            if case .noSpace = error {

            } else {
                Issue.record("Expected .noSpace, got \(error)")
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Link.Test.EdgeCase {
        @Test
        func `link to nonexistent source throws notFound`() {
            let sourcePath = "C:\\nonexistent_source_\(GetCurrentProcessId()).tmp"
            let linkPath = "C:\\link_\(GetCurrentProcessId()).tmp"

            let source = Array(sourcePath.utf16) + [0]
            let link = Array(linkPath.utf16) + [0]

            #expect(throws: Kernel.Link.Error.self) {
                try source.withUnsafeBufferPointer { sourcePtr in
                    try link.withUnsafeBufferPointer { linkPtr in
                        let wsource = unsafe UnsafeRawPointer(sourcePtr.baseAddress!).assumingMemoryBound(
                            to: UInt16.self
                        )
                        let wlink = unsafe UnsafeRawPointer(linkPtr.baseAddress!).assumingMemoryBound(
                            to: UInt16.self
                        )
                        unsafe try Microsoft.Windows.`32`.Kernel.Link.create(source: wsource, linkPath: wlink)
                    }
                }
            }
        }
    }

#endif
