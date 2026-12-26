#if Kernel
    extension Microsoft.Windows32.Kernel.Socket {

        public enum Error: Swift.Error, Swift.Hashable {

            case platform(Error::Error)
        }
    }

    extension Microsoft.Windows32.Kernel.Socket.Error: CustomStringConvertible {
        public var description: Swift.String {
            switch self {
            case .platform(let e): return "\(e)"
            }
        }
    }
#endif
