#if File && os(Windows)
    public import WinSDK

    extension Microsoft.Windows.`32`.Kernel.File.Times {

        package static func set(
            creation creationTime: FILETIME? = nil,
            access lastAccessTime: FILETIME? = nil,
            modification lastWriteTime: FILETIME? = nil,
            on handle: UInt
        ) throws(Microsoft.Windows.`32`.Kernel.File.Times.Error) {
            let success = unsafe creationTime.withOptionalPointer { creationPointer in
                unsafe lastAccessTime.withOptionalPointer { accessPointer in
                    unsafe lastWriteTime.withOptionalPointer { writePointer in
                        unsafe SetFileTime(
                            Microsoft.Windows.`32`.Kernel.Descriptor.handle(from: handle),
                            creationPointer,
                            accessPointer,
                            writePointer
                        )
                    }
                }
            }

            guard success else {
                throw .platform(
                    Error::Error(code: Error::Error.captureLastError())
                )
            }
        }

        @inlinable
        @discardableResult
        package static func set(
            creation creationTime: UnsafePointer<FILETIME>?,
            access lastAccessTime: UnsafePointer<FILETIME>?,
            modification lastWriteTime: UnsafePointer<FILETIME>?,
            on handle: UInt
        ) -> Bool {
            unsafe SetFileTime(
                Microsoft.Windows.`32`.Kernel.Descriptor.handle(from: handle),
                creationTime,
                lastAccessTime,
                lastWriteTime
            )
        }

        package static func getTimes(
            _ handle: UInt
        ) -> (creation: FILETIME, access: FILETIME, write: FILETIME)? {
            var creation = FILETIME()
            var access = FILETIME()
            var write = FILETIME()

            guard
                unsafe GetFileTime(
                    Microsoft.Windows.`32`.Kernel.Descriptor.handle(from: handle),
                    &creation,
                    &access,
                    &write
                )
            else {
                return nil
            }

            return (creation, access, write)
        }
    }

    extension Optional where Wrapped == FILETIME {
        fileprivate func withOptionalPointer<Result>(
            _ body: (UnsafePointer<FILETIME>?) -> Result
        ) -> Result {
            switch self {
            case .none:
                return body(nil)

            case .some(let value):
                return withUnsafePointer(to: value) { unsafe body($0) }
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.File.Times {

        public static func set(
            creation creationTime: FILETIME? = nil,
            access lastAccessTime: FILETIME? = nil,
            modification lastWriteTime: FILETIME? = nil,
            on descriptor: borrowing Microsoft.Windows.`32`.Kernel.Descriptor
        ) throws(Microsoft.Windows.`32`.Kernel.File.Times.Error) {
            try set(
                creation: creationTime,
                access: lastAccessTime,
                modification: lastWriteTime,
                on: descriptor._rawValue
            )
        }

        @inlinable
        @discardableResult
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the pointer is the Win32 call's own argument or result; this target is the system-call layer, and the layer above gives the safe forms.
        public static func set(
            creation creationTime: UnsafePointer<FILETIME>?,
            access lastAccessTime: UnsafePointer<FILETIME>?,
            modification lastWriteTime: UnsafePointer<FILETIME>?,
            on descriptor: borrowing Microsoft.Windows.`32`.Kernel.Descriptor
        ) -> Bool {
            unsafe set(
                creation: creationTime,
                access: lastAccessTime,
                modification: lastWriteTime,
                on: descriptor._rawValue
            )
        }

        public static func getTimes(
            _ descriptor: borrowing Microsoft.Windows.`32`.Kernel.Descriptor
        ) -> (creation: FILETIME, access: FILETIME, write: FILETIME)? {
            getTimes(descriptor._rawValue)
        }
    }

    extension Microsoft.Windows.`32`.Kernel.File {

        package static func fileTimeFromUnix(_ time: Time::Time.Instant) -> FILETIME {

            let epochDifference: UInt64 = 116_444_736_000_000_000

            let windowsTime =
                UInt64(time.seconds) * 10_000_000
                + UInt64(time.nanoseconds) / 100
                + epochDifference

            return FILETIME(
                dwLowDateTime: DWORD(windowsTime & 0xFFFF_FFFF),
                dwHighDateTime: DWORD(windowsTime >> 32)
            )
        }

        package static func unixFromFileTime(_ fileTime: FILETIME) -> Int64 {

            let epochDifference: UInt64 = 116_444_736_000_000_000

            let windowsTime =
                (UInt64(fileTime.dwHighDateTime) << 32) | UInt64(fileTime.dwLowDateTime)

            return Int64((windowsTime - epochDifference) / 10_000_000)
        }

        package static func currentFileTime() -> FILETIME {
            var fileTime = FILETIME()
            unsafe GetSystemTimeAsFileTime(&fileTime)
            return fileTime
        }
    }

    extension Microsoft.Windows.`32`.Kernel.File {

        @frozen public struct BasicInfo: Sendable {

            package var creationTime: LARGE_INTEGER

            package var lastAccessTime: LARGE_INTEGER

            package var lastWriteTime: LARGE_INTEGER

            package var changeTime: LARGE_INTEGER

            package var fileAttributes: DWORD

            public init() {
                self.creationTime = LARGE_INTEGER()
                self.lastAccessTime = LARGE_INTEGER()
                self.lastWriteTime = LARGE_INTEGER()
                self.changeTime = LARGE_INTEGER()
                self.fileAttributes = 0
            }

            init(_ info: FILE_BASIC_INFO) {
                self.creationTime = info.CreationTime
                self.lastAccessTime = info.LastAccessTime
                self.lastWriteTime = info.LastWriteTime
                self.changeTime = info.ChangeTime
                self.fileAttributes = info.FileAttributes
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.File.BasicInfo {
        func toFileBasicInfo() -> FILE_BASIC_INFO {
            FILE_BASIC_INFO(
                CreationTime: creationTime,
                LastAccessTime: lastAccessTime,
                LastWriteTime: lastWriteTime,
                ChangeTime: changeTime,
                FileAttributes: fileAttributes
            )
        }
    }

    extension Microsoft.Windows.`32`.Kernel.File {

        package static func getBasicInfo(
            _ handle: UInt
        ) throws(Microsoft.Windows.`32`.Kernel.File.Stats.Error) -> BasicInfo {
            var info = FILE_BASIC_INFO()

            let success = unsafe GetFileInformationByHandleEx(
                Microsoft.Windows.`32`.Kernel.Descriptor.handle(from: handle),
                FileBasicInfo,
                &info,
                DWORD(MemoryLayout<FILE_BASIC_INFO>.size)
            )

            guard success else {
                throw .platform(
                    Error::Error(code: Error::Error.captureLastError())
                )
            }

            return BasicInfo(info)
        }

        package static func setBasicInfo(
            _ handle: UInt,
            _ info: BasicInfo
        ) throws(Microsoft.Windows.`32`.Kernel.File.Attributes.Error) {
            var fileInfo = info.toFileBasicInfo()

            let success = unsafe SetFileInformationByHandle(
                Microsoft.Windows.`32`.Kernel.Descriptor.handle(from: handle),
                FileBasicInfo,
                &fileInfo,
                DWORD(MemoryLayout<FILE_BASIC_INFO>.size)
            )

            guard success else {
                throw .platform(
                    Error::Error(code: Error::Error.captureLastError())
                )
            }
        }

        public static func getBasicInfo(
            _ descriptor: borrowing Microsoft.Windows.`32`.Kernel.Descriptor
        ) throws(Microsoft.Windows.`32`.Kernel.File.Stats.Error) -> BasicInfo {
            try getBasicInfo(descriptor._rawValue)
        }

        public static func setBasicInfo(
            _ descriptor: borrowing Microsoft.Windows.`32`.Kernel.Descriptor,
            _ info: BasicInfo
        ) throws(Microsoft.Windows.`32`.Kernel.File.Attributes.Error) {
            try setBasicInfo(descriptor._rawValue, info)
        }

    }

    extension Microsoft.Windows.`32`.Kernel.File {

        package static func touch(_ handle: UInt) -> Bool {
            var now = FILETIME()
            unsafe GetSystemTimeAsFileTime(&now)
            return unsafe SetFileTime(Microsoft.Windows.`32`.Kernel.Descriptor.handle(from: handle), nil, &now, &now)
        }

        public static func touch(_ descriptor: borrowing Microsoft.Windows.`32`.Kernel.Descriptor) -> Bool {
            touch(descriptor._rawValue)
        }
    }

#endif
