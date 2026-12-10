#if IO && os(Windows)
    internal import Error

    extension Microsoft.Windows.`32`.Kernel.IO {

        @frozen public enum Completion {}
    }

#endif
