#if Kernel && os(Windows)

    extension Microsoft.Windows.`32`.Kernel.Thread.Mutex.Lock {

        public enum Error: Swift.Error, Sendable {

            case contention
        }
    }

#endif
