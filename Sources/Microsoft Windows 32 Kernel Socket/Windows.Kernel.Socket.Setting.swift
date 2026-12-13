#if StandardLibraryExtensions && os(Windows)

    extension Microsoft.Windows.`32`.Kernel.Socket {

        public enum Setting: Sendable, Equatable {

            case enabled

            case disabled
        }
    }

#endif
