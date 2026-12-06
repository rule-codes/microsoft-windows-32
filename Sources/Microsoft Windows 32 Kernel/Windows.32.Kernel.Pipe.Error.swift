#if Kernel
    extension Microsoft.Windows.`32`.Kernel.Pipe {
        public enum Error: Swift.Error, Sendable {

            case handle(Microsoft.Windows.`32`.Kernel.Descriptor.Validity.Error)

            case platform(Error::Error)
        }
    }
#endif
