#if StandardLibraryExtensions && IO && os(Windows)

    extension Microsoft.Windows.`32`.Kernel.Socket.Overlapped {

        @frozen public enum Result: Sendable, Equatable {

            case pending

            case completed(bytes: UInt32)
        }
    }

#endif
