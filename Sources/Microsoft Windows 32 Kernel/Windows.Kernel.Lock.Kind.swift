#if Kernel
    extension Microsoft.Windows32.Kernel.Lock {

        public enum Kind: Sendable, Equatable, Hashable {

            case shared

            case exclusive
        }
    }
#endif
