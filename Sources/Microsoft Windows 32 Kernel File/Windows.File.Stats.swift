#if File
    internal import Error
    internal import Microsoft_Windows_32
    internal import Path
    internal import Random

    #if os(Windows)
        package import WinSDK

        extension Microsoft.Windows.`32`.File {

            // UNFROZEN: more Windows-only facts about a file may join.
            public struct Stats: Sendable, Equatable {

                public let base: Microsoft.Windows.`32`.Kernel.File.Stats

                public let creationTime: Time::Time.Instant

                @inlinable
                public init(
                    base: Microsoft.Windows.`32`.Kernel.File.Stats,
                    creationTime: Time::Time.Instant
                ) {
                    self.base = base
                    self.creationTime = creationTime
                }
            }
        }

        extension Microsoft.Windows.`32`.File.Stats {

            @inlinable
            public var size: Microsoft.Windows.`32`.Kernel.File.Size { base.size }

            @inlinable
            public var type: Microsoft.Windows.`32`.Kernel.File.Stats.Kind { base.type }

            @inlinable
            public var permissions: Microsoft.Windows.`32`.Kernel.File.Permissions { base.permissions }

            @inlinable
            public var uid: Microsoft.Windows.`32`.Kernel.User.ID { base.uid }

            @inlinable
            public var gid: Microsoft.Windows.`32`.Kernel.Group.ID { base.gid }

            @inlinable
            public var inode: Microsoft.Windows.`32`.Kernel.Inode { base.inode }

            @inlinable
            public var device: Microsoft.Windows.`32`.Kernel.Device { base.device }

            @inlinable
            public var linkCount: Microsoft.Windows.`32`.Kernel.Link.Count { base.linkCount }

            @inlinable
            public var accessTime: Time::Time.Instant { base.accessTime }

            @inlinable
            public var modificationTime: Time::Time.Instant { base.modificationTime }

            @inlinable
            public var changeTime: Time::Time.Instant { base.changeTime }
        }

        extension Microsoft.Windows.`32`.File.Stats {

            public typealias Error = Microsoft.Windows.`32`.Kernel.File.Stats.Error

            public static func get(path: borrowing Path) throws(Error) -> Self {
                try unsafe path.view.withUnsafePointer { ptr throws(Error) in
                    unsafe try get(path: UnsafeRawPointer(ptr).assumingMemoryBound(to: WCHAR.self))
                }
            }

            package static func get(path: UnsafePointer<WCHAR>) throws(Error) -> Self {
                let handle = unsafe CreateFileW(
                    path,
                    DWORD(FILE_READ_ATTRIBUTES),
                    DWORD(FILE_SHARE_READ | FILE_SHARE_WRITE | FILE_SHARE_DELETE),
                    nil,
                    DWORD(OPEN_EXISTING),
                    DWORD(FILE_FLAG_BACKUP_SEMANTICS),
                    nil
                )
                guard unsafe handle != INVALID_HANDLE_VALUE else {
                    throw Error(_windowsError: GetLastError())
                }
                defer { unsafe CloseHandle(handle) }

                var info = BY_HANDLE_FILE_INFORMATION()
                guard unsafe GetFileInformationByHandle(handle, &info) else {
                    throw Error(_windowsError: GetLastError())
                }
                return Self(_from: info)
            }

            public static func lget(path: borrowing Path) throws(Error) -> Self {
                try unsafe path.view.withUnsafePointer { ptr throws(Error) in
                    unsafe try lget(path: UnsafeRawPointer(ptr).assumingMemoryBound(to: WCHAR.self))
                }
            }

            package static func lget(path: UnsafePointer<WCHAR>) throws(Error) -> Self {
                let handle = unsafe CreateFileW(
                    path,
                    DWORD(FILE_READ_ATTRIBUTES),
                    DWORD(FILE_SHARE_READ | FILE_SHARE_WRITE | FILE_SHARE_DELETE),
                    nil,
                    DWORD(OPEN_EXISTING),
                    DWORD(FILE_FLAG_BACKUP_SEMANTICS | FILE_FLAG_OPEN_REPARSE_POINT),
                    nil
                )
                guard unsafe handle != INVALID_HANDLE_VALUE else {
                    throw Error(_windowsError: GetLastError())
                }
                defer { unsafe CloseHandle(handle) }

                var info = BY_HANDLE_FILE_INFORMATION()
                guard unsafe GetFileInformationByHandle(handle, &info) else {
                    throw Error(_windowsError: GetLastError())
                }
                return Self(_from: info)
            }

            package static func get(handle: UInt) throws(Error) -> Self {
                var info = BY_HANDLE_FILE_INFORMATION()
                guard unsafe GetFileInformationByHandle(Microsoft.Windows.`32`.Kernel.Descriptor.handle(from: handle), &info)
                else {
                    throw Error(_windowsError: GetLastError())
                }
                return Self(_from: info)
            }

            public static func get(
                descriptor: borrowing Microsoft.Windows.`32`.Kernel.Descriptor
            ) throws(Error) -> Self {
                try get(handle: descriptor._rawValue)
            }
        }

        extension Microsoft.Windows.`32`.File.Stats {

            internal init(_from info: BY_HANDLE_FILE_INFORMATION) {
                self.init(
                    base: Microsoft.Windows.`32`.Kernel.File.Stats(_from: info),
                    creationTime: Time::Time.Instant(_from: info.ftCreationTime)
                )
            }
        }

        extension Microsoft.Windows.`32`.Kernel.File.Stats.Error {

            internal init(_windowsError error: DWORD) {
                let errorCode = Error::Error.Code.win32(error)
                if let e = Microsoft.Windows.`32`.Kernel.Descriptor.Validity.Error(code: errorCode) {
                    self = .handle(e)
                    return
                }
                self = .platform(Error::Error(code: errorCode))
            }
        }

        extension Time::Time.Instant {

            internal init(_from ft: FILETIME) {

                let intervals = (Int64(ft.dwHighDateTime) << 32) | Int64(ft.dwLowDateTime)

                let epochOffset: Int64 = 116_444_736_000_000_000
                let unixIntervals = intervals - epochOffset
                let seconds = unixIntervals / 10_000_000
                let nanoseconds = Int32((unixIntervals % 10_000_000) * 100)
                self.init(
                    _unchecked: (),
                    secondsSinceUnixEpoch: seconds,
                    nanosecondFraction: nanoseconds
                )
            }
        }

    #endif
#endif
