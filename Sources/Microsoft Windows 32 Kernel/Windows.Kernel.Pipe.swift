#if Kernel
    extension Microsoft.Windows32.Kernel {

        public enum Pipe: Sendable {}
    }

    extension Microsoft.Windows32.Kernel.Pipe {
    }

    extension Microsoft.Windows32.Kernel.Pipe.Error: CustomStringConvertible {
        public var description: Swift.String {
            switch self {
            case .handle(let e): return "handle: \(e)"
            case .platform(let e): return "\(e)"
            }
        }
    }
#endif
