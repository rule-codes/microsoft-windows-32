#if Kernel
    public import Clock

    extension Microsoft.Windows.`32`.Kernel.Lock {

        public enum Acquire: Sendable, Equatable {

            case `try`

            case wait

            case deadline(Clock.Continuous.Instant)
        }
    }
#endif
