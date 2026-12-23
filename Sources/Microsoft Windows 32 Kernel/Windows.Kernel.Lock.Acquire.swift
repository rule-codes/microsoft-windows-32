#if Kernel
    public import Clock

    extension Microsoft.Windows32.Kernel.Lock {

        public enum Acquire: Sendable, Equatable {

            case `try`

            case wait

            case deadline(Clock.Continuous.Instant)
        }
    }

    extension Microsoft.Windows32.Kernel.Lock.Acquire: Swift.Hashable {}
#endif
