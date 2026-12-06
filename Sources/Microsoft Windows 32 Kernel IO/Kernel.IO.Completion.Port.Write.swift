#if IO && os(Windows)
    public import Error

    extension Microsoft.Windows.`32`.Kernel.IO.Completion.Port {

        public enum Write {}
    }

#endif
