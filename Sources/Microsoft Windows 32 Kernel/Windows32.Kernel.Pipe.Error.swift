#if Kernel
    extension Microsoft.Windows32.Kernel.Pipe {
        public enum Error: Swift.Error {

            case handle(Microsoft.Windows32.Kernel.Descriptor.Validity.Error)

            case platform(Error::Error)
        }
    }

    extension Microsoft.Windows32.Kernel.Pipe.Error: Swift.Hashable {}
#endif
