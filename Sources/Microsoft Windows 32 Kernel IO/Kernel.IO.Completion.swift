#if IO && os(Windows)
    public import Error

    extension Microsoft.Windows.`32`.Kernel.IO {

        public enum Completion {}
    }

#endif
