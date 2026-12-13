#if Environment && os(Windows)

    extension Microsoft.Windows.`32`.Kernel.Environment {

        public enum Existing: Sendable, Equatable {

            case replaced

            case kept
        }
    }

#endif
