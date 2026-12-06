#if Kernel && os(Windows)

    extension Microsoft.Windows.`32`.Kernel.Thread.Affinity {

        public enum Failure: Sendable, Equatable {

            case ignore

            case report

            case fatal
        }
    }

#endif
