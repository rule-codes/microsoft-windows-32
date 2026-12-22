#if File && os(Windows)
    extension Microsoft.Windows32.Kernel.File.Chown {

        public enum Error: Swift.Error, Sendable, Equatable {
            case path(Path)

            case permission(Permission)

            case io(IO)

            case platform(Error::Error)
        }
    }

#endif
