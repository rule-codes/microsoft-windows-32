#if Kernel && os(Windows)

    public import Path

    extension Path.Resolution.Error {

        @inlinable
        public init?(code: Error::Error.Code) {
            switch code {
            case .ERROR_FILE_NOT_FOUND, .ERROR_PATH_NOT_FOUND:
                self = .notFound

            case .ERROR_FILE_EXISTS, .ERROR_ALREADY_EXISTS:
                self = .exists

            case .ERROR_DIRECTORY:
                self = .isDirectory

            case .ERROR_DIR_NOT_EMPTY:
                self = .notEmpty

            case .ERROR_NOT_SAME_DEVICE:
                self = .crossDevice

            case .ERROR_CANT_RESOLVE_FILENAME:
                self = .loop

            case .ERROR_FILENAME_EXCED_RANGE:
                self = .nameTooLong

            default:
                return nil
            }
        }
    }
#endif
