#if Kernel
    public import Error

    extension Microsoft.Windows32.Kernel.File.Stats {

        public enum Error: Swift.Error, Equatable {

            case handle(Microsoft.Windows32.Kernel.Descriptor.Validity.Error)

            case platform(Error::Error)
        }
    }

    extension Microsoft.Windows32.Kernel.File.Stats.Error: CustomStringConvertible {
        public var description: Swift.String {
            switch self {
            case .handle(let e): return "handle: \(e)"
            case .platform(let e): return "\(e)"
            }
        }
    }

    extension Microsoft.Windows32.Kernel.File.Stats.Error: Swift.Hashable {}
#endif
