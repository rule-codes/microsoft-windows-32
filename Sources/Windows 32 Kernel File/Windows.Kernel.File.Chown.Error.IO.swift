#if File && os(Windows)
    extension Windows.`32`.Kernel.File.Chown.Error {

        public enum IO: Swift.Error, Sendable, Equatable {
            case hardware
        }
    }

#endif
