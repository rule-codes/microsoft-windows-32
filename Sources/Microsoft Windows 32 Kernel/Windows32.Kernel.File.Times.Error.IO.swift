#if Kernel
    import Error

    extension Microsoft.Windows32.Kernel.File.Times.Error {
        public enum IO: Swift.Error, Sendable, Equatable {
            case hardware
        }
    }
#endif
