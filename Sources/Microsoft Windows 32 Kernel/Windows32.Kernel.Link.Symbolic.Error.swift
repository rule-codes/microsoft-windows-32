#if Kernel
    public import Error

    extension Microsoft.Windows32.Kernel.Link.Symbolic {
        public enum Error: Swift.Error, Equatable {

            case notFound

            case permission

            case exists

            case notDirectory

            case readOnly

            case noSpace

            case loop

            case nameTooLong

            case notSymbolicLink

            case bufferTooSmall

            case platform(Error::Error)
        }
    }

    extension Microsoft.Windows32.Kernel.Link.Symbolic.Error: Swift.Hashable {}
#endif
