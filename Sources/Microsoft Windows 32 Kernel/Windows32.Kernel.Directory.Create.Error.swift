#if Kernel
    public import Error

    extension Microsoft.Windows32.Kernel.Directory.Create {
        public enum Error: Swift.Error, Equatable {

            case notFound

            case permission

            case exists

            case notDirectory

            case readOnly

            case noSpace

            case loop

            case nameTooLong

            case platform(Error::Error)
        }
    }

    extension Microsoft.Windows32.Kernel.Directory.Create.Error: Swift.Hashable {}
#endif
