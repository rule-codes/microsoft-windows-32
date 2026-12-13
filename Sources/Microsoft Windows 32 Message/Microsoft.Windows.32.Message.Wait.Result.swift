#if Message && os(Windows)
    public import Microsoft_Windows_32

    extension Microsoft.Windows.`32`.Message.Wait {

        @frozen public enum Result: Sendable, Equatable, Hashable {

            case message

            case signaled

            case abandoned

            case completion

            case timeout
        }
    }

#endif
