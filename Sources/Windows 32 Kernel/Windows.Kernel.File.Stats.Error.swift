#if Kernel
    public import Error

    extension Microsoft.Windows.`32`.Kernel.File.Stats {

        public enum Error: Swift.Error, Sendable, Equatable {

            case handle(Microsoft.Windows.`32`.Kernel.Descriptor.Validity.Error)

            case platform(Error::Error)
        }
    }

    extension Microsoft.Windows.`32`.Kernel.File.Stats.Error: CustomStringConvertible {
        public var description: Swift.String {
            switch self {
            case .handle(let e): return "handle: \(e)"
            case .platform(let e): return "\(e)"
            }
        }
    }
#endif
