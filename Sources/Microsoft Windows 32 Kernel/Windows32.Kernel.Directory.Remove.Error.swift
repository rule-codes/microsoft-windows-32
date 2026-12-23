#if Kernel
    public import Error

    extension Microsoft.Windows32.Kernel.Directory.Remove {
        public enum Error: Swift.Error, Equatable {

            case notFound

            case permission

            case notEmpty

            case notDirectory

            case busy

            case readOnly

            case loop

            case nameTooLong

            case platform(Error::Error)
        }
    }

    extension Microsoft.Windows32.Kernel.Directory.Remove.Error: Swift.Hashable {}
#endif
