#if Kernel
    extension Microsoft.Windows32.Kernel.File.Direct.Error {

        public enum Operation: Sendable, Equatable {
            case open
            case cache(Cache)
            case sector(Sector)
            case read
            case write
        }
    }

    extension Microsoft.Windows32.Kernel.File.Direct.Error.Operation {
    }

    extension Microsoft.Windows32.Kernel.File.Direct.Error.Operation: Swift.Hashable {}
#endif
