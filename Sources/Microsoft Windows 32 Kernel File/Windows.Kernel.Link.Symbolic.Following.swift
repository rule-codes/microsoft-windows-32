#if File && os(Windows)

    extension Microsoft.Windows.`32`.Kernel.Link.Symbolic {

        public enum Following: Sendable, Equatable {

            case followed

            case unfollowed
        }
    }

#endif
