#if Kernel && os(Windows)

    extension Microsoft.Windows.`32`.Kernel.File.Open.Error {

        @inlinable
        package init(code: Error::Error.Code) {
            if let e = Path.Resolution.Error(code: code) {
                self = .path(e)
                return
            }
            if let e = Microsoft.Windows.`32`.Kernel.Descriptor.Validity.Error(code: code) {
                self = .handle(e)
                return
            }
            self = .platform(Error::Error(code: code))
        }
    }
#endif
