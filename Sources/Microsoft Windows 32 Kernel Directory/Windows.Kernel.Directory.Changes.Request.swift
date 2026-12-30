#if Directory && os(Windows)
    internal import WinSDK
    public import String

    extension Microsoft.Windows32.Kernel.Directory.Changes {

        @safe public final class Request {

            public let descriptor: Microsoft.Windows32.Kernel.Descriptor

            public let filter: Microsoft.Windows32.Kernel.Directory.Changes.Filter

            public let subtree: Bool

            private let buffer: UnsafeMutableRawBufferPointer

            private let overlapped: UnsafeMutablePointer<OVERLAPPED>

            private let completed: Microsoft.Windows32.Kernel.Event

            private var pending = false

            public init(
                path: borrowing Path.Borrowed,
                filter: Microsoft.Windows32.Kernel.Directory.Changes.Filter,
                subtree: Bool = false
            ) throws(Microsoft.Windows32.Kernel.Directory.Changes.Error) {
                let handle = unsafe path.withUnsafePointer { pointer in
                    unsafe Microsoft.Windows32.Verbatim.withPath(UnsafeRawPointer(pointer).assumingMemoryBound(to: WCHAR.self)) { path in
                        unsafe CreateFileW(
                            path,
                            DWORD(FILE_LIST_DIRECTORY),
                            DWORD(FILE_SHARE_READ) | DWORD(FILE_SHARE_WRITE) | DWORD(FILE_SHARE_DELETE),
                            nil,
                            DWORD(OPEN_EXISTING),
                            DWORD(FILE_FLAG_BACKUP_SEMANTICS) | DWORD(FILE_FLAG_OVERLAPPED),
                            nil
                        )
                    }
                }
                guard let handle = unsafe handle, unsafe handle != INVALID_HANDLE_VALUE else {
                    throw .open(code: GetLastError())
                }
                self.descriptor = Microsoft.Windows32.Kernel.Descriptor(_raw: UInt(bitPattern: handle))
                do throws(Microsoft.Windows32.Kernel.Event.Error) {
                    self.completed = try Microsoft.Windows32.Kernel.Event(reset: .manual)
                } catch {
                    switch error {
                    case .platform(let code): throw .open(code: code.win32 ?? 0)
                    }
                }
                self.filter = filter
                self.subtree = subtree
                unsafe self.buffer = UnsafeMutableRawBufferPointer.allocate(byteCount: 65_536, alignment: 8)
                unsafe self.overlapped = UnsafeMutablePointer<OVERLAPPED>.allocate(capacity: 1)
            }

            deinit {
                if pending {
                    let handle = unsafe Microsoft.Windows32.Kernel.Descriptor.handle(from: descriptor._rawValue)
                    _ = unsafe CancelIoEx(handle, overlapped)
                    var count: DWORD = 0
                    _ = unsafe GetOverlappedResult(handle, overlapped, &count, true)
                }
                unsafe overlapped.deallocate()
                unsafe buffer.deallocate()
            }
        }
    }

    extension Microsoft.Windows32.Kernel.Directory.Changes.Request {

        public func start() throws(Microsoft.Windows32.Kernel.Directory.Changes.Error) {
            guard !pending else { throw .request(code: DWORD(ERROR_BUSY)) }
            unsafe overlapped.initialize(to: OVERLAPPED())
            unsafe overlapped.pointee.hEvent = Microsoft.Windows32.Kernel.Descriptor.handle(from: completed.descriptor._rawValue)
            let started = unsafe ReadDirectoryChangesW(
                Microsoft.Windows32.Kernel.Descriptor.handle(from: descriptor._rawValue),
                buffer.baseAddress,
                DWORD(buffer.count),
                subtree,
                DWORD(filter),
                nil,
                overlapped,
                nil
            )
            guard started else { throw .request(code: GetLastError()) }
            pending = true
        }

        public func batch(
            length: UInt32
        ) throws(Microsoft.Windows32.Kernel.Directory.Changes.Error) -> Microsoft.Windows32.Kernel.Directory.Changes.Batch {
            guard pending, answered else { throw .request(code: DWORD(ERROR_IO_INCOMPLETE)) }
            pending = false
            let count = Int(length)
            guard unsafe count <= buffer.count else { throw .malformed }
            let bytes = unsafe [UInt8](UnsafeRawBufferPointer(rebasing: buffer[..<count]))
            return try Microsoft.Windows32.Kernel.Directory.Changes.Batch(decoding: bytes)
        }

        public func failed() {
            guard answered else { return }
            pending = false
        }

        private var answered: Bool {
            guard pending else { return true }
            var count: DWORD = 0
            let handle = unsafe Microsoft.Windows32.Kernel.Descriptor.handle(from: descriptor._rawValue)
            return unsafe GetOverlappedResult(handle, overlapped, &count, false) || GetLastError() != DWORD(ERROR_IO_INCOMPLETE)
        }
    }

    extension DWORD {

        fileprivate init(_ filter: Microsoft.Windows32.Kernel.Directory.Changes.Filter) {
            self = filter.rawValue
        }
    }
#endif
