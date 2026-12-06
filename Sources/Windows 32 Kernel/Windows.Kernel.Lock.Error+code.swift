#if Kernel && os(Windows)

    extension Microsoft.Windows.`32`.Kernel.Lock.Error {

        @inlinable
        public init?(code: Error::Error.Code) {
            switch code {
            case .ERROR_LOCK_VIOLATION:
                self = .contention

            default:
                return nil
            }
        }

        @usableFromInline
        internal init(_ code: Error::Error.Code) {
            self =
                if let mapped = Self(code: code) {
                    mapped
                } else {
                    .platform(code: code)
                }
        }
    }
#endif
