#if Kernel && os(Windows)

    extension Microsoft.Windows.`32`.Kernel.Descriptor.Validity.Error {

        @inlinable
        public init?(code: Error::Error.Code) {
            switch code {
            case .ERROR_INVALID_HANDLE:
                self = .invalid

            case .ERROR_TOO_MANY_OPEN_FILES:
                self = .limit(.process)

            default:
                return nil
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Descriptor.Validity.Error {

        @inlinable
        public var code: Error::Error.Code {
            switch self {
            case .invalid: return .ERROR_INVALID_HANDLE
            case .limit: return .ERROR_TOO_MANY_OPEN_FILES
            }
        }
    }
#endif
