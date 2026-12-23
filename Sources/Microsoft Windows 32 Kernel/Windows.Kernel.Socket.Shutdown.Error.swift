#if Kernel
    extension Microsoft.Windows32.Kernel.Socket.Shutdown {

        public enum Error: Swift.Error {

            case platform(Error::Error)
        }
    }

    extension Microsoft.Windows32.Kernel.Socket.Shutdown.Error: Equatable {
        public static func == (lhs: Self, rhs: Self) -> Bool {
            switch (lhs, rhs) {
            case (.platform(let l), .platform(let r)): return l == r
            }
        }
    }

    extension Microsoft.Windows32.Kernel.Socket.Shutdown.Error: CustomStringConvertible {
        public var description: Swift.String {
            switch self {
            case .platform(let e): return "\(e)"
            }
        }
    }

    extension Microsoft.Windows32.Kernel.Socket.Shutdown.Error: Swift.Hashable {}
#endif
