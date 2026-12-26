#if Kernel
    extension Microsoft.Windows32.Kernel.Pipe {
        public enum Error: Swift.Error, Swift.Hashable {

            case handle(Microsoft.Windows32.Kernel.Descriptor.Validity.Error)

            case platform(Error::Error)
        }
    }
#endif
