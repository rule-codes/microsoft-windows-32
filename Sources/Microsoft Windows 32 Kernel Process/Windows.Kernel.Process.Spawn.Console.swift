#if File
    extension Microsoft.Windows32.Kernel.Process.Spawn {

        public enum Console: Sendable, Equatable, Hashable {

            case inherited

            case new

            case windowless

            case detached
        }
    }
#endif
