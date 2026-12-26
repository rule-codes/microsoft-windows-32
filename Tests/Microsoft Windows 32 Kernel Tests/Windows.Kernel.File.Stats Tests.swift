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
    import Path
    import String

    extension Microsoft.Windows32.Kernel.File.Stats {
        enum Test {
            @Suite struct Integration {}
        }
    }

    extension Microsoft.Windows32.Kernel.File.Stats.Test.Integration {

        @Test
        func `lget classifies a directory symbolic link as a symbolic link`() throws {
            let token = "\(GetCurrentProcessId())-\(GetTickCount64())"
            let directory = Array("swift-windows-32-stats-target-\(token)".utf16) + [0]
            let link = Array("swift-windows-32-stats-link-\(token)".utf16) + [0]

            let made = directory.withUnsafeBufferPointer { unsafe CreateDirectoryW($0.baseAddress, nil) }
            guard made else {
                Issue.record("Could not create directory: \(GetLastError())")
                return
            }
            defer { _ = directory.withUnsafeBufferPointer { unsafe RemoveDirectoryW($0.baseAddress) } }

            let created = link.withUnsafeBufferPointer { linkPointer in
                directory.withUnsafeBufferPointer { targetPointer in
                    unsafe CreateSymbolicLinkW(
                        linkPointer.baseAddress,
                        targetPointer.baseAddress,
                        DWORD(SYMBOLIC_LINK_FLAG_ALLOW_UNPRIVILEGED_CREATE)
                            | DWORD(SYMBOLIC_LINK_FLAG_DIRECTORY)
                    )
                }
            }
            guard created != 0 else {
                Issue.record("Could not create symbolic link: \(GetLastError())")
                return
            }
            defer { _ = link.withUnsafeBufferPointer { unsafe RemoveDirectoryW($0.baseAddress) } }

            let unfollowed = try link.withUnsafeBufferPointer { buffer in
                let path = unsafe Path.Borrowed(buffer.baseAddress!, count: Cardinal(UInt(buffer.indices.dropLast().count)))
                return try Microsoft.Windows32.Kernel.File.Stats.lget(path: path)
            }
            let followed = try link.withUnsafeBufferPointer { buffer in
                let path = unsafe Path.Borrowed(buffer.baseAddress!, count: Cardinal(UInt(buffer.indices.dropLast().count)))
                return try Microsoft.Windows32.Kernel.File.Stats.get(path: path)
            }

            #expect(unfollowed.type == Microsoft.Windows32.Kernel.File.Stats.Kind.link(.symbolic))
            #expect(followed.type == Microsoft.Windows32.Kernel.File.Stats.Kind.directory)
        }
    }

#endif

#if Kernel
    import Microsoft_Windows_32_Kernel
    import Time
    import Cardinal
    import Tagged
    import Testing

    @Suite struct `Windows.Kernel.File.Stats Tests` {
        @Test
        func `equal when every field matches`() throws {
            let instant = Time.Instant(secondsSinceUnixEpoch: 0)
            let stats = Microsoft.Windows32.Kernel.File.Stats(
                size: .kilobyte,
                type: .regular,
                permissions: .standard,
                uid: .root,
                gid: .root,
                inode: 1,
                device: 2,
                linkCount: .init(_unchecked: 1),
                accessTime: instant,
                modificationTime: instant,
                changeTime: instant
            )
            #expect(stats == stats)
            #expect(stats.size == .kilobyte)
        }

    }
#endif
