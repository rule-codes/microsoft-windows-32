#if IO && os(Windows)
    extension Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Dequeue {

        @frozen
        public enum Status: Sendable, Equatable {

            case ok

            case platform(Error::Error)
        }
    }

#endif
