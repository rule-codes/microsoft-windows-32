#if Kernel && os(Windows)
    import WinSDK
    import Testing

    @testable import Windows_32_Kernel
    import Windows_32_Kernel_Clock
    import Windows_32_Kernel_Lock
    import Windows_32_Kernel_Console
    import Windows_32_Kernel_Directory
    import Windows_32_Kernel_Environment
    import Windows_32_Kernel_File
    import Windows_32_Kernel_IO
    import Windows_32_Kernel_Terminal
    import Windows_32_Kernel_Memory_Map
    import Windows_32_Kernel_Process
    import Windows_32_Kernel_Socket
    import Windows_32_Kernel_System
    import Windows_32_Kernel_Thread
    import Windows_32_Kernel_Time
    import Error
    import Path

    extension Windows.`32`.Kernel.File.Move {
        enum Test {
            @Suite struct Unit {}
            @Suite struct EdgeCase {}
            @Suite struct Integration {}
            @Suite(.serialized) struct Performance {}
        }
    }

    extension Windows.`32`.Kernel.File.Move.Test.Unit {
        @Test
        func `Rename namespace exists`() {
            _ = Windows.`32`.Kernel.File.Move.self
        }
    }

    extension Windows.`32`.Kernel.File.Move.Test.Unit {
        @Test
        func `Error.notFound maps from FILE_NOT_FOUND`() {
            let error = Kernel.File.Move.Error.current(
                from: Error::Error.Code.File.notFound
            )
            if case .notFound = error {

            } else {
                Issue.record("Expected .notFound, got \(error)")
            }
        }

        @Test
        func `Error.notFound maps from PATH_NOT_FOUND`() {
            let error = Kernel.File.Move.Error.current(
                from: Error::Error.Code.File.pathNotFound
            )
            if case .notFound = error {

            } else {
                Issue.record("Expected .notFound, got \(error)")
            }
        }

        @Test
        func `Error.permission maps from ACCESS_DENIED`() {
            let error = Kernel.File.Move.Error.current(
                from: Error::Error.Code.Access.denied
            )
            if case .permission = error {

            } else {
                Issue.record("Expected .permission, got \(error)")
            }
        }

        @Test
        func `Error.exists maps from FILE_EXISTS`() {
            let error = Kernel.File.Move.Error.current(
                from: Error::Error.Code.File.exists
            )
            if case .exists = error {

            } else {
                Issue.record("Expected .exists, got \(error)")
            }
        }

        @Test
        func `Error.busy maps from SHARING_VIOLATION`() {
            let error = Kernel.File.Move.Error.current(
                from: Error::Error.Code.Access.sharingViolation
            )
            if case .busy = error {

            } else {
                Issue.record("Expected .busy, got \(error)")
            }
        }
    }

    extension Windows.`32`.Kernel.File.Move.Test.EdgeCase {
        @Test
        func `rename nonexistent file throws notFound`() {
            let oldPath = "C:\\nonexistent_rename_\(GetCurrentProcessId()).tmp"
            let newPath = "C:\\renamed_\(GetCurrentProcessId()).tmp"

            var old = Array(oldPath.utf16) + [0]
            var new = Array(newPath.utf16) + [0]

            #expect(throws: Kernel.File.Move.Error.self) {
                try old.withUnsafeBufferPointer { oldPtr in
                    try new.withUnsafeBufferPointer { newPtr in
                        let wold = UnsafeRawPointer(oldPtr.baseAddress!).assumingMemoryBound(
                            to: UInt16.self
                        )
                        let wnew = UnsafeRawPointer(newPtr.baseAddress!).assumingMemoryBound(
                            to: UInt16.self
                        )
                        try Windows.`32`.Kernel.File.Move.move(from: wold, to: wnew)
                    }
                }
            }
        }
    }

#endif
