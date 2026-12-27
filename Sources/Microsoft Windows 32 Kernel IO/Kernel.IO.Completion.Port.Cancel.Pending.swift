#if IO && os(Windows)
    internal import WinSDK

    extension Microsoft.Windows32.Kernel.IO.Completion.Port.Cancel {

        @safe
        @frozen public struct Pending {
            let handle: UInt

            let overlappedPtr: UnsafeMutablePointer<Microsoft.Windows32.Kernel.IO.Completion.Port.Overlapped>

            @unsafe
            package init(
                _ handle: UInt,
                overlapped: UnsafeMutablePointer<Microsoft.Windows32.Kernel.IO.Completion.Port.Overlapped>
            ) {
                self.handle = handle
                unsafe self.overlappedPtr = unsafe overlapped
            }
        }
    }

    extension Microsoft.Windows32.Kernel.IO.Completion.Port.Cancel.Pending {

        public func callAsFunction() {
            let ptr = unsafe overlappedPtr
            _ = unsafe withUnsafeMutablePointer(to: &ptr.pointee.raw) { rawPtr in
                unsafe Microsoft.Windows32.Kernel.IO.Completion.Port.Cancel.pending(handle, overlapped: rawPtr)
            }
        }

        public var status: Bool {
            let ptr = unsafe overlappedPtr
            let result = unsafe withUnsafeMutablePointer(to: &ptr.pointee.raw) { rawPtr in
                unsafe Microsoft.Windows32.Kernel.IO.Completion.Port.Cancel.pending(handle, overlapped: rawPtr)
            }
            if result {
                return true
            }
            return GetLastError()
                != Microsoft.Windows32.Kernel.IO.Completion.Port.Error.Code.Lookup.notFound
        }
    }

#endif
