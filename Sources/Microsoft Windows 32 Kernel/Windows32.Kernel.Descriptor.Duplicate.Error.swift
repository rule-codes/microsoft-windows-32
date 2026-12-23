#if Kernel
    extension Microsoft.Windows32.Kernel.Descriptor.Duplicate {
        public enum Error: Swift.Error, Equatable {

            case handle(Microsoft.Windows32.Kernel.Descriptor.Validity.Error)

            case tooManyOpen

            case platform(Error::Error)
        }
    }

    extension Microsoft.Windows32.Kernel.Descriptor.Duplicate.Error: Swift.Hashable {}
#endif
