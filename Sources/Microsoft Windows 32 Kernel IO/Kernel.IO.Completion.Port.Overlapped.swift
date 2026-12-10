#if IO && os(Windows)
    internal import Error
    public import WinSDK

    extension Microsoft.Windows.`32`.Kernel.IO.Completion.Port {

        @safe
        // swift-linter:disable:next unchecked sendable without reason
        // REASON: a value copy of the C OVERLAPPED; its pointer and handle fields are values for the kernel, not storage that copies of this type share.
        @frozen public struct Overlapped: @unchecked Sendable {

            @usableFromInline
            internal var raw: OVERLAPPED

            @inlinable
            public init() {
                unsafe raw = unsafe OVERLAPPED()
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Overlapped {

        @inlinable
        public var offset: Int64 {
            get { unsafe Int64(raw.Offset) | (Int64(raw.OffsetHigh) << 32) }
            set {
                unsafe raw.Offset = DWORD(truncatingIfNeeded: newValue)
                unsafe raw.OffsetHigh = DWORD(truncatingIfNeeded: newValue >> 32)
            }
        }
    }

#endif
