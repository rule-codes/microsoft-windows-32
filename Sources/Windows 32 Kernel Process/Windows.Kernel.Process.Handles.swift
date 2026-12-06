#if File && os(Windows)

    extension Microsoft.Windows.`32`.Kernel.Process {

        /// Whether a created process inherits the caller's inheritable handles:
        /// `CreateProcessW`'s `bInheritHandles` argument.
        public enum Handles: Sendable, Equatable {

            /// Each inheritable handle is inherited; `bInheritHandles` is true.
            case inherited

            /// No handle is inherited; `bInheritHandles` is false.
            case withheld
        }
    }

#endif
