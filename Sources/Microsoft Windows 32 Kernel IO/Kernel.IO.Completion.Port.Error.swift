#if IO && os(Windows)
    public import Error
    public import WinSDK

    extension Microsoft.Windows.`32`.Kernel.IO.Completion.Port {

        public enum Error: Swift.Error, Sendable, Equatable, Hashable {

            case create(Error::Error.Code)

            case associate(Error::Error.Code)

            case dequeue(Error::Error.Code)

            case post(Error::Error.Code)

            case read(Error::Error.Code)

            case write(Error::Error.Code)

            case result(Error::Error.Code)

            case notification(Error::Error.Code)

            case timeout
        }
    }

    extension Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Error: CustomStringConvertible {
        public var description: Swift.String {
            switch self {
            case .create(let code):
                return "CreateIoCompletionPort failed (\(code))"

            case .associate(let code):
                return "associate failed (\(code))"

            case .dequeue(let code):
                return "GetQueuedCompletionStatus failed (\(code))"

            case .post(let code):
                return "PostQueuedCompletionStatus failed (\(code))"

            case .read(let code):
                return "ReadFile failed (\(code))"

            case .write(let code):
                return "WriteFile failed (\(code))"

            case .result(let code):
                return "GetOverlappedResult failed (\(code))"

            case .notification(let code):
                return "SetFileCompletionNotificationModes failed (\(code))"

            case .timeout:
                return "operation timed out"
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Error {

        @inlinable
        public static func last() -> UInt32 {
            GetLastError()
        }
    }

#endif
