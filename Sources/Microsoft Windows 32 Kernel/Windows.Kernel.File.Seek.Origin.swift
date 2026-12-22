#if Kernel
    extension Microsoft.Windows32.Kernel.File.Seek {

        public enum Origin: Sendable {

            case start

            case current

            case end
        }
    }
#endif
