#if File
    #if os(Windows)
        internal import Synchronization
        internal import WinSDK
    #endif

    extension Microsoft.Windows32.Kernel.Pipe {

        public enum End: Sendable {
            case read
            case write
        }
    }

    #if os(Windows)
        private let pipeSerial = Atomic<UInt64>(0)

        extension Microsoft.Windows32.Kernel.Pipe {

            public static func overlapped(_ end: End) throws(Error) -> Descriptors {
                let serial = pipeSerial.wrappingAdd(1, ordering: .relaxed).newValue
                var ticks = LARGE_INTEGER()
                _ = unsafe QueryPerformanceCounter(&ticks)
                let name =
                    Array(
                        "\\\\.\\pipe\\rule-codes-\(GetCurrentProcessId())-\(unsafe ticks.QuadPart)-\(serial)".utf16
                    ) + [0]
                let capacity: DWORD = 65_536

                let parent: HANDLE? = name.withUnsafeBufferPointer { name in
                    unsafe CreateNamedPipeW(
                        name.baseAddress,
                        DWORD(end == .read ? PIPE_ACCESS_INBOUND : PIPE_ACCESS_OUTBOUND)
                            | DWORD(FILE_FLAG_OVERLAPPED) | DWORD(FILE_FLAG_FIRST_PIPE_INSTANCE),
                        DWORD(PIPE_TYPE_BYTE) | DWORD(PIPE_WAIT) | DWORD(PIPE_REJECT_REMOTE_CLIENTS),
                        1,
                        capacity,
                        capacity,
                        0,
                        nil
                    )
                }
                guard let parent = unsafe parent, unsafe parent != INVALID_HANDLE_VALUE else {
                    throw Error.current()
                }
                let own = Microsoft.Windows32.Kernel.Descriptor(_raw: UInt(bitPattern: parent))

                var security = unsafe SECURITY_ATTRIBUTES()
                unsafe security.nLength = unsafe DWORD(MemoryLayout<SECURITY_ATTRIBUTES>.size)
                unsafe security.bInheritHandle = true

                let child: HANDLE? = name.withUnsafeBufferPointer { name in
                    unsafe CreateFileW(
                        name.baseAddress,
                        end == .read ? DWORD(GENERIC_WRITE) : DWORD(GENERIC_READ) | DWORD(FILE_WRITE_ATTRIBUTES),
                        0,
                        &security,
                        DWORD(OPEN_EXISTING),
                        0,
                        nil
                    )
                }
                guard let child = unsafe child, unsafe child != INVALID_HANDLE_VALUE else {
                    throw Error.current()
                }
                let other = Microsoft.Windows32.Kernel.Descriptor(_raw: UInt(bitPattern: child))

                switch end {
                case .read: return Descriptors(read: own, write: other)
                case .write: return Descriptors(read: other, write: own)
                }
            }
        }
    #endif
#endif
