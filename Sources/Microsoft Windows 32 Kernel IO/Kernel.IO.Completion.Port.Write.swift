#if IO && os(Windows)
    internal import Error

    extension Microsoft.Windows.`32`.Kernel.IO.Completion.Port {

        @frozen public enum Write {}
    }

#endif
