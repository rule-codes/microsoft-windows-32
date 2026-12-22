#if Environment && os(Windows)

    extension Microsoft.Windows32.Kernel.Environment {

        public enum Existing: Sendable, Equatable {

            case replaced

            case kept
        }
    }

#endif
