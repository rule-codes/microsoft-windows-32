#if Kernel && os(Windows)

    extension Microsoft.Windows.`32`.Kernel.File.Control.Error {

        @usableFromInline
        internal init(code: Error::Error.Code) {
            if let e = Microsoft.Windows.`32`.Kernel.Descriptor.Validity.Error(code: code) {
                self = .handle(e)
                return
            }
            self = .platform(Error::Error(code: code))
        }
    }
#endif
