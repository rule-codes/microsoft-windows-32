#if StandardLibraryExtensions && os(Windows)
    internal import WinSDK

    extension Microsoft.Windows32.Kernel.Socket.Accept {

        @frozen
        public struct Result: ~Copyable, Sendable {

            public var descriptor: Microsoft.Windows32.Kernel.Socket.Descriptor

            public var address: Microsoft.Windows32.Kernel.Socket.Address.Storage

            public init(
                descriptor: consuming Microsoft.Windows32.Kernel.Socket.Descriptor,
                address: Microsoft.Windows32.Kernel.Socket.Address.Storage
            ) {
                self.descriptor = descriptor
                self.address = address
            }
        }
    }
#endif
