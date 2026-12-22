#if Kernel && os(Windows)

    extension Microsoft.Windows32.Kernel.Close.Error {

        @inlinable
        public init(code: Error::Error.Code) {
            if let e = Microsoft.Windows32.Kernel.Descriptor.Validity.Error(code: code) {
                self = .handle(e)
                return
            }
            self = .platform(Error::Error(code: code))
        }
    }
#endif
