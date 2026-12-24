#if Kernel
    extension Microsoft.Windows32.Kernel.Directory.Working {

        public enum Error: Swift.Error, Swift.Hashable {

            case path(Path.Resolution.Error)

            case platform(Error::Error)
        }
    }

    extension Microsoft.Windows32.Kernel.Directory.Working.Error: CustomStringConvertible {
        public var description: Swift.String {
            switch self {
            case .path(let e): return "working directory: \(e)"
            case .platform(let e): return "working directory: \(e)"
            }
        }
    }
#endif
