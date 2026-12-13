#if File && os(Windows)

    extension Microsoft.Windows.`32`.Kernel.Process {

        public enum Handles: Sendable, Equatable {

            case inherited

            case withheld
        }
    }

#endif
