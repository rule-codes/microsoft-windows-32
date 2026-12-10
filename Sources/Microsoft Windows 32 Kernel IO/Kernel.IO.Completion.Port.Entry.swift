#if IO && os(Windows)
    internal import Error
    public import WinSDK

    extension Microsoft.Windows.`32`.Kernel.IO.Completion.Port {

        @safe
        // swift-linter:disable:next unchecked sendable without reason
        // REASON: a value copy of the C OVERLAPPED_ENTRY; its pointer fields are addresses the kernel wrote, not storage that copies of this type share.
        @frozen public struct Entry: @unchecked Sendable {

            @usableFromInline
            internal var raw: OVERLAPPED_ENTRY

            @inlinable
            public init() {
                unsafe raw = unsafe OVERLAPPED_ENTRY()
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Entry {

        @unsafe
        @inlinable
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the pointer is the Win32 call's own argument or result; this target is the system-call layer, and the layer above gives the safe forms.
        public var overlapped: UnsafeMutablePointer<Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Overlapped>? {
            guard let rawPtr = unsafe raw.lpOverlapped else { return nil }
            return unsafe UnsafeMutableRawPointer(rawPtr)
                .assumingMemoryBound(to: Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Overlapped.self)
        }

        @inlinable
        public var key: Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Key {
            unsafe Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Key(rawValue: raw.lpCompletionKey)
        }
    }

    extension Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Entry {

        public var bytes: Bytes { Bytes(entry: self) }
    }

#endif
