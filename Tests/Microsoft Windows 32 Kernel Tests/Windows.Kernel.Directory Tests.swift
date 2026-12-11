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

    extension Microsoft.Windows.`32`.Kernel.Directory {
        enum Test {
            @Suite struct Unit {}
            @Suite struct EdgeCase {}
            @Suite struct Integration {}
            @Suite(.serialized) struct Performance {}
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Directory.Test.Unit {
        @Test
        func `Directory namespace exists`() {
            _ = Microsoft.Windows.`32`.Kernel.Directory.self
        }

        @Test
        func `Directory.Iterator type exists`() {
            _ = Microsoft.Windows.`32`.Kernel.Directory.Iterator.self
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Directory.Test.Unit {
        @Test
        func `Iterator type exists`() {

            _ = Microsoft.Windows.`32`.Kernel.Directory.Iterator.self
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Directory.Test.Unit {
        @Test
        func `Error.notFound maps from FILE_NOT_FOUND`() {
            let error = Kernel.Directory.Error(
                _windowsError: UInt32(ERROR_FILE_NOT_FOUND)
            )
            if case .notFound = error {

            } else {
                Issue.record("Expected .notFound, got \(error)")
            }
        }

        @Test
        func `Error.notFound maps from PATH_NOT_FOUND`() {
            let error = Kernel.Directory.Error(
                _windowsError: UInt32(ERROR_PATH_NOT_FOUND)
            )
            if case .notFound = error {

            } else {
                Issue.record("Expected .notFound, got \(error)")
            }
        }

        @Test
        func `Error.permission maps from ACCESS_DENIED`() {
            let error = Kernel.Directory.Error(
                _windowsError: UInt32(ERROR_ACCESS_DENIED)
            )
            if case .permission = error {

            } else {
                Issue.record("Expected .permission, got \(error)")
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Directory.Test.EdgeCase {
        @Test
        func `Entry.withName borrows UTF-16 name without its terminator`() throws {
            let entry = Kernel.Directory.Entry(
                rawName: [0x006E, 0x0061, 0x006D, 0x0065, 0x0000],
                inode: nil,
                type: .regular
            )

            let count = try entry.withName { name in
                #expect(name.count == 4)
                return try unsafe name.withUnsafePointer { pointer in
                    unsafe #expect(pointer[0] == 0x006E)
                    unsafe #expect(pointer[3] == 0x0065)
                    return name.count
                }
            }

            #expect(count == 4)
        }

        @Test
        func `Stream.next after close throws closed`() throws {
            var currentDirectory = try Kernel.Directory.Working.get()
            currentDirectory.append(0)

            try currentDirectory.withUnsafeBufferPointer { buffer in
                // swift-linter:disable:next count minus one
                // REASON: the test appends the C NUL terminator to the path; the view is the path without it.
                let path = unsafe Path.Borrowed(buffer.baseAddress!, count: Cardinal(UInt(buffer.count - 1)))
                let stream = try Kernel.Directory.open(at: path)
                stream.close()

                do throws(Microsoft.Windows.`32`.Kernel.Directory.Error) {
                    _ = try stream.next()
                    Issue.record("Expected .closed")
                } catch {
                    if case .closed = error {

                    } else {
                        Issue.record("Expected .closed, got \(error)")
                    }
                }
            }
        }

        @Test
        func `Entry type has name, inode, type`() {

            let nameChars: [UInt16] = [0x74, 0x65, 0x73, 0x74, 0x0000]
            let entry = Kernel.Directory.Entry(rawName: nameChars, inode: nil, type: .regular)
            #expect(entry.type == .regular)
        }

        @Test
        func `Entry.isDotOrDotDot detects dot entries`() {

            let dotName: [UInt16] = [0x2E, 0x0000]
            let dotEntry = Kernel.Directory.Entry(rawName: dotName, inode: nil, type: .directory)
            #expect(dotEntry.isDotOrDotDot)

            let dotDotName: [UInt16] = [0x2E, 0x2E, 0x0000]
            let dotDotEntry = Kernel.Directory.Entry(
                rawName: dotDotName,
                inode: nil,
                type: .directory
            )
            #expect(dotDotEntry.isDotOrDotDot)

            let normalName: [UInt16] = [0x74, 0x65, 0x73, 0x74, 0x0000]
            let normalEntry = Kernel.Directory.Entry(
                rawName: normalName,
                inode: nil,
                type: .regular
            )
            #expect(!normalEntry.isDotOrDotDot)
        }
    }

#endif
