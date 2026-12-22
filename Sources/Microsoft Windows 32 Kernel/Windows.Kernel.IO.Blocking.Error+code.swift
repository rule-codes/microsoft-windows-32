#if Kernel && os(Windows)

    extension Microsoft.Windows32.Kernel.IO.Blocking.Error {

        @inlinable
        public init?(code: Error::Error.Code) {
            return nil
        }
    }
#endif
