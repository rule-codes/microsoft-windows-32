#if Kernel && os(Windows)

    extension Microsoft.Windows32.Kernel.Thread.Mutex.Lock {

        public enum Error: Swift.Error, Sendable {

            case contention
        }
    }

#endif
