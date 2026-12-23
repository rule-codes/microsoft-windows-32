#if Kernel
    extension Microsoft.Windows32.Kernel.Directory.Working {

        public enum Error: Swift.Error {

            case path(Path.Resolution.Error)

            case platform(Error::Error)
        }
    }

    extension Microsoft.Windows32.Kernel.Directory.Working.Error: Equatable {
        public static func == (lhs: Self, rhs: Self) -> Bool {
            switch (lhs, rhs) {
            case (.path(let l), .path(let r)): return l == r
            case (.platform(let l), .platform(let r)): return l == r
            default: return false
            }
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

    extension Microsoft.Windows32.Kernel.Directory.Working.Error: Swift.Hashable {}
#endif
