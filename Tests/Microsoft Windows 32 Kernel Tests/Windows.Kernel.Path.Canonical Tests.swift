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
    import String
    import CPU
    import Memory

    extension Path.Canonical {
        enum Test {
            @Suite struct Unit {}
            @Suite struct `Edge Case` {}
            @Suite struct Integration {}
            @Suite(.serialized) struct Performance {}
        }
    }

    extension Path.Canonical.Test.Unit {
        @Test
        func `Path.Canonical namespace exists`() {
            _ = Path.Canonical.self
        }

        @Test
        func `physical resolution errors retain semantic path failures`() {
            #expect(
                Path.Resolution.Error(code: .ERROR_CANT_RESOLVE_FILENAME)
                    == .loop
            )
            #expect(
                Path.Resolution.Error(code: .ERROR_FILENAME_EXCED_RANGE)
                    == .nameTooLong
            )
        }
    }

    extension Path.Canonical.Test.Unit {
        @Test
        func `lexical resolve of current directory succeeds`() throws {
            let path = Array(".".utf16) + [0]
            let result = try path.withUnsafeBufferPointer { pathPtr in
                let wpath = unsafe UnsafeRawPointer(pathPtr.baseAddress!).assumingMemoryBound(
                    to: UInt16.self
                )
                return unsafe try Path.Canonical.resolve(unsafePath: wpath)
            }

            #expect(!result.isEmpty)
        }

        @Test
        func `lexical resolve with buffer succeeds`() throws {
            let path = Array(".".utf16) + [0]
            var buffer = [UInt16](repeating: 0, count: 260)

            let length = try path.withUnsafeBufferPointer { pathPtr in
                try buffer.withUnsafeMutableBufferPointer { bufferPtr in
                    let wpath = unsafe UnsafeRawPointer(pathPtr.baseAddress!).assumingMemoryBound(
                        to: UInt16.self
                    )
                    return unsafe try Path.Canonical.resolve(unsafePath: wpath, into: bufferPtr)
                }
            }

            #expect(length > 0)
        }

        @Test
        func `lexical resolve of absolute path returns same path`() throws {
            let path = Array("C:\\Windows".utf16) + [0]
            let result = try path.withUnsafeBufferPointer { pathPtr in
                let wpath = unsafe UnsafeRawPointer(pathPtr.baseAddress!).assumingMemoryBound(
                    to: UInt16.self
                )
                return unsafe try Path.Canonical.resolve(unsafePath: wpath)
            }

            let resultString = Swift.String(decoding: result, as: UTF16.self)
            #expect(resultString.uppercased().hasPrefix("C:\\WINDOWS"))
        }

        @Test
        func `physical canonicalization of existing directory returns the conventional drive form`() throws {
            let path = Array(".".utf16) + [0]
            let resultString = try path.withUnsafeBufferPointer { pathPointer in
                let borrowed = unsafe Path.Borrowed(
                    pathPointer.baseAddress!,
                    count: Cardinal(UInt(pathPointer.indices.dropLast().count))
                )
                let result = try Path.Canonical.canonicalize(borrowed)
                return unsafe result.withUnsafePointer {
                    unsafe Swift.String(decodingCString: $0, as: UTF16.self)
                }
            }

            #expect(!resultString.hasPrefix("\\\\?\\"))
            #expect(Array(resultString.utf16.dropFirst().prefix(2)) == Array(":\\".utf16))
            #expect(!resultString.hasSuffix("\\."))
        }

        @Test
        func `physical canonicalization resolves an existing file`() throws {
            let name =
                "swift-windows-32-canonical-file-\(GetCurrentProcessId())-\(GetTickCount64()).tmp"
            let path = Array(name.utf16) + [0]

            let handle = path.withUnsafeBufferPointer { pathPointer in
                unsafe CreateFileW(
                    pathPointer.baseAddress,
                    DWORD(GENERIC_READ) | DWORD(GENERIC_WRITE),
                    DWORD(FILE_SHARE_READ | FILE_SHARE_WRITE | FILE_SHARE_DELETE),
                    nil,
                    DWORD(CREATE_NEW),
                    DWORD(FILE_ATTRIBUTE_NORMAL),
                    nil
                )
            }
            guard let handle = unsafe handle, unsafe handle != INVALID_HANDLE_VALUE else {
                Issue.record("Could not create canonicalization test file: \(GetLastError())")
                return
            }
            _ = unsafe CloseHandle(handle)
            defer {
                _ = path.withUnsafeBufferPointer { pathPointer in
                    unsafe DeleteFileW(pathPointer.baseAddress)
                }
            }

            let resultString = try path.withUnsafeBufferPointer { pathPointer in
                let borrowed = unsafe Path.Borrowed(
                    pathPointer.baseAddress!,
                    count: Cardinal(UInt(pathPointer.indices.dropLast().count))
                )
                let result = try Path.Canonical.canonicalize(borrowed)
                return unsafe result.withUnsafePointer {
                    unsafe Swift.String(decodingCString: $0, as: UTF16.self)
                }
            }

            #expect(!resultString.hasPrefix("\\\\?\\"))
            #expect(Array(resultString.utf16.dropFirst().prefix(2)) == Array(":\\".utf16))
            #expect(resultString.hasSuffix("\\\(name)"))
        }

        @Test
        func `physical canonicalization follows a symbolic link`() throws {
            let token = "\(GetCurrentProcessId())-\(GetTickCount64())"
            let targetName = "swift-windows-32-canonical-target-\(token).tmp"
            let linkName = "swift-windows-32-canonical-link-\(token).tmp"
            let target = Array(targetName.utf16) + [0]
            let link = Array(linkName.utf16) + [0]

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
            defer {
                _ = target.withUnsafeBufferPointer { targetPointer in
                    unsafe DeleteFileW(targetPointer.baseAddress)
                }
            }

            let created = link.withUnsafeBufferPointer { linkPointer in
                target.withUnsafeBufferPointer { targetPointer in
                    unsafe CreateSymbolicLinkW(
                        linkPointer.baseAddress,
                        targetPointer.baseAddress,
                        DWORD(SYMBOLIC_LINK_FLAG_ALLOW_UNPRIVILEGED_CREATE)
                    )
                }
            }
            guard created != 0 else {
                Issue.record("Could not create symbolic link: \(GetLastError())")
                return
            }
            defer {
                _ = link.withUnsafeBufferPointer { linkPointer in
                    unsafe DeleteFileW(linkPointer.baseAddress)
                }
            }

            let targetCanonical = try target.withUnsafeBufferPointer { targetPointer in
                let borrowed = unsafe Path.Borrowed(
                    targetPointer.baseAddress!,
                    count: Cardinal(UInt(targetPointer.indices.dropLast().count))
                )
                let result = try Path.Canonical.canonicalize(borrowed)
                return unsafe result.withUnsafePointer {
                    unsafe Swift.String(decodingCString: $0, as: UTF16.self)
                }
            }
            let linkCanonical = try link.withUnsafeBufferPointer { linkPointer in
                let borrowed = unsafe Path.Borrowed(
                    linkPointer.baseAddress!,
                    count: Cardinal(UInt(linkPointer.indices.dropLast().count))
                )
                let result = try Path.Canonical.canonicalize(borrowed)
                return unsafe result.withUnsafePointer {
                    unsafe Swift.String(decodingCString: $0, as: UTF16.self)
                }
            }

            #expect(linkCanonical == targetCanonical)
        }

        @Test
        func `physical canonicalization supports an extended path beyond MAX_PATH`() throws {
            let currentPath = Array(".".utf16) + [0]
            let current = try currentPath.withUnsafeBufferPointer { pathPointer in
                let borrowed = unsafe Path.Borrowed(
                    pathPointer.baseAddress!,
                    count: Cardinal(UInt(pathPointer.indices.dropLast().count))
                )
                let result = try Path.Canonical.canonicalize(borrowed)
                return unsafe result.withUnsafePointer {
                    unsafe Swift.String(decodingCString: $0, as: UTF16.self)
                }
            }

            let token = "\(GetCurrentProcessId())-\(GetTickCount64())"
            let suffix = "-\(token)"
            let component =
                Swift.String(repeating: "x", count: 240 - suffix.count)
                + suffix
            let root = current.hasPrefix(#"\\?\"#) ? current : #"\\?\"# + current
            let extendedPath = root + "\\" + component
            let path = Array(extendedPath.utf16) + [0]

            let created = path.withUnsafeBufferPointer { pathPointer in
                unsafe CreateDirectoryW(pathPointer.baseAddress, nil)
            }
            guard created else {
                Issue.record("Could not create extended-path test directory: \(GetLastError())")
                return
            }
            defer {
                _ = path.withUnsafeBufferPointer { pathPointer in
                    unsafe RemoveDirectoryW(pathPointer.baseAddress)
                }
            }

            let resultString = try path.withUnsafeBufferPointer { pathPointer in
                let borrowed = unsafe Path.Borrowed(
                    pathPointer.baseAddress!,
                    count: Cardinal(UInt(pathPointer.indices.dropLast().count))
                )
                let result = try Path.Canonical.canonicalize(borrowed)
                return unsafe result.withUnsafePointer {
                    unsafe Swift.String(decodingCString: $0, as: UTF16.self)
                }
            }

            #expect(resultString.utf16.count > Int(MAX_PATH))
            #expect(resultString == extendedPath)
        }

        @Test
        func `lexical resolve succeeds where physical canonicalization reports not found`() throws {
            let missing =
                "C:\\swift-windows-32-canonical-missing-\(GetCurrentProcessId())-\(GetTickCount64())"
            let path = Array(missing.utf16) + [0]

            let lexical = try path.withUnsafeBufferPointer { pathPointer in
                let unsafePath = unsafe UnsafeRawPointer(pathPointer.baseAddress!)
                    .assumingMemoryBound(to: UInt16.self)
                return unsafe try Path.Canonical.resolve(unsafePath: unsafePath)
            }
            #expect(!lexical.isEmpty)

            #expect(throws: Path.Canonical.Error.path(.notFound)) {
                _ = try path.withUnsafeBufferPointer { pathPointer in
                    let borrowed = unsafe Path.Borrowed(
                        pathPointer.baseAddress!,
                        count: Cardinal(UInt(pathPointer.indices.dropLast().count))
                    )
                    _ = try Path.Canonical.canonicalize(borrowed)
                }
            }
        }
    }

    extension Path.Canonical.Test.`Edge Case` {
        @Test
        func `physical canonicalization reports a symbolic-link loop`() throws {
            let token = "\(GetCurrentProcessId())-\(GetTickCount64())"
            let firstName = "swift-windows-32-canonical-loop-first-\(token)"
            let secondName = "swift-windows-32-canonical-loop-second-\(token)"
            let first = Array(firstName.utf16) + [0]
            let second = Array(secondName.utf16) + [0]

            let createdFirst = first.withUnsafeBufferPointer { firstPointer in
                second.withUnsafeBufferPointer { secondPointer in
                    unsafe CreateSymbolicLinkW(
                        firstPointer.baseAddress,
                        secondPointer.baseAddress,
                        DWORD(SYMBOLIC_LINK_FLAG_ALLOW_UNPRIVILEGED_CREATE)
                    )
                }
            }
            guard createdFirst != 0 else {
                Issue.record("Could not create first loop link: \(GetLastError())")
                return
            }
            defer {
                _ = first.withUnsafeBufferPointer { firstPointer in
                    unsafe DeleteFileW(firstPointer.baseAddress)
                }
            }

            let createdSecond = second.withUnsafeBufferPointer { secondPointer in
                first.withUnsafeBufferPointer { firstPointer in
                    unsafe CreateSymbolicLinkW(
                        secondPointer.baseAddress,
                        firstPointer.baseAddress,
                        DWORD(SYMBOLIC_LINK_FLAG_ALLOW_UNPRIVILEGED_CREATE)
                    )
                }
            }
            guard createdSecond != 0 else {
                Issue.record("Could not create second loop link: \(GetLastError())")
                return
            }
            defer {
                _ = second.withUnsafeBufferPointer { secondPointer in
                    unsafe DeleteFileW(secondPointer.baseAddress)
                }
            }

            #expect(throws: Path.Canonical.Error.path(.loop)) {
                _ = try first.withUnsafeBufferPointer { firstPointer in
                    let borrowed = unsafe Path.Borrowed(
                        firstPointer.baseAddress!,
                        count: Cardinal(UInt(firstPointer.indices.dropLast().count))
                    )
                    _ = try Path.Canonical.canonicalize(borrowed)
                }
            }
        }

        @Test
        func `lexical resolve with small buffer throws`() {
            let path = Array("C:\\Windows\\System32".utf16) + [0]
            var buffer = [UInt16](repeating: 0, count: 5)

            #expect(throws: Path.Canonical.Error.self) {
                try path.withUnsafeBufferPointer { pathPtr in
                    try buffer.withUnsafeMutableBufferPointer { bufferPtr in
                        let wpath = unsafe UnsafeRawPointer(pathPtr.baseAddress!).assumingMemoryBound(
                            to: UInt16.self
                        )
                        _ = unsafe try Path.Canonical.resolve(unsafePath: wpath, into: bufferPtr)
                    }
                }
            }
        }

        @Test
        func `an empty buffer is too small for a resolved path`() {
            let path = Array("C:\\Windows".utf16) + [0]
            #expect(throws: Path.Canonical.Error.platform(Error::Error(code: .win32(DWORD(ERROR_INSUFFICIENT_BUFFER))))) {
                _ = try unsafe Path.Canonical.resolve(unsafePath: path, into: UnsafeMutableBufferPointer(start: nil, count: 0))
            }
        }
    }

#endif
