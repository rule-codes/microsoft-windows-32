#if Kernel && os(Windows)

    extension Microsoft.Windows32.Kernel.Thread.Pool {

        @frozen public enum Priority: Sendable, Hashable {

            case high

            case normal

            case low
        }
    }

#endif
