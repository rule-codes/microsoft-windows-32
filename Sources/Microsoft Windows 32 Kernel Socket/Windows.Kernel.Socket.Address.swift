#if StandardLibraryExtensions && os(Windows)
    extension Microsoft.Windows32.Kernel.Socket {

        public enum Address: Sendable {}
    }
#endif
