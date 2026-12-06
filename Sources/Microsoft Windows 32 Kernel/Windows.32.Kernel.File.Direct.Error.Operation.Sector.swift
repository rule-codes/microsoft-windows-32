#if Kernel
    extension Microsoft.Windows.`32`.Kernel.File.Direct.Error.Operation {
        public enum Sector: Swift.String, Sendable, Equatable {
            case getSize
        }
    }
#endif
