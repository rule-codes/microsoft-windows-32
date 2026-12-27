#if IO && os(Windows)
    internal import Error
    public import WinSDK

    extension Microsoft.Windows32.Kernel.IO.Completion.Port {

        @safe
        @frozen public struct Overlapped {

            @usableFromInline
            internal var raw: OVERLAPPED

            @inlinable
            public init() {
                unsafe raw = unsafe OVERLAPPED()
            }
        }
    }

    extension Microsoft.Windows32.Kernel.IO.Completion.Port.Overlapped {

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
