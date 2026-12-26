#if Kernel
    extension Microsoft.Windows32.Kernel.File.Flush {

        public enum Error: Swift.Error, Swift.Hashable {

            case handle(Microsoft.Windows32.Kernel.Descriptor.Validity.Error)

            case platform(Error::Error)
        }
    }

    extension Microsoft.Windows32.Kernel.File.Flush.Error: CustomStringConvertible {
        public var description: Swift.String {
            switch self {
            case .handle(let e): return "handle: \(e)"
            case .platform(let e): return "\(e)"
            }
        }
    }
#endif
