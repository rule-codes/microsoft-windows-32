#if Kernel && os(Windows)

    extension Microsoft.Windows.`32`.Kernel.File.Direct.Error {

        @usableFromInline
        internal init(code: Error::Error.Code, operation: Operation) {

            self = .platform(code: code, operation: operation)
        }
    }
#endif
