#if File
    extension Microsoft.Windows32.Kernel.Process {
        public enum Error: Swift.Error, Equatable, Hashable {

            case create(Error::Error.Code)

            case wait(Error::Error.Code)

            case platform(Error::Error)
        }
    }
#endif
