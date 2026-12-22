#if File && os(Windows)

    extension Microsoft.Windows32.Kernel.Link.Symbolic {

        public enum Kind: Sendable, Equatable {

            case file

            case directory
        }
    }

#endif
