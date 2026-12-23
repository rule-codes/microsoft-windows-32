#if Kernel
    public import Error

    extension Microsoft.Windows32.Kernel.File.Delete {
        public enum Error: Swift.Error, Equatable {

            case notFound

            case permission

            case isDirectory

            case notDirectory

            case readOnly

            case busy

            case loop

            case nameTooLong

            case platform(Error::Error)
        }
    }

    extension Microsoft.Windows32.Kernel.File.Delete.Error: Swift.Hashable {}
#endif
