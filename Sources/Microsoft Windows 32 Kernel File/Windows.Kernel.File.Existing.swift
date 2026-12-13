#if File && os(Windows)

    extension Microsoft.Windows.`32`.Kernel.File {

        public enum Existing: Sendable, Equatable {

            case replaced

            case kept
        }
    }

#endif
