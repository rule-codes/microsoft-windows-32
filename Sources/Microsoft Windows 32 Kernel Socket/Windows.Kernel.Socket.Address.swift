#if StandardLibraryExtensions && os(Windows)
    extension Microsoft.Windows.`32`.Kernel.Socket {

        public enum Address: Sendable {}
    }
#endif
