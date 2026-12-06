#if File && os(Windows)
    extension Microsoft.Windows.`32`.Kernel.File.Attributes.Error {

        public enum Permission: Swift.Error, Sendable, Equatable {
            case denied
            case notPermitted
            case readOnlyFilesystem
        }
    }

#endif
