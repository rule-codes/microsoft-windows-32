#if Kernel && os(Windows)

    extension Microsoft.Windows.`32`.Kernel.Storage.Error {

        @inlinable
        public init?(code: Error::Error.Code) {
            switch code {
            case .ERROR_DISK_FULL:
                self = .exhausted

            default:
                return nil
            }
        }
    }
#endif
