#if File && os(Windows)
    extension Microsoft.Windows.`32`.Kernel.File.Chown.Error {

        public enum Permission: Swift.Error, Sendable, Equatable {
            case forbidden
            case notPermitted
            case readOnlyFilesystem
        }
    }

#endif
