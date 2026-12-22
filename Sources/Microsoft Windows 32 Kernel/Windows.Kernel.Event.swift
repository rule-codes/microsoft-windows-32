#if Kernel && os(Windows)
    internal import WinSDK

    extension Microsoft.Windows32.Kernel {
        @frozen public struct Event: ~Copyable, Sendable {
            package let descriptor: Descriptor

            public init(reset: Reset = .manual) throws(Microsoft.Windows32.Kernel.Event.Error) {
                guard let handle = unsafe CreateEventW(nil, reset == .manual, false, nil) else {
                    throw .platform(.win32(GetLastError()))
                }
                descriptor = Descriptor(_raw: UInt(bitPattern: handle))
            }
        }
    }

    extension Microsoft.Windows32.Kernel.Event {
        public func signal() throws(Error) {
            let handle = unsafe HANDLE(bitPattern: descriptor._raw)
            guard unsafe SetEvent(handle) else {
                throw .platform(.win32(GetLastError()))
            }
        }

        public func wait(timeout: UInt32) throws(Error) -> Bool {
            let handle = unsafe HANDLE(bitPattern: descriptor._raw)
            switch unsafe WaitForSingleObject(handle, timeout) {
            case UInt32(WAIT_OBJECT_0): return true
            case UInt32(WAIT_TIMEOUT): return false
            default: throw .platform(.win32(GetLastError()))
            }
        }
    }
#endif
