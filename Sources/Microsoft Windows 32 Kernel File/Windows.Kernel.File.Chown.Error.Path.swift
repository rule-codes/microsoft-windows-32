#if File && os(Windows)
    extension Microsoft.Windows32.Kernel.File.Chown.Error {

        public enum Path: Swift.Error, Sendable, Equatable {
            case notFound
            case tooLong
            case loop
        }
    }

#endif
