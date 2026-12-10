#if Kernel && os(Windows)

    public import Error

    extension Microsoft.Windows.`32`.Kernel.Thread {

        @frozen public enum Error: Swift.Error, Sendable, Equatable, Hashable {

            case create(Error::Error)

            case index(Error::Error)

            case join(Error::Error)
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
            }
        }
    }

#endif
