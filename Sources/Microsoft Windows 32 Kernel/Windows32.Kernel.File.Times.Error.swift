#if Kernel
    public import Error

    extension Microsoft.Windows32.Kernel.File.Times {
        public enum Error: Swift.Error, Equatable {

            case path(Path)

            case permission(Permission)

            case io(IO)

            case platform(Error::Error)
        }
    }

    extension Microsoft.Windows32.Kernel.File.Times.Error: Swift.Hashable {}
#endif
