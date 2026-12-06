#if StandardLibraryExtensions && os(Windows)
    extension Microsoft.Windows.`32`.Kernel.Socket.Connect {

        public enum Start: Sendable, Equatable {

            case connected

            case pending
        }
    }
#endif
