#if File && os(Windows)
    extension Microsoft.Windows.`32`.Kernel.File.Attributes.Error {

        public enum IO: Swift.Error, Sendable, Equatable {
            case hardware
        }
    }

#endif
