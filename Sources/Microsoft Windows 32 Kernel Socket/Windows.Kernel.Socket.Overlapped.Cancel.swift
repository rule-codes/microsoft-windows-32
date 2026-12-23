#if StandardLibraryExtensions && IO && os(Windows)
    public import Microsoft_Windows_32_Kernel_IO

    extension Microsoft.Windows32.Kernel.Socket.Overlapped {

        @unsafe
        public static func cancel(
            _ socket: Handle,
            overlapped: UnsafeMutablePointer<Microsoft.Windows32.Kernel.IO.Completion.Port.Overlapped>
        ) -> Microsoft.Windows32.Kernel.IO.Completion.Port.Cancel.Pending {
            unsafe Microsoft.Windows32.Kernel.IO.Completion.Port.Cancel.Pending(
                socket._rawValue,
                overlapped: overlapped
            )
        }
    }
#endif
