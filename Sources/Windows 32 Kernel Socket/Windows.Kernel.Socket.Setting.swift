#if StandardLibraryExtensions && os(Windows)

    extension Microsoft.Windows.`32`.Kernel.Socket {

        /// The state of a socket option that is on or off, such as `SO_REUSEADDR` or `TCP_NODELAY`.
        public enum Setting: Sendable, Equatable {

            /// The option is on; its value is 1.
            case enabled

            /// The option is off; its value is 0.
            case disabled
        }
    }

#endif
