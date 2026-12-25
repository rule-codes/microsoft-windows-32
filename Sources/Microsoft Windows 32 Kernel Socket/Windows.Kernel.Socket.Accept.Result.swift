#if StandardLibraryExtensions && os(Windows)
    internal import WinSDK

    extension Microsoft.Windows32.Kernel.Socket {

        public enum Accept {}
    }

    extension Microsoft.Windows32.Kernel.Socket.Accept {

        public static func accept(
            _ socket: borrowing Microsoft.Windows32.Kernel.Socket.Descriptor
        ) throws(Microsoft.Windows32.Kernel.Socket.Error) -> Result {
            let listener = socket._rawValue
            var address = Microsoft.Windows32.Kernel.Socket.Address.Storage()
            let raw = unsafe try address.withUnsafeMutableAddress {
                pointer,
                length throws(Microsoft.Windows32.Kernel.Socket.Error) in
                unsafe try Microsoft.Windows32.Kernel.Socket.accept(
                    listener,
                    address: pointer,
                    addressLength: length
                )
            }
            return Result(descriptor: Microsoft.Windows32.Kernel.Socket.Descriptor(_rawValue: raw), address: address)
        }
    }
#endif
