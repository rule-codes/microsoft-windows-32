#if Kernel
    extension Microsoft.Windows32.Kernel.File.System.Stats {

        public enum Error: Swift.Error, Equatable {
            case path(Path.Resolution.Error)
            case handle(Microsoft.Windows32.Kernel.Descriptor.Validity.Error)
            case platform(Error::Error)
        }
    }

    extension Microsoft.Windows32.Kernel.File.System.Stats.Error: CustomStringConvertible {
        public var description: Swift.String {
            switch self {
            case .path(let e): return "path: \(e)"
            case .handle(let e): return "handle: \(e)"
            case .platform(let e): return "\(e)"
            }
        }
    }

    extension Microsoft.Windows32.Kernel.File.System.Stats.Error: Swift.Hashable {}
#endif
