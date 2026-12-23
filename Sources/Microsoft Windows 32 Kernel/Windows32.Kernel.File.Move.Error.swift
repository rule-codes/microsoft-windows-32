#if Kernel
    public import Error

    extension Microsoft.Windows32.Kernel.File.Move {
        public enum Error: Swift.Error, Equatable {

            case notFound

            case permission

            case exists

            case busy

            case crossDevice

            case notEmpty

            case notDirectory

            case invalidArgument

            case isDirectory

            case readOnly

            case loop

            case nameTooLong

            case noSpace

            case platform(Error::Error)
        }
    }

    extension Microsoft.Windows32.Kernel.File.Move.Error: Swift.Hashable {}
#endif
