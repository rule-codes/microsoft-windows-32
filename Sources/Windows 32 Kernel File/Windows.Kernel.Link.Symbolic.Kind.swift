#if File && os(Windows)

    extension Microsoft.Windows.`32`.Kernel.Link.Symbolic {

        /// What a new symbolic link names: Windows makes a link to a directory with `SYMBOLIC_LINK_FLAG_DIRECTORY`.
        public enum Kind: Sendable, Equatable {

            /// The link names a file.
            case file

            /// The link names a directory.
            case directory
        }
    }

#endif
