#if Kernel
    public import Error

    extension Microsoft.Windows.`32`.Kernel.File.Clone.Error {

        public enum Syscall: Swift.Error, Sendable {

            case platform(code: Error::Error.Code, operation: Operation)

            case notSupported(operation: Operation)
        }
    }
#endif
