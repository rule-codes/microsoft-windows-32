#if Kernel
    extension Microsoft.Windows.`32`.Kernel.Descriptor.Duplicate {
        public enum Error: Swift.Error, Sendable, Equatable {

            case handle(Microsoft.Windows.`32`.Kernel.Descriptor.Validity.Error)

            case tooManyOpen

            case platform(Error::Error)
        }
    }
#endif
