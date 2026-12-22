#if IO && os(Windows)
    internal import Error

    extension Microsoft.Windows32.Kernel.IO.Completion.Port {

        public enum Write {}
    }

#endif
