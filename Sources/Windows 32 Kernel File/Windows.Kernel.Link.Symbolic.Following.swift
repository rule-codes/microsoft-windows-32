#if File && os(Windows)

    extension Microsoft.Windows.`32`.Kernel.Link.Symbolic {

        /// Whether a call on a path that names a symbolic link acts on the link's target or on the
        /// link itself: `FILE_FLAG_OPEN_REPARSE_POINT` is absent or present.
        public enum Following: Sendable, Equatable {

            /// The call acts on the link's target.
            case followed

            /// The call acts on the link itself (`FILE_FLAG_OPEN_REPARSE_POINT`).
            case unfollowed
        }
    }

#endif
