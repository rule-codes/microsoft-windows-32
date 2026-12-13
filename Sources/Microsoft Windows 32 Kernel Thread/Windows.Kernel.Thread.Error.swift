#if Kernel && os(Windows)

    public import Error

    extension Microsoft.Windows.`32`.Kernel.Thread {

        // UNFROZEN: a new way to fail joins as the package grows.
        public enum Error: Swift.Error, Sendable, Equatable, Hashable {

            case create(Error::Error)

            case index(Error::Error)

            case join(Error::Error)

            case description(Error::Error)

            case priority(Error::Error)
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Thread.Error: CustomStringConvertible {
        public var description: Swift.String {
            switch self {
            case .create(let error):
                return "thread create failed: \(error)"

            case .index(let error):
                return "thread index allocation failed: \(error)"

            case .join(let error):
                return "thread join failed: \(error)"

            case .description(let error):
                return "thread description failed: \(error)"

            case .priority(let error):
                return "thread priority failed: \(error)"
            }
        }
    }

#endif
