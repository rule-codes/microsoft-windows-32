#if IO && os(Windows)
    public import WinSDK

    extension Microsoft.Windows.`32`.Kernel.IO.Completion.Port {

        @unsafe
        @inlinable
        public static func wakeup(
            _ port: borrowing Microsoft.Windows.`32`.Kernel.Descriptor
        ) -> @Sendable () -> Void {
            let rawPort = port._rawValue
            return {
                _ = unsafe WinSDK.PostQueuedCompletionStatus(
                    Microsoft.Windows.`32`.Kernel.Descriptor.handle(from: rawPort),
                    0,
                    0,
                    nil
                )

            }
        }
    }

#endif
