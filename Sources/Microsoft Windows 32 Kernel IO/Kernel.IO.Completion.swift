#if IO && os(Windows)
    internal import Error

    extension Microsoft.Windows.`32`.Kernel.IO {

        public enum Completion {}
    }

#endif
