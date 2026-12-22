#if File && os(Windows)

    extension Microsoft.Windows32.Kernel.Process {

        public enum Handles: Sendable, Equatable {

            case inherited

            case withheld
        }
    }

#endif
