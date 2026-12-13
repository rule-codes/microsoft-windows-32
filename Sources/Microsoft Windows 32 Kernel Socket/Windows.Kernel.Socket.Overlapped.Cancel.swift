#if StandardLibraryExtensions && IO && os(Windows)
    public import Microsoft_Windows_32_Kernel_IO

    extension Microsoft.Windows.`32`.Kernel.Socket.Overlapped {

        @unsafe
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the pointer is the Win32 call's own argument or result; this target is the system-call layer, and the layer above gives the safe forms.
        public static func cancel(
            _ socket: Handle,
            overlapped: UnsafeMutablePointer<Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Overlapped>
        ) -> Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Cancel.Pending {
            unsafe Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Cancel.Pending(
                socket._rawValue,
                overlapped: overlapped
            )
        }
    }
#endif
