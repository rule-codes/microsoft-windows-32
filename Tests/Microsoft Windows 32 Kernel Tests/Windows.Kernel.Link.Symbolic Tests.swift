#if Kernel && os(Windows)
    import WinSDK
    import Standard_Library_Extensions_Test_Support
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
    import CPU
    import Memory
    import String

    extension Microsoft.Windows32.Kernel.Link.Symbolic {
        enum Test {
            @Suite struct Unit {}
            @Suite struct EdgeCase {}
            @Suite struct Integration {}
            @Suite(.serialized) struct Performance {}
        }
    }

    extension Microsoft.Windows32.Kernel.Link.Symbolic.Test.Unit {
        @Test
        func `Symlink namespace exists`() {
            _ = Microsoft.Windows32.Kernel.Link.Symbolic.self
        }
    }

    extension Microsoft.Windows32.Kernel.Link.Symbolic.Test.Unit {
        @Test
        func `Error.notFound maps from FILE_NOT_FOUND`() {
            let error = Kernel.Link.Symbolic.Error.current(
                from: UInt32(ERROR_FILE_NOT_FOUND)
            )
            if case .notFound = error {

            } else {
                Issue.record("Expected .notFound, got \(error)")
            }
        }

        @Test
        func `Error.permission maps from ACCESS_DENIED`() {
            let error = Kernel.Link.Symbolic.Error.current(
                from: UInt32(ERROR_ACCESS_DENIED)
            )
            if case .permission = error {

            } else {
                Issue.record("Expected .permission, got \(error)")
            }
        }

        @Test
        func `Error.exists maps from FILE_EXISTS`() {
            let error = Kernel.Link.Symbolic.Error.current(
                from: UInt32(ERROR_FILE_EXISTS)
            )
            if case .exists = error {

            } else {
                Issue.record("Expected .exists, got \(error)")
            }
        }

        @Test
        func `Error.noSpace maps from DISK_FULL`() {
            let error = Kernel.Link.Symbolic.Error.current(
                from: UInt32(ERROR_DISK_FULL)
            )
            if case .noSpace = error {

            } else {
                Issue.record("Expected .noSpace, got \(error)")
            }
        }

        @Test
        func `Error.bufferTooSmall exists`() {
            let error = Kernel.Link.Symbolic.Error.bufferTooSmall
            if case .bufferTooSmall = error {

            } else {
                Issue.record("Expected .bufferTooSmall, got \(error)")
            }
        }
    }

    extension Microsoft.Windows32.Kernel.Link.Symbolic.Test.EdgeCase {
        @Test
        func `symlink creation succeeds or throws a Symbolic error`() throws {

            let targetPath = "C:\\target_\(GetCurrentProcessId())"
            let linkPath = "C:\\symlink_\(GetCurrentProcessId())"

            let target = Array(targetPath.utf16) + [0]
            let link = Array(linkPath.utf16) + [0]

            do {
                try target.withUnsafeBufferPointer { targetPtr in
                    try link.withUnsafeBufferPointer { linkPtr in
                        let wtarget = unsafe UnsafeRawPointer(targetPtr.baseAddress!).assumingMemoryBound(
                            to: UInt16.self
                        )
                        let wlink = unsafe UnsafeRawPointer(linkPtr.baseAddress!).assumingMemoryBound(
                            to: UInt16.self
                        )
                        unsafe try Microsoft.Windows32.Kernel.Link.Symbolic.create(
                            target: wtarget,
                            linkPath: wlink
                        )
                    }
                }

                link.withUnsafeBufferPointer { linkPtr in
                    let wlink = unsafe UnsafeRawPointer(linkPtr.baseAddress!).assumingMemoryBound(
                        to: Path.Char.self
                    )
                    do throws(Microsoft.Windows32.Kernel.File.Delete.Error) {
                        unsafe try Microsoft.Windows32.Kernel.File.Delete.delete(unsafePath: wlink)
                    } catch {
                    }
                }
            } catch is Kernel.Link.Symbolic.Error {

            }
        }
    }

    extension Microsoft.Windows32.Kernel.Link.Symbolic.Test.Integration {

        @Test
        func `readTarget returns the link's own target, not the end of the chain`() throws {
            let token = "\(GetCurrentProcessId())-\(GetTickCount64())"
            let targetName = "swift-windows-32-readtarget-target-\(token).tmp"
            let middleName = "swift-windows-32-readtarget-middle-\(token).tmp"
            let outerName = "swift-windows-32-readtarget-outer-\(token).tmp"
            let target = Array(targetName.utf16) + [0]
            let middle = Array(middleName.utf16) + [0]
            let outer = Array(outerName.utf16) + [0]

            let targetHandle = target.withUnsafeBufferPointer { targetPointer in
                unsafe CreateFileW(
                    targetPointer.baseAddress,
                    DWORD(GENERIC_READ) | DWORD(GENERIC_WRITE),
                    DWORD(FILE_SHARE_READ | FILE_SHARE_WRITE | FILE_SHARE_DELETE),
                    nil,
                    DWORD(CREATE_NEW),
                    DWORD(FILE_ATTRIBUTE_NORMAL),
                    nil
                )
            }
            guard let targetHandle = unsafe targetHandle, unsafe targetHandle != INVALID_HANDLE_VALUE else {
                Issue.record("Could not create symbolic-link target: \(GetLastError())")
                return
            }
            _ = unsafe CloseHandle(targetHandle)
            defer { _ = target.withUnsafeBufferPointer { unsafe DeleteFileW($0.baseAddress) } }

            try middle.withUnsafeBufferPointer { linkPointer in
                try target.withUnsafeBufferPointer { targetPointer in
                    unsafe try Microsoft.Windows32.Kernel.Link.Symbolic.create(
                        target: targetPointer.baseAddress!,
                        linkPath: linkPointer.baseAddress!
                    )
                }
            }
            defer { _ = middle.withUnsafeBufferPointer { unsafe DeleteFileW($0.baseAddress) } }

            try outer.withUnsafeBufferPointer { linkPointer in
                try middle.withUnsafeBufferPointer { targetPointer in
                    unsafe try Microsoft.Windows32.Kernel.Link.Symbolic.create(
                        target: targetPointer.baseAddress!,
                        linkPath: linkPointer.baseAddress!
                    )
                }
            }
            defer { _ = outer.withUnsafeBufferPointer { unsafe DeleteFileW($0.baseAddress) } }

            var buffer = [UInt16](repeating: 0, count: 1024)
            let count = try outer.withUnsafeBufferPointer { linkPointer in
                try buffer.withUnsafeMutableBufferPointer { bufferPointer in
                    unsafe try Microsoft.Windows32.Kernel.Link.Symbolic.readTarget(
                        unsafePath: linkPointer.baseAddress!,
                        into: bufferPointer
                    )
                }
            }

            #expect(Swift.String(decoding: buffer[..<Int(clamping: count)], as: UTF16.self) == middleName)
        }

        @Test
        func `readTarget of a regular file throws notSymbolicLink`() throws {
            let token = "\(GetCurrentProcessId())-\(GetTickCount64())"
            let name = Array("swift-windows-32-readtarget-regular-\(token).tmp".utf16) + [0]

            let handle = name.withUnsafeBufferPointer { namePointer in
                unsafe CreateFileW(
                    namePointer.baseAddress,
                    DWORD(GENERIC_READ) | DWORD(GENERIC_WRITE),
                    DWORD(FILE_SHARE_READ | FILE_SHARE_WRITE | FILE_SHARE_DELETE),
                    nil,
                    DWORD(CREATE_NEW),
                    DWORD(FILE_ATTRIBUTE_NORMAL),
                    nil
                )
            }
            guard let handle = unsafe handle, unsafe handle != INVALID_HANDLE_VALUE else {
                Issue.record("Could not create file: \(GetLastError())")
                return
            }
            _ = unsafe CloseHandle(handle)
            defer { _ = name.withUnsafeBufferPointer { unsafe DeleteFileW($0.baseAddress) } }

            var buffer = [UInt16](repeating: 0, count: 1024)
            #expect(throws: Microsoft.Windows32.Kernel.Link.Symbolic.Error.notSymbolicLink) {
                try name.withUnsafeBufferPointer { namePointer in
                    try buffer.withUnsafeMutableBufferPointer { bufferPointer in
                        unsafe try Microsoft.Windows32.Kernel.Link.Symbolic.readTarget(
                            unsafePath: namePointer.baseAddress!,
                            into: bufferPointer
                        )
                    }
                }
            }
        }

        @Test
        func `create detects a directory target and makes a directory link`() throws {
            let token = "\(GetCurrentProcessId())-\(GetTickCount64())"
            let directory = Array("swift-windows-32-dirlink-target-\(token)".utf16) + [0]
            let link = Array("swift-windows-32-dirlink-link-\(token)".utf16) + [0]

            let made = directory.withUnsafeBufferPointer { unsafe CreateDirectoryW($0.baseAddress, nil) }
            guard made else {
                Issue.record("Could not create directory: \(GetLastError())")
                return
            }
            defer { _ = directory.withUnsafeBufferPointer { unsafe RemoveDirectoryW($0.baseAddress) } }

            try directory.withUnsafeBufferPointer { targetPointer in
                try link.withUnsafeBufferPointer { linkPointer in
                    let target = unsafe Path.Borrowed(
                        targetPointer.baseAddress!,
                        count: Cardinal(UInt(targetPointer.indices.dropLast().count))
                    )
                    let at = unsafe Path.Borrowed(
                        linkPointer.baseAddress!,
                        count: Cardinal(UInt(linkPointer.indices.dropLast().count))
                    )
                    try Microsoft.Windows32.Kernel.Link.Symbolic.create(target: target, at: at)
                }
            }
            defer { _ = link.withUnsafeBufferPointer { unsafe RemoveDirectoryW($0.baseAddress) } }

            let attributes = link.withUnsafeBufferPointer { unsafe GetFileAttributesW($0.baseAddress) }
            #expect(attributes != INVALID_FILE_ATTRIBUTES)
            #expect((attributes & DWORD(FILE_ATTRIBUTE_DIRECTORY)) != 0)
            #expect((attributes & DWORD(FILE_ATTRIBUTE_REPARSE_POINT)) != 0)
        }
    }

    extension Microsoft.Windows32.Kernel.Link.Symbolic.Test.Unit {

        @Test
        func `a target at an odd place is found`() {
            var reparse = [UInt8](repeating: 0, count: 64)
            reparse[0] = 0x0C
            reparse[3] = 0xA0
            reparse[8] = 1
            reparse[10] = 12
            for (index, unit) in #"\??\C:"#.utf8.enumerated() {
                reparse[21 + 2 * index] = unit
            }
            #expect(Kernel.Link.Symbolic.target(in: reparse.span.bytes) == 29..<33)
        }

        @Test
        func `a target past the end is no target`() {
            var reparse = [UInt8](repeating: 0xFF, count: 64)
            reparse[0] = 0x03
            reparse[1] = 0
            reparse[2] = 0
            reparse[3] = 0xA0
            #expect(Kernel.Link.Symbolic.target(in: reparse.span.bytes) == nil)
        }
    }

    extension Microsoft.Windows32.Kernel.Link.Symbolic.Test.Integration {

        @Test(.hang)
        func `readTarget of a target with a NUL throws`() throws {
            let name = "swift-windows-32-readtarget-nul-\(GetCurrentProcessId())-\(GetTickCount64())"
            let isMade = name.withCString(encodedAs: UTF16.self) { unsafe CreateDirectoryW($0, nil) }
            try #require(isMade)
            defer { _ = name.withCString(encodedAs: UTF16.self) { unsafe RemoveDirectoryW($0) } }

            let substitute = Array(#"\??\C:\a"#.utf16)
            let shown: [UInt16] = [0x61, 0, 0x62]
            let lengths = [0, substitute.count * 2, substitute.count * 2 + 2, shown.count * 2].map { UInt16($0) }
            let content = lengths + substitute + [0] + shown + [0]
            var reparse = [0x0003, 0xA000, UInt16(content.count * 2), 0] + content

            let handle = name.withCString(encodedAs: UTF16.self) {
                unsafe CreateFileW(
                    $0,
                    DWORD(GENERIC_WRITE),
                    0,
                    nil,
                    DWORD(OPEN_EXISTING),
                    DWORD(FILE_FLAG_BACKUP_SEMANTICS | FILE_FLAG_OPEN_REPARSE_POINT),
                    nil
                )
            }
            try #require(unsafe handle != INVALID_HANDLE_VALUE)
            let control: DWORD = 0x0009_00A4
            var returned: DWORD = 0
            let size = DWORD(reparse.count * 2)
            let isSet = unsafe DeviceIoControl(handle, control, &reparse, size, nil, 0, &returned, nil)
            _ = unsafe CloseHandle(handle)
            try #require(isSet)

            let refused = Kernel.Link.Symbolic.Error.platform(Error::Error(code: .win32(UInt32(ERROR_INVALID_REPARSE_DATA))))
            let path = try Path(validating: name)
            do throws(Kernel.Link.Symbolic.Error) {
                _ = try Kernel.Link.Symbolic.readTarget(at: path.view)
                Issue.record("A target with a NUL was read")
            } catch {
                #expect(error == refused)
            }
        }
    }

#endif

#if Kernel
    import Microsoft_Windows_32_Kernel
    import Error
    import Testing

    @Suite struct `Windows.Kernel.Link.Symbolic Tests` {
        @Test
        func `describes each case`() {
            #expect(Microsoft.Windows32.Kernel.Link.Symbolic.Error.notFound.description == "path not found")
            #expect(Microsoft.Windows32.Kernel.Link.Symbolic.Error.permission.description == "permission denied")
            #expect(Microsoft.Windows32.Kernel.Link.Symbolic.Error.exists.description == "path already exists")
            #expect(Microsoft.Windows32.Kernel.Link.Symbolic.Error.notDirectory.description == "path component is not a directory")
            #expect(Microsoft.Windows32.Kernel.Link.Symbolic.Error.readOnly.description == "read-only filesystem")
            #expect(Microsoft.Windows32.Kernel.Link.Symbolic.Error.noSpace.description == "no space left on device")
            #expect(Microsoft.Windows32.Kernel.Link.Symbolic.Error.loop.description == "too many symbolic links")
            #expect(Microsoft.Windows32.Kernel.Link.Symbolic.Error.nameTooLong.description == "path name too long")
            #expect(Microsoft.Windows32.Kernel.Link.Symbolic.Error.notSymbolicLink.description == "not a symbolic link")
            #expect(Microsoft.Windows32.Kernel.Link.Symbolic.Error.bufferTooSmall.description == "buffer too small")
        }

        @Test
        func `describes each wrapped error`() {
            let platform = Error::Error(code: .win32(5))
            #expect(Microsoft.Windows32.Kernel.Link.Symbolic.Error.platform(platform).description == "\(platform)")
        }

    }
#endif
