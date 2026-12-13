#if Message && os(Windows)
    public import Error
    public import Microsoft_Windows_32

    extension Microsoft.Windows.`32`.Message {

        // UNFROZEN: a new way to fail as the package grows.
        public enum Error: Swift.Error, Sendable, Equatable, Hashable {

            case get(Error::Error.Code)

            case post(Error::Error.Code)

            case wait(Error::Error.Code)
        }
    }

    extension Microsoft.Windows.`32`.Message.Error: CustomStringConvertible {
        public var description: Swift.String {
            switch self {
            case .get(let code):
                return "GetMessageW failed (\(code))"

            case .post(let code):
                return "PostThreadMessageW failed (\(code))"

            case .wait(let code):
                return "MsgWaitForMultipleObjectsEx failed (\(code))"
            }
        }
    }

#endif
