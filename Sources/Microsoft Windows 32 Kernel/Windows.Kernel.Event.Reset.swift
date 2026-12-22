#if Kernel && os(Windows)

    extension Microsoft.Windows32.Kernel.Event {
        @frozen public enum Reset: Sendable, Equatable {

            case manual

            case automatic
        }
    }
#endif
