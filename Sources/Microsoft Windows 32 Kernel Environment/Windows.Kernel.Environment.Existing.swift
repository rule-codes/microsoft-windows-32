#if Environment && os(Windows)

    extension Microsoft.Windows.`32`.Kernel.Environment {

        /// What `set(_:to:existing:)` does with a value the variable already has.
        public enum Existing: Sendable, Equatable {

            /// The new value replaces it.
            case replaced

            /// The variable keeps it.
            case kept
        }
    }

#endif
