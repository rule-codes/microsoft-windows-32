#if Kernel
    extension Microsoft.Windows32.Kernel.File.Clone {

        public enum Result: Sendable, Equatable {

            case reflinked

            case copied
        }
    }
#endif
