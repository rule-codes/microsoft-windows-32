#if Kernel
    import Error

    extension Microsoft.Windows.`32`.Kernel.File.Times.Error {
        public enum IO: Swift.Error, Sendable, Equatable {
            case hardware
        }
    }
#endif
