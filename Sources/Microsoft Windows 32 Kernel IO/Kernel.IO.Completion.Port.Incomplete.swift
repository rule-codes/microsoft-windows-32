#if IO && os(Windows)

    extension Microsoft.Windows32.Kernel.IO.Completion.Port {

        public enum Incomplete: Sendable, Equatable {

            case thrown

            case awaited
        }
    }

#endif
