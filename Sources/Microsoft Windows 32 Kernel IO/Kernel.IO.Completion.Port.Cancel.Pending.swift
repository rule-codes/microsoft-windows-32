#if IO && os(Windows)
    internal import WinSDK

    extension Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Cancel {

        @safe
        // swift-linter:disable:next unchecked sendable without reason
        // REASON: immutable after init: a handle number and the OVERLAPPED address that CancelIoEx takes; CancelIoEx may be called from any thread, and this type only hands the address to it.
        @frozen public struct Pending: @unchecked Sendable {
            let handle: UInt

            let overlappedPtr: UnsafeMutablePointer<Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Overlapped>

            @unsafe
            package init(
                _ handle: UInt,
                overlapped: UnsafeMutablePointer<Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Overlapped>
            ) {
                self.handle = handle
                unsafe self.overlappedPtr = unsafe overlapped
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Cancel.Pending {

        public func callAsFunction() {
            let ptr = unsafe overlappedPtr
            _ = unsafe withUnsafeMutablePointer(to: &ptr.pointee.raw) { rawPtr in
                unsafe Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Cancel.pending(handle, overlapped: rawPtr)
            }
        }

        public var status: Bool {
            let ptr = unsafe overlappedPtr
            let result = unsafe withUnsafeMutablePointer(to: &ptr.pointee.raw) { rawPtr in
                unsafe Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Cancel.pending(handle, overlapped: rawPtr)
            }
            if result {
                return true
            }
            return GetLastError()
                != Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Error.Code.Lookup.notFound
        }
    }

#endif
