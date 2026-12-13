#if Kernel
    import Error

    extension Microsoft.Windows.`32`.Kernel.File.Times.Error {
        public enum Permission: Swift.Error, Sendable, Equatable {
            case forbidden
            case notPermitted
            case readOnlyFilesystem
        }
    }
#endif
