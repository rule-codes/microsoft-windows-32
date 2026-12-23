#if Kernel
    public import Error

    extension Microsoft.Windows32.Kernel.File.Clone.Error {

        public enum Syscall: Swift.Error {

            case platform(code: Error::Error.Code, operation: Operation)

            case notSupported(operation: Operation)
        }
    }

    extension Microsoft.Windows32.Kernel.File.Clone.Error.Syscall: Swift.Equatable {}
    extension Microsoft.Windows32.Kernel.File.Clone.Error.Syscall: Swift.Hashable {}
#endif
