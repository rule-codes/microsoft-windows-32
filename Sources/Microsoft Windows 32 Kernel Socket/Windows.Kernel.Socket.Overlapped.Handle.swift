#if StandardLibraryExtensions && IO && os(Windows)
    extension Microsoft.Windows32.Kernel.Socket.Overlapped {

        public struct Handle: Sendable, Equatable, Hashable {
            package let _rawValue: UInt

            public init(_ socket: borrowing Microsoft.Windows32.Kernel.Socket.Descriptor) {
                self._rawValue = socket._rawValue
            }
        }
    }
#endif
