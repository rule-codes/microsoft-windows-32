#if IO && os(Windows)

    extension Microsoft.Windows.`32`.Kernel.IO.Completion.Port {

        /// What `result(_:overlapped:incomplete:)` does when the operation is still in progress:
        /// `GetOverlappedResult`'s `bWait` argument.
        public enum Incomplete: Sendable, Equatable {

            /// It throws at once, with `ERROR_IO_INCOMPLETE`; `bWait` is false.
            case thrown

            /// It waits until the operation completes; `bWait` is true.
            case awaited
        }
    }

#endif
