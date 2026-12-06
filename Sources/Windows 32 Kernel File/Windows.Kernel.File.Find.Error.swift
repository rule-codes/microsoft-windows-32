#if File && os(Windows)
    internal import WinSDK

    extension Microsoft.Windows.`32`.Kernel.File.Find {

        public enum Error: Swift.Error, Sendable, Hashable {

            case accessDenied

            case notFound

            case notDirectory

            case tooManyOpenFiles

            case nameTooLong

            case io

            internal init(lastError: DWORD) {
                switch lastError {
                case DWORD(ERROR_ACCESS_DENIED), DWORD(ERROR_SHARING_VIOLATION):
                    self = .accessDenied

                case DWORD(ERROR_FILE_NOT_FOUND), DWORD(ERROR_PATH_NOT_FOUND),
                    DWORD(ERROR_INVALID_NAME):
                    self = .notFound

                case DWORD(ERROR_DIRECTORY):
                    self = .notDirectory

                case DWORD(ERROR_TOO_MANY_OPEN_FILES):
                    self = .tooManyOpenFiles

                case DWORD(ERROR_FILENAME_EXCED_RANGE):
                    self = .nameTooLong

                default:
                    self = .io
                }
            }
        }
    }

#endif
