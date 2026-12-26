#if Kernel && os(Windows)
    public import Error

    extension Microsoft.Windows32.Kernel.Thread.Pool {

        // UNFROZEN: a new way to fail joins as the package grows.
        public enum Error: Swift.Error, Sendable, Equatable, Hashable {

            case create(Error::Error)

            case limit(Error::Error)

            case submit(Error::Error)

            case closed
        }
    }

    extension Microsoft.Windows32.Kernel.Thread.Pool.Error: CustomStringConvertible {
        public var description: Swift.String {
            switch self {
            case .create(let error):
                return "thread pool object create failed: \(error)"

            case .limit(let error):
                return "thread pool minimum failed: \(error)"

            case .submit(let error):
                return "thread pool submit failed: \(error)"

            case .closed:
                return "the thread pool cleanup group is closed"
            }
        }
    }

#endif
