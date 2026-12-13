#if Kernel && os(Windows)

    extension Microsoft.Windows.`32`.Kernel.Permission.Error {

        @inlinable
        public init?(code: Error::Error.Code) {
            switch code {
            case .ERROR_ACCESS_DENIED:
                self = .forbidden

            case .ERROR_WRITE_PROTECT:
                self = .readOnlyFilesystem

            default:
                return nil
            }
        }
    }
#endif
