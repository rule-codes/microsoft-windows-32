#if IO && os(Windows)
    internal import Error
    public import WinSDK

    extension Microsoft.Windows.`32`.Kernel.IO.Completion.Port {

        @frozen public enum Cancel {}
    }

    extension Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Cancel {

        @inlinable
        package static func all(_ handle: UInt) -> Bool {
            unsafe CancelIoEx(Microsoft.Windows.`32`.Kernel.Descriptor.handle(from: handle), nil)
        }

        @unsafe
        @inlinable
        package static func pending(_ handle: UInt, overlapped: LPOVERLAPPED) -> Bool {
            unsafe CancelIoEx(Microsoft.Windows.`32`.Kernel.Descriptor.handle(from: handle), overlapped)
        }
    }

    extension Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Cancel {

        public static func all(_ descriptor: borrowing Microsoft.Windows.`32`.Kernel.Descriptor) -> All {
            All(descriptor._rawValue)
        }
    }

    extension Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Cancel {

        public static func pending(
            _ descriptor: borrowing Microsoft.Windows.`32`.Kernel.Descriptor,
            overlapped: inout Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Overlapped
        ) -> Pending.Result {
            let handle = descriptor._rawValue
            let succeeded = unsafe withUnsafeMutablePointer(to: &overlapped.raw) { rawPtr in
                unsafe Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Cancel.pending(handle, overlapped: rawPtr)
            }
            let lastError = succeeded ? DWORD(0) : GetLastError()
            return Pending.Result(succeeded: succeeded, lastError: lastError)
        }

        @unsafe
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the pointer is the Win32 call's own argument or result; this target is the system-call layer, and the layer above gives the safe forms.
        public static func pending(
            _ descriptor: borrowing Microsoft.Windows.`32`.Kernel.Descriptor,
            overlapped: UnsafeMutablePointer<Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Overlapped>
        ) -> Pending {
            unsafe Pending(descriptor._rawValue, overlapped: overlapped)
        }
    }

#endif
