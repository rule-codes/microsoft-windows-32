#if IO && os(Windows)
    public import Error

    extension Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Read {

        public enum Result: Sendable, Equatable {

            case pending

            case completed(bytes: UInt32)
        }
    }

#endif
