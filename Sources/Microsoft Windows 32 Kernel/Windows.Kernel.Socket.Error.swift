#if Kernel
    extension Microsoft.Windows.`32`.Kernel.Socket {

        public enum Error: Swift.Error, Sendable {

            case platform(Error::Error)
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Socket.Error: Equatable {
        public static func == (lhs: Self, rhs: Self) -> Bool {
            switch (lhs, rhs) {
            case (.platform(let l), .platform(let r)): return l == r
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Socket.Error: CustomStringConvertible {
        public var description: Swift.String {
            switch self {
            case .platform(let e): return "\(e)"
            }
        }
    }
#endif
