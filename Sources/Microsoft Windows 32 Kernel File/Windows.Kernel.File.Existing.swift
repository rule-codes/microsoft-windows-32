#if File && os(Windows)

    extension Microsoft.Windows32.Kernel.File {

        public enum Existing: Sendable, Equatable {

            case replaced

            case kept
        }
    }

#endif
