#if IO && os(Windows)
    internal import Error

    extension Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Write {

        @frozen public enum Result: Sendable, Equatable {

            case pending

            case completed(bytes: UInt32)
        }
    }

#endif
