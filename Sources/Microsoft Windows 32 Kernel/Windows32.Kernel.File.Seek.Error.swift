#if Kernel
    public import Error

    extension Microsoft.Windows32.Kernel.File.Seek {
        public enum Error: Swift.Error, Equatable {

            case invalidDescriptor

            case negativeOffset

            case notSeekable

            case overflow

            case platform(code: Error::Error.Code)
        }
    }

    extension Microsoft.Windows32.Kernel.File.Seek.Error: Swift.Hashable {}
#endif
