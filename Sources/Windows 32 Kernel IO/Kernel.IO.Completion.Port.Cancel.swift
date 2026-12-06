#if IO && os(Windows)
    public import Error
    public import WinSDK

    extension Windows.`32`.Kernel.IO.Completion.Port {

        public enum Cancel {}
    }

    extension Windows.`32`.Kernel.IO.Completion.Port.Cancel {

        @inlinable
        package static func all(_ handle: UInt) -> Bool {
            CancelIoEx(Windows.`32`.Kernel.Descriptor.handle(from: handle), nil)
        }

        @unsafe
        @inlinable
        package static func pending(_ handle: UInt, overlapped: LPOVERLAPPED) -> Bool {
            unsafe CancelIoEx(Windows.`32`.Kernel.Descriptor.handle(from: handle), overlapped)
        }
    }

    extension Windows.`32`.Kernel.IO.Completion.Port.Cancel {

        public static func all(_ descriptor: borrowing Windows.`32`.Kernel.Descriptor) -> All {
            All(descriptor._rawValue)
        }
    }

    extension Windows.`32`.Kernel.IO.Completion.Port.Cancel {

        public static func pending(
            _ descriptor: borrowing Windows.`32`.Kernel.Descriptor,
            overlapped: inout Windows.`32`.Kernel.IO.Completion.Port.Overlapped
        ) -> Pending.Result {
            let handle = descriptor._rawValue
            let succeeded = unsafe withUnsafeMutablePointer(to: &overlapped.raw) { rawPtr in
                Windows.`32`.Kernel.IO.Completion.Port.Cancel.pending(handle, overlapped: rawPtr)
            }
            let lastError = succeeded ? DWORD(0) : GetLastError()
            return Pending.Result(succeeded: succeeded, lastError: lastError)
        }

        @unsafe
        public static func pending(
            _ descriptor: borrowing Windows.`32`.Kernel.Descriptor,
            overlapped: UnsafeMutablePointer<Windows.`32`.Kernel.IO.Completion.Port.Overlapped>
        ) -> Pending {
            unsafe Pending(descriptor._rawValue, overlapped: overlapped)
        }
    }

#endif
