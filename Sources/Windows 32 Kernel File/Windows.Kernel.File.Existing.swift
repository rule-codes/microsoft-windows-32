#if File && os(Windows)

    extension Microsoft.Windows.`32`.Kernel.File {

        /// What a copy or a rename does with a file that already exists at its destination.
        public enum Existing: Sendable, Equatable {

            /// The new file replaces it.
            case replaced

            /// It stays, and the copy or rename fails.
            case kept
        }
    }

#endif
