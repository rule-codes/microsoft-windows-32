#if Kernel
    extension Microsoft.Windows32.Kernel.IO.Write {

        public enum Error: Swift.Error {
            case handle(Microsoft.Windows32.Kernel.Descriptor.Validity.Error)
            case blocking(Microsoft.Windows32.Kernel.IO.Blocking.Error)
            case platform(Error::Error)
        }
    }

    extension Microsoft.Windows32.Kernel.IO.Write.Error: Equatable {
        public static func == (lhs: Self, rhs: Self) -> Bool {
            switch (lhs, rhs) {
            case (.handle(let l), .handle(let r)): return l == r
            case (.blocking(let l), .blocking(let r)): return l == r
            case (.platform(let l), .platform(let r)): return l == r
            default: return false
            }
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

    extension Microsoft.Windows32.Kernel.IO.Write.Error: Swift.Hashable {}
#endif
