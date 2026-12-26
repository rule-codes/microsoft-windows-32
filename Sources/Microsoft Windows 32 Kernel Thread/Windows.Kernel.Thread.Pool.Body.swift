#if Kernel && os(Windows)

    extension Microsoft.Windows32.Kernel.Thread.Pool {

        package final class Body: Sendable {

            package let run: @Sendable (borrowing Callback) -> Void

            package let cleanup: Cleanup?

            package init(cleanup: Cleanup? = nil, _ run: @escaping @Sendable (borrowing Callback) -> Void) {
                self.cleanup = cleanup
                self.run = run
            }
        }
    }

#endif
