#if IO && os(Windows)
    internal import Error
    public import WinSDK

    extension Microsoft.Windows32.Kernel.IO.Completion.Port {

        @safe
        @frozen public struct Entry {

            @usableFromInline
            internal var raw: OVERLAPPED_ENTRY

            @inlinable
            public init() {
                unsafe raw = unsafe OVERLAPPED_ENTRY()
            }
        }
    }

    extension Microsoft.Windows32.Kernel.IO.Completion.Port.Entry {

        @unsafe
        @inlinable
        public var overlapped: UnsafeMutablePointer<Microsoft.Windows32.Kernel.IO.Completion.Port.Overlapped>? {
            guard let rawPtr = unsafe raw.lpOverlapped else { return nil }
            return unsafe UnsafeMutableRawPointer(rawPtr)
                .assumingMemoryBound(to: Microsoft.Windows32.Kernel.IO.Completion.Port.Overlapped.self)
        }

        @inlinable
        public var key: Microsoft.Windows32.Kernel.IO.Completion.Port.Key {
            unsafe Microsoft.Windows32.Kernel.IO.Completion.Port.Key(rawValue: raw.lpCompletionKey)
        }
    }

    extension Microsoft.Windows32.Kernel.IO.Completion.Port.Entry {

        public var bytes: Bytes { Bytes(entry: self) }
    }

#endif
