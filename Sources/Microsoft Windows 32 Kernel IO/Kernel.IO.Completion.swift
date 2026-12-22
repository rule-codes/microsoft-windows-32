#if IO && os(Windows)
    internal import Error

    extension Microsoft.Windows32.Kernel.IO {

        public enum Completion {}
    }

#endif
