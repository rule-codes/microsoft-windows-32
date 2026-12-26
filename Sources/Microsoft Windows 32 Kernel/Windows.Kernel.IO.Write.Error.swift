#if Kernel
    extension Microsoft.Windows32.Kernel.IO.Write {

        public enum Error: Swift.Error, Swift.Hashable {
            case handle(Microsoft.Windows32.Kernel.Descriptor.Validity.Error)
            case blocking(Microsoft.Windows32.Kernel.IO.Blocking.Error)
            case platform(Error::Error)
        }
    }

    extension Microsoft.Windows32.Kernel.IO.Write.Error: CustomStringConvertible {
        public var description: Swift.String {
            switch self {
            case .handle(let e): return "handle: \(e)"
            case .blocking(let e): return "blocking: \(e)"
            case .platform(let e): return "\(e)"
            }
        }
    }
#endif
