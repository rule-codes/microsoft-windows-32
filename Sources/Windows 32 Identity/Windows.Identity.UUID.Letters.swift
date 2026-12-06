#if os(Windows)
    public import Microsoft_Windows_32

    extension Microsoft.Windows.`32`.Identity.UUID {

        /// The case of the hexadecimal letters `a` to `f` in a UUID's text.
        public enum Letters: Sendable, Equatable {

            /// `a` to `f`.
            case lowercase

            /// `A` to `F`.
            case uppercase
        }
    }

#endif
